BeforeAll {
    $repositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\..'))
    $providerPath = Join-Path $repositoryRoot 'scripts\Providers\WslBaseline.Provider.ps1'
    Import-Module (Join-Path $repositoryRoot 'scripts\Core\Audit.Core.psm1') -Force

    function Invoke-WslProvider {
        param(
            [AllowNull()][string[]]$WslScript,
            [AllowNull()][string]$LatestTag = 'v3.0.3',
            [switch]$Offline,
            [switch]$IncludeDistributionPackages
        )

        $fakeBin = Join-Path $TestDrive ([guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $fakeBin -Force | Out-Null
        if ($null -ne $WslScript) {
            Set-Content -LiteralPath (Join-Path $fakeBin 'wsl.cmd') -Encoding ASCII -Value $WslScript
        }

        $body = '{"tag_name":"' + $LatestTag + '","prerelease":false}'
        $context = [pscustomobject]@{
            ObservedAt                   = '2026-10-14T12:00:00+00:00'
            VersionIntelligenceOffline   = [bool]$Offline
            IncludeWslDistributionPackages = [bool]$IncludeDistributionPackages
            VersionIntelligenceTransport = { param($Request) [pscustomobject]@{ statusCode = 200; contentType = 'application/json'; body = $body } }.GetNewClosure()
        }

        # Only the fake wsl.cmd is resolvable, so the real WSL on the machine is never queried.
        $originalPath = $env:PATH
        $env:PATH = @($fakeBin, "$env:SystemRoot\System32\WindowsPowerShell\v1.0", "$env:SystemRoot\System32\wbem") -join ';'
        try {
            return & $providerPath -Context $context
        }
        finally {
            $env:PATH = $originalPath
        }
    }

    $script:fakeWsl = @(
        '@echo off'
        'if "%1"=="--version" echo WSL version: 2.5.7.0& echo Kernel version: 6.6.87.1-1& exit /b 0'
        'if "%1"=="--list" echo   NAME              STATE           VERSION& echo * Ubuntu            Stopped         2& echo   docker-desktop    Running         2& exit /b 0'
        'exit /b 1'
    )
    $script:result = Invoke-WslProvider -WslScript $script:fakeWsl

    $script:fakeWslWithAptUpdates = @(
        '@echo off'
        'if "%1"=="--version" echo WSL version: 2.5.7.0& echo Kernel version: 6.6.87.1-1& exit /b 0'
        'if "%1"=="--list" echo   NAME              STATE           VERSION& echo * Ubuntu            Stopped         2& echo   docker-desktop    Running         2& exit /b 0'
        'if "%1"=="--distribution" ('
        '  echo __WORKBENCH_PACKAGE_MANAGER__:apt'
        '  echo Listing... Done'
        '  echo bash/jammy-updates 5.2.15-2 amd64 [upgradable from: 5.2.15-1]'
        '  echo curl/jammy-updates 8.5.0-2 amd64 [upgradable from: 8.5.0-1]'
        '  exit /b 0'
        ')'
        'exit /b 1'
    )

    $script:fakeWslWithUnsupportedManager = @(
        '@echo off'
        'if "%1"=="--version" echo WSL version: 2.5.7.0& exit /b 0'
        'if "%1"=="--list" echo   NAME              STATE           VERSION& echo * Fedora            Running         2& exit /b 0'
        'if "%1"=="--distribution" echo __WORKBENCH_PACKAGE_MANAGER_UNSUPPORTED__:dnf& exit /b 0'
        'exit /b 1'
    )
}

Describe 'WSL provider' {
    It 'returns a valid provider result with version and latest release' {
        { Assert-AuditProviderResult -Result $script:result -ProviderId 'wsl.baseline' -Category 'host' } | Should -Not -Throw
        $wsl = $script:result.components[0]
        $wsl.activeVersion.normalized | Should -Be '2.5.7.0'
        $wsl.versionIntelligence.status | Should -Be 'known'
        $wsl.versionIntelligence.latestStable.normalized | Should -Be '3.0.3'
    }

    It 'lists distributions with their state and default flag' {
        $distributions = @((($script:result.evidence | Where-Object evidenceId -eq 'wsl.distributions.normalized').attributes).distributions)
        $distributions | Should -HaveCount 2
        ($distributions | Where-Object name -eq 'Ubuntu').default | Should -BeTrue
        ($distributions | Where-Object name -eq 'docker-desktop').state | Should -Be 'Running'
    }

    It 'only runs commands that never start a distribution' {
        @($script:result.evidence | Where-Object type -eq 'command' | ForEach-Object source) | Should -Be @('wsl --version', 'wsl --list --verbose')
    }

    It 'keeps distribution package inspection disabled by default' {
        @($script:result.evidence | Where-Object evidenceId -like 'wsl.distribution-packages*') | Should -HaveCount 0
        @($script:result.evidence | Where-Object type -eq 'command' | ForEach-Object source) | Should -Be @('wsl --version', 'wsl --list --verbose')
    }

    It 'lists apt upgrades only when the operator explicitly opts in' {
        $optIn = Invoke-WslProvider -WslScript $script:fakeWslWithAptUpdates -IncludeDistributionPackages
        $normalized = @($optIn.evidence | Where-Object evidenceId -eq 'wsl.distribution-packages.normalized')
        $normalized | Should -HaveCount 1

        $normalized[0].attributes.enabled | Should -BeTrue
        $normalized[0].attributes.mayStartDistributions | Should -BeTrue
        $normalized[0].attributes.packageMetadataRefresh | Should -BeFalse
        $normalized[0].attributes.packageMutationPerformed | Should -BeFalse
        @($normalized[0].attributes.supportedManagers) | Should -Be @('apt')

        $ubuntu = @($normalized[0].attributes.distributions | Where-Object distribution -eq 'Ubuntu')
        $ubuntu | Should -HaveCount 1
        $ubuntu[0].preQueryState | Should -Be 'Stopped'
        $ubuntu[0].mayStartDistribution | Should -BeTrue
        $ubuntu[0].packageManager | Should -Be 'apt'
        $ubuntu[0].status | Should -Be 'known'
        $ubuntu[0].metadataFreshness | Should -Be 'local-package-index'
        $ubuntu[0].packageMetadataRefresh | Should -BeFalse
        $ubuntu[0].packageCount | Should -Be 2
        @($ubuntu[0].packages | ForEach-Object name) | Should -Be @('bash', 'curl')
        $ubuntu[0].packages[0].installedVersion | Should -Be '5.2.15-1'
        $ubuntu[0].packages[0].availableVersion | Should -Be '5.2.15-2'

        $docker = @($normalized[0].attributes.distributions | Where-Object distribution -eq 'docker-desktop')
        $docker | Should -HaveCount 1
        $docker[0].status | Should -Be 'skipped-system-distribution'
        $docker[0].mayStartDistribution | Should -BeFalse

        @($optIn.evidence | Where-Object evidenceId -like 'wsl.distribution-packages.query.*') | Should -HaveCount 1
    }

    It 'reports unsupported managers without running a refresh command' {
        $unsupported = Invoke-WslProvider -WslScript $script:fakeWslWithUnsupportedManager -IncludeDistributionPackages
        $normalized = @($unsupported.evidence | Where-Object evidenceId -eq 'wsl.distribution-packages.normalized')
        $fedora = @($normalized[0].attributes.distributions | Where-Object distribution -eq 'Fedora')

        $fedora | Should -HaveCount 1
        $fedora[0].packageManager | Should -Be 'dnf'
        $fedora[0].status | Should -Be 'unsupported-manager'
        $fedora[0].packageMetadataRefresh | Should -BeFalse
        @($unsupported.warnings | Where-Object code -eq 'WSL_DISTRIBUTION_PACKAGE_MANAGER_UNSUPPORTED') | Should -HaveCount 1
    }

    It 'contains no package metadata refresh or package mutation command' {
        $providerSource = Get-Content -LiteralPath $providerPath -Raw
        $providerSource | Should -Not -Match '(?im)\bapt(?:-get)?\s+update\b'
        $providerSource | Should -Not -Match '(?im)\bapt(?:-get)?\s+(?:upgrade|full-upgrade|install|remove|purge)\b'
        $providerSource | Should -Not -Match '(?im)\bdnf\s+(?:makecache|upgrade|update|install|remove)\b'
        $providerSource | Should -Not -Match '(?im)\bpacman\s+-S'
        $providerSource | Should -Not -Match '(?im)\bapk\s+(?:update|upgrade|add|del)\b'
    }

    It 'keeps Run-Audit.cmd opt-in by forwarding arguments instead of hard-coding the WSL switch' {
        $launcher = Get-Content -LiteralPath (Join-Path $repositoryRoot 'Run-Audit.cmd') -Raw
        $launcher | Should -Match '%\*'
        $launcher | Should -Not -Match '(?i)-IncludeWslDistributionPackages'
    }

    It 'leaves the latest release unavailable when offline' {
        $offline = Invoke-WslProvider -WslScript $script:fakeWsl -Offline
        $offline.components[0].versionIntelligence.status | Should -Be 'unavailable'
        $offline.components[0].activeVersion.normalized | Should -Be '2.5.7.0'
    }

    It 'reports WSL as unavailable when it is not installed' {
        $missing = Invoke-WslProvider -WslScript $null
        $missing.status | Should -Be 'unavailable'
        $missing.components[0].state | Should -Be 'missing'
    }

    It 'does not leak WSL_UTF8 into the session' {
        $env:WSL_UTF8 | Should -BeNullOrEmpty
    }
}
