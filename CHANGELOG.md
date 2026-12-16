# Changelog

All notable changes to this workstation toolkit are documented here.

## Unreleased

### Added

- Optional WSL distribution package update inspection with `-IncludeWslDistributionPackages`. It may start stopped distributions, reads APT's existing local package index only, never refreshes package metadata, and leaves unsupported package managers untouched (#194).


## 3.0.3 — 2026-12-11

Tauri 2.13 and a dependency security fix. Nothing changes in how the app works.

### Added

- `packaging/winget/`: the winget manifests for `Osoxyz.WorkbenchStation`, ready to submit, with how to validate and update them (#304).

### Changed

- Tauri 2.13 in the app and its Rust crates, with vite 8.4 and the other dependency updates from #309 and #310 (#311).

### Security

- `cookie` 0.18.4, a dependency of Tauri, fixes private cookie nonces that could repeat in forked processes (Dependabot alert #2). The app uses neither private cookies nor forked processes (#311).

## 3.0.2 — 2026-11-22

### Fixed

- **Settings > Language** no longer says update titles and messages stay in English; it says the reports and exported files do (#300).

## 3.0.1 — 2026-11-21

A small release that checks the app updates itself: an installed 3.0.0 finds it, downloads it in the background and installs it when you choose **Restart to update**. Your settings, holds and reports stay as they are.

### Fixed

- The 3.0.0 notes said each update's title and message stay in English. Since #276, they appear in Spanish when the app is in Spanish.

## 3.0.0 — 2026-11-21

Workbench Station is now a desktop app for Windows, in English and Spanish. It audits the PC, shows every update with its risk and exact command, and installs only what you confirm, with no terminal. It also shows what fills your drives and frees space one confirmed item at a time. The PowerShell engine keeps every v2 guarantee and still runs on its own.

### Added

- **The desktop app** (`app/`, Tauri 2 and React). **Overview** shows the updates grouped by source and colored by risk, what needs you and how the PC meets its standard. **Updates** filters by status and risk and confirms each selection with its versions, risk, reversibility and exact command. A run shows each action live, the apps to close and a verification audit, and **History** explains failures. Windows asks for permission once, only after the confirmation. The app only starts the scripts in `scripts/` and reads their reports.
- First run: a welcome that says what the app does and never does, then project folders (picked with the Windows folder picker; a whole drive is refused), the first audit and how installing works. Settings and reports live in `%LOCALAPPDATA%\com.osozzz.workbenchstation`, so app updates keep them. `Refresh-Workstation.ps1` and `Update-Workstation.ps1` take `-DataDirectory` for that folder.
- The installer: per user, so no administrator rights; English and Spanish; the app's icon and artwork; publisher, version and description in the setup file and in **Settings > Apps**. **Settings > About** shows the version, license, source and where data is kept.
- A glass design over a circuit-board scene, with a floating title bar that holds the tabs and the window buttons, and its own tooltips, scrollbars, loading skeletons and empty states. It behaves like a Windows app: no browser menu or browser keys, Ctrl+1 to Ctrl+7 switch views, and it remembers the window's size and place.
- Install feedback outside the window: progress on the taskbar button (red after a failure), a flash and a Windows notification when an install ends in the background, and a prompt if you close the window during one. Errors are explained in the app's own words, with the technical detail one click away.
- **Guides**: 17 short articles in the app on how it works, the words it uses, the updates that need you and what to do when one fails. They need no internet connection.
- **Export report** on Overview saves the last audit, its evaluation and its plan as one Markdown file.
- **What changes in {version}** on each WinGet update reads that version's release notes from the WinGet catalog, only when you click it.
- An optional restore point before installing (`Update-Workstation.ps1 -RestorePoint`). If it can't be created or confirmed, nothing is installed.
- A notification area icon with the number of updates ready, and **Settings > Window > Keep running in the notification area when closed**.
- **Settings > Automatic audit**: daily or weekly, as a read-only Windows Task Scheduler task for the current user without elevation. It notifies you only when updates are ready or the audit failed, and the uninstaller removes it.
- Update holds: an update can wait a week or stay on the installed version. Holds live in `updates.holds` of the local configuration, and the plan leaves held actions out, so the command line, the tray count and the scheduled audit respect them too. In the desktop app, each update offers "Remind me in 7 days" and "Stay on …", and **On hold** lists them with **Resume**.
- Compare in the desktop app: a new **Compare** view exports this PC's audit (a JSON report, with a note on what it contains) and compares it with an audit exported on another PC through `Compare-Workstations.ps1`. Differences are grouped by category and described in words, such as "Only on this PC", the two values, or the fields that changed. The last comparison shows again when you come back.
- Updates for the desktop app: once a day (or from **Settings > Check for updates**) it looks for a new version on GitHub Releases. The new version downloads in the background and installs when you choose **Restart to update**, never during an install or an audit. Updates are signed and verified against the app's public key.
- `.github/workflows/release.yml`: a `v*` tag builds the signed installer and creates a draft release. It checks that the tag matches the app version, pins its actions by SHA and the Rust toolchain by `rust-toolchain.toml`, and uses minimal permissions. The draft carries the installer, its `.sig`, `latest.json`, `SHA256SUMS.txt`, the CHANGELOG section as notes, and a build provenance attestation.
- The desktop app in Spanish and English. It follows Windows' language, and **Settings > Language** can pick one. Views, buttons, tooltips, confirmations, errors, notifications, the tray icon and the guides are translated. Dates and relative times follow the language. `pnpm build` runs `scripts/check-i18n.mjs`, which fails when a text has no Spanish or a translation changes a placeholder.
- Privacy: `PRIVACY.md` lists what stays on this PC and what goes online. **Settings > Check for updates automatically** turns off the daily update check, and the installer shows a privacy summary in English and Spanish before the license. The README has a code signing policy.
- `workbench-space.exe`, a read-only disk space scanner shipped with the app and usable from the command line. The normal mode walks folders in parallel without administrator rights and doesn't follow links or junctions; `--mft` reads an NTFS drive's master file table in one pass, like WizTree (about 36 seconds instead of 5 and a half minutes for a 450 GB drive), and needs administrator rights. It writes JSON with the folder tree, the 500 largest files and the size per file type.
- **Space** in the desktop app: pick a drive or folder and see a treemap you can open folder by folder, the folders by size, the largest files and the size per file type. Fast mode (a whole NTFS drive; Windows asks for administrator permission each time) now counts what each file takes on disk, including named streams and folder indexes, so its total matches the drive's used space, and the rest shows as "System and reserved space". Results stay in `reports/space/`, out of the exported audit and the comparison.
- **Free up space** in the Space view and `scripts/Clean-Workstation.ps1`: the pnpm store, the npm, pip and Pub caches and Docker's unused data (each with its own tool), temporary files unchanged for 7 days and build folders in the project folders (to the Recycle Bin), and, with administrator permission, compacting WSL and Docker disks and Windows Update leftovers. Each item shows its size and exact command and runs only after you confirm it; the Recycle Bin and Downloads are only shown. A build folder is accepted only inside a project folder, next to its project file and not as a link. Rules in `docs/policies/cleanup-safety.md`.
- A README for people who use the app: what it does, how it stays safe, requirements, install and how to check a download, privacy, uninstall and FAQ, with screenshots in both themes taken from made-up reports. Governance, the roadmap and the release steps moved to `docs/README.md`. New **App problem** issue form, `SECURITY.md` names the latest release as the supported one, and `CONTRIBUTING.md` explains how to build and test. The browser preview reads `WORKBENCH_REPORTS` when set.
- The engine's titles, messages, findings and failure reasons appear in Spanish in the app when it's in Spanish (#276). The app recognizes each engine sentence (`app/src/engine-text.ts`) and leaves any it doesn't know in English; the reports stay in English. `pnpm build` fails when a sentence no longer matches the engine.
- The Space map is easier to read: glass pieces with name, size and share on top, a soldermask tint per folder shared with its bar in the list, a preview of what each big folder holds, and folders that hold a single folder open straight through it.


### Changed

- The app and the repository are now **Workbench Station** (`osozzz/Workbench-Station`; the old URL redirects). The app's identifier is `com.osozzz.workbenchstation`.

### Fixed

- Switching views no longer shifts the content sideways when one view needs a scrollbar and another doesn't, and Updates shows a single line instead of an empty list and dock before the first audit.
- The `desktop-app` CI job caches Tauri's tools and retries the build, because downloading NSIS sometimes fails on GitHub runners.
- On Windows PowerShell 5.1, a command that finished almost at once could be logged without an exit code, so an update that succeeded could show as failed. The executor now starts commands with `Process.Start`, which keeps the exit code. A prompt still reads end-of-input, and a child process left running still can't hold the action open.
- Comparing two real audit reports failed when WinGet listed a package more than once ("duplicate reliable packageId"), which `winget list` does for each architecture and each version installed side by side. One package ID's installations are now compared as one set, and their versions as the sorted list of distinct versions.

## 2.3.0 — 2026-11-04

### Added

- Editor extensions: VS Code, Cursor, Windsurf and Trae are audited (version and installed extensions), and the plan updates each editor's extensions with its own `--update-extensions`, which only touches outdated ones.
- Pending Windows and driver updates are reported from a read-only Windows Update Agent search (the cached scan when offline) and listed in the plan as manual actions; installing them stays with Windows Update.

## 2.2.0 — 2026-10-26

### Added

- After an `-Apply` run, the PC is audited again automatically and the log records which updates are verified, still pending or resolved. The fresh plan replaces the old one for the next run. `-SkipVerify` turns this off.
- Failed updates explain their cause: known WinGet result codes, programs the installer reports as in use (for example bash.exe for Git), the installer log path, stalled downloads, vendor HTTP 403 and installer-technology changes.
- Before a run, the executor lists running apps that would block their own update and warns when WinGet downloads through Delivery Optimization. `Update-Workstation.ps1 -FixWinGetDownloader` switches WinGet to `wininet` after a confirmation, backing up its settings first.
- Latest-version checks for .NET (SDK), Rust, Go and Python itself, from their official sources. Their policy tracks are now evaluated, and Rust plans `rustup update stable`.

### Changed

- Updating the Android command-line tools is a manual action (Android Studio > SDK Manager), because sdkmanager cannot replace the tools it runs from.

## 2.1.1 — 2026-10-25

### Fixed

- Executed updates are no longer logged as failed. On Windows PowerShell 5.1, which `Run-Update.cmd` uses, the exit code was always empty, so every successful update was counted as a failure.
- The pip action pins the reviewed version (`python -m pip install pip==<version>`). An unpinned upgrade in an elevated shell downgraded pip from 26.2.1 to 25.3.

### Changed

- Chocolatey Python upgrades warn that their installer can change which python is active.

## 2.1.0 — 2026-10-24

### Added

- `Run-Update.cmd ... -Apply -ConfirmAll` updates everything at once. It shows the full validated list, asks you once to type the number of actions, and keeps going past failures, listing them at the end. Per-action confirmation stays the default.

### Changed

- The update plan upgrades tools shared with Chocolatey (Python, VS Build Tools, VC++ 2015+) through WinGet only, the policy's application manager; for Python this is decided per minor version. WinGet's `Microsoft.WSL` upgrade is dropped when `wsl --update` is planned.

### Fixed

- Executor actions no longer hang after the update finished. `flutter upgrade` timed out after 30 minutes because a child process kept the output pipe open. Commands now write their output to files, get an empty stdin, and on timeout are stopped with their partial output kept in the log.

## 2.0.0 — 2026-10-14

The toolkit can now apply updates. Auditing, evaluating, planning and comparing are still read-only. Only the new update executor changes a PC, under `docs/policies/update-execution-safety.md`.

### Added

- `Run-Update.cmd` / `scripts/Update-Workstation.ps1` applies selected update-plan actions. It previews by default. With `-Apply` it asks before every action, stops at the first failure, and writes a log to `reports/update-log/`.
- Only allow-listed commands run. Each one is rebuilt from validated plan fields (package equals the action subject, version equals the target) and never passed to a shell.
- Plans older than 24 hours, or built from a different policy, are refused.
- Manual and high-risk actions never run. Chocolatey actions run only from an elevated shell; the executor never elevates itself.
- A Sprint 11 release gate. The Sprint 7 no-mutation gate exempts only `scripts/Execution` and fails if anything other than `Update-Workstation.ps1` loads it.

### Changed

- **Breaking:** the toolkit is no longer read-only as a whole. Every workstation change goes through `Run-Update.cmd` with an explicit `-Apply` and a confirmation per action.

## 1.3.0 — 2026-10-14

### Added

- Chocolatey is audited (`chocolatey.baseline`): installed and outdated packages. The plan upgrades each unpinned package with `choco upgrade <id> -y`.
- WSL is audited (`wsl.baseline`): version, distributions (never started), and the latest release from GitHub. The plan runs `wsl --update` when WSL is behind.
- Microsoft Store apps known to WinGet are planned with `winget upgrade --id <id> --exact --source msstore`.
- pnpm and every global JavaScript CLI get their latest version from the npm registry. The plan uses `pnpm self-update`, or the manager that installed the CLI (`pnpm add -g` / `npm install -g`).
- pip and uv (PyPI, GitHub releases) and the Android SDK platform-tools and command-line tools (Google's SDK repository manifest) get latest versions and plan actions.
- Tools managed by more than one package manager (for example Python through Chocolatey, WinGet and the Python Install Manager) get a manual consolidation action.
- `python.windowsManager` is evaluated from the WinGet inventory. Manual runtime upgrades say whether WinGet manages the installation.
- The update plan schema moves to 1.1.0 with the new sources.

### Fixed

- ANSI color sequences are stripped from all command output. Angular CLI 21.2.24 was read as 2.24.
- A single Chocolatey output row is parsed correctly.
- The launcher test no longer leaves offline audit reports in the operator's `reports\` folder or overwrites launcher outputs.

## 1.2.0 — 2026-10-14

### Added

- A read-only update plan lists everything on a PC that can be updated. It runs through `Run-Plan.cmd` or `scripts/Plan-WorkstationUpdate.ps1` and writes `update-plan.json` and `update-plan.txt`. Policy deviations and every reliable WinGet upgrade become ordered actions, from low to high risk. Each action has the exact command that would run (or is marked manual), its risk, and whether it can be undone. Nothing is executed.
- The update plan has a normalized contract (`schemas/update-plan.schema.json`), with fixtures and invariant checks.
- A Sprint 10 release gate maps the phase-2 criteria of #159 to evidence.

### Changed

- The README and the runbook now center on keeping one PC up to date: audit, evaluate, plan. Comparing two PCs is an optional extra.

### Fixed

- Evaluation and plan JSON are byte-identical on Windows PowerShell 5.1 and PowerShell 7. Version 5.1 used to escape `<`, `>`, `&` and `'`.

## 1.1.0 — 2026-10-14

### Added

- A read-only policy evaluation compares an audit report with `config/workstation.policy.json`. It runs through `Run-Evaluate.cmd` or `scripts/Evaluate-Workstation.ps1` and writes `evaluation.json` and `evaluation.txt`. Each policy setting is reported as `compliant`, `deviation`, `unknown`, or `not-evaluable`, with references to the evidence behind it. Output is deterministic and privacy-safe, and it is byte-identical on Windows PowerShell 5.1 and PowerShell 7.
- The workstation policy has a JSON schema (`schemas/workstation-policy.schema.json`), validated in CI. Audit-safety switches are pinned to their safe values.
- The evaluation output has a normalized contract (`schemas/policy-evaluation.schema.json`), with fixtures and invariant checks.
- A Sprint 9 release gate maps the phase-1 criteria of #159 to evidence. The rule catalog is checked against the policy in both directions.

## 1.0.1 — 2026-10-13

### Fixed

- WinGet inventory and upgrades are parsed on Spanish (and other non-English) Windows. Native command output is decoded as UTF-8 in every execution path, Spanish table patterns now match on Windows PowerShell 5.1, and the full inventory is captured for parsing. Found by the first real baseline: 0 packages became 260 and 0 upgrades became 39.
- Node-based JavaScript CLIs such as Zoho Catalyst get 60 seconds for version detection.
- Production scripts are ASCII-only, enforced by the Windows PowerShell 5.1 compatibility gate.

## 1.0.0 — 2026-10-13

### Baseline Ready

- Declared the authoritative v1.0.0 coverage: every workstation category mapped to its provider and components, latest-version intelligence availability, safety guarantees, and limitations (`docs/architecture/audit-system-roadmap.md`).
- Added `Run-Compare.cmd` and the operator runbook (`docs/audit/running-the-audit.md`) for auditing PC #1, auditing PC #2 with the same release, and comparing them; added a README quick start.
- Fixed `Run-Audit.cmd` on Windows PowerShell 5.1: default output, configuration, and provider paths were empty under `powershell.exe -File`, so the launcher failed before auditing.
- Fixed UTF-8 decoding on Windows PowerShell 5.1: reports, local configuration, and project manifests without a BOM no longer corrupt non-ASCII text such as accented folder names.
- Gave developer CLI version probes 60 seconds so slow Node-based CLIs such as Heroku report consistently.
- Added the Sprint 8 Baseline Ready gate mapping all twelve acceptance criteria of #12 to evidence, and CI checks for the launchers, default-path audits on Windows PowerShell 5.1, and unencoded reads.
- Validated the release candidate end to end: the documented runbook on both PowerShell hosts with real development roots, schema-valid reports and comparison, and identical results across hosts.
- Updated the repository tool version to `1.0.0`. The first authoritative baselines (PC #1 and PC #2) are taken with this release (#148).

## 0.9.0 — 2026-10-13

### Audit Hardening

- Added a deterministic PSScriptAnalyzer gate, enforced `PSAvoidAssignmentToAutomaticVariable`, and removed assignments to automatic variables.
- Added Pester coverage for audit core, provider contracts, deliberate failure paths, collection safety, individual providers, and privacy boundaries, plus the normalized schema and hardening fixture matrix.
- Validated full provider results at runtime against `provider-result.schema.json` and contract invariants, so malformed provider output becomes an explicit failed provider instead of crashing the audit or producing schema-invalid reports.
- Kept provider command exit codes out of the audit session and made discovery fallback identifiers always valid.
- Fixed providers that failed on workstations without Rust, Go, or configured project roots, and replaced StrictMode-unsafe collection idioms across providers.
- Restored Windows PowerShell 5.1 support (the `Run-Audit.cmd` host) for comparison, online version intelligence, and project/Git discovery, and stopped comparison output from rewriting timestamps by time zone.
- Sized JavaScript version sources for real Node and npm responses, and stopped PowerShell 7 from reporting phantom JavaScript CLI installations; Prisma 8 JSON version output is parsed correctly.
- Declared the supported PowerShell runtime policy (Windows PowerShell 5.1 and PowerShell 7) and added a Windows PowerShell 5.1 compatibility gate plus 5.1 runtime checks in CI.
- Added privacy tests with planted canaries for audit and comparison output, committed-source secret scanning, and a documented local-report versus shareable-output boundary.
- Split CI into stable per-area checks behind the required `validate` aggregator, with resilient pinned-module installation.
- Added the Sprint 7 integration gate mapping all nine acceptance criteria of #11 to evidence and rejecting workstation-mutating invocations in scripts and tests.
- Updated the repository tool version to `0.9.0`.

## 0.8.0 — 2026-09-24

### Cross-PC Comparison

- Added a schema-aware normalized comparison contract with explicit `reference -> target` direction, stable provider/component identity, semantic provider/component states, and deterministic difference ordering.
- Added normalized component and version comparison for installed/missing state, active/default versions, discovered-version sets, installations, command resolutions, and version-intelligence channels without relying on raw terminal output.
- Added PATH and safe environment comparison for scope ordering, duplicate/missing/unresolved entries, approved environment-variable values, persistent cross-scope duplicates, and normalized command precedence.
- Added WinGet/application comparison using reliable package IDs, separate installed-version drift from upgrade availability, and explicit current, upgrade-available, source-unavailable, agreement-required, command-failed, and unknown states.
- Added project/runtime-constraint comparison using path-safe project identity, normalized project types, runtime constraints, package-manager pins, and provider-availability semantics without exposing machine-specific absolute paths.
- Added Git-health comparison for inspection state, branch/upstream configuration, ahead/behind divergence, working-tree state, branch hygiene, and worktree hygiene while excluding absolute repository/worktree paths, commit/object IDs, remote URLs, raw status output, and modified filenames from comparison output.
- Added deterministic machine-readable `comparison.json` output and human-readable `comparison.txt` rendering derived only from the normalized comparison result.
- Preserved unavailable, unknown, not-applicable, partial, reference-only, and target-only semantics in both structured and human-readable outputs.
- Kept machine-specific comparison reports local under the ignored `reports/` boundary; controlled CI outputs are written only to ephemeral storage and removed after validation.
- Added the complete Sprint 6 integration gate using one synthetic reference/target pair across all comparison categories, with 18 deterministic known differences.
- Validated supported audit-schema minor compatibility and explicit failure for unsupported schema majors.
- Validated that an unavailable provider on one machine does not block unrelated comparison categories.
- Kept the comparison runtime read-only: no install, update, remove, repair, environment mutation, provider rediscovery, Git fetch/pull/checkout/reset/clean, or synchronization behavior is performed.
- Updated the repository tool version to `0.8.0` for the Cross-PC Comparison release.


## 0.7.0 — 2026-09-23

### Version Intelligence

- Added a shared version-intelligence runtime for bounded HTTPS source lookups, explicit source identity, checked-at timestamps, deterministic transport injection, and safe normalization of offline, unreachable, HTTP-failure, malformed, and truncated source states.
- Added Node.js version intelligence that reports installed/default evidence alongside Latest LTS and Latest Current while keeping LTS as the configured default track and never treating Current as a mandatory replacement.
- Added npm and pnpm installed-versus-latest intelligence with explicit update availability while reusing existing global toolchain detection.
- Added Angular CLI latest-stable intelligence, TypeScript stable/prerelease channel separation, and Prisma stable/release-candidate channel separation with explicit opt-in/major-migration safeguards.
- Preserved project-local compatibility constraints and version pins separately from global latest-version information so global intelligence cannot overwrite project evidence.
- Added Flutter stable-channel intelligence without channel switching or SDK mutation.
- Added Java intelligence scoped to installed major, distribution/vendor, package type, architecture, and relevant release context; higher majors or different vendors are informative rather than naive direct replacements.
- Added WinGet installed-application and available-upgrade intelligence using non-interactive, review-only inspection with explicit current, upgrade-available, source-unavailable, agreement-required, command-failure, and unknown states.
- Kept WinGet intelligence free of agreement acceptance, bulk upgrade, install, uninstall, and repair behavior.
- Added deterministic Sprint 5 fixture suites for shared source behavior, JavaScript ecosystems, JVM/mobile ecosystems, and WinGet upgrade parsing.
- Added the Sprint 5 integration gate across all 20 built-in providers, including controlled early-provider failure isolation, offline-safe version intelligence, project-local Node/pnpm pin preservation, source/timestamp invariants, WinGet review-only evidence, and temporary report safety.
- Validated that remote/version-source failures do not block local detection or later providers.
- Updated the repository tool version to `0.7.0` so generated audit reports identify the Version Intelligence release correctly.
- Preserved the project rule that version intelligence informs decisions only; workstation mutation and automatic migrations remain outside the read-only audit milestone.


## 0.6.0 — 2026-09-23

### Project & Git Discovery

- Added machine-local development-root configuration through ignored `config/workstation.local.json`, with a committed empty template and bounded project-discovery depth.
- Added `projects.local` bounded discovery that normalizes configured roots, detects duplicates/missing/inaccessible roots, rejects filesystem-root traversal, skips reparse-point descendants, and never falls back to whole-disk or implicit user-profile scanning.
- Added JavaScript/web project detection for Node/package projects plus Angular, Next.js, and Prisma markers using canonical project files only.
- Added project-local Node/package-manager constraint reporting from `.nvmrc`, `.node-version`, `engines`, `packageManager`, lockfiles, and conflicting pin signals without inspecting `node_modules` or invoking package managers.
- Added non-JavaScript project detection for Flutter/Dart, Python, Rust, Go, .NET, Maven, and Gradle using canonical manifests, project files, wrapper metadata, and explicit local runtime/toolchain constraints.
- Preserved project-local runtime/package-manager evidence separately from global runtime/toolchain evidence and kept all Sprint 4 project-classification providers evidence-only with zero normalized component ownership.
- Added read-only Git repository health detection for clean/dirty state, staged/unstaged/untracked/conflicted changes, detached HEAD, missing upstream, locally known ahead/behind/diverged state, and unpushed commits.
- Added Git branch/worktree hygiene intelligence for locally merged cleanup candidates, gone-upstream branches, explicit stale-age evidence, documented branch-prefix deviations, linked/dirty worktrees, and Git-reported prunable worktrees.
- Added configurable `git.branchStaleDays` local policy with a 90-day default and documented advisory-only stale/cleanup semantics.
- Added `git --no-optional-locks` inspection and explicit safeguards preventing fetch, pull, push, checkout, reset, clean, stash, commit, branch deletion, worktree prune/remove, history rewrite, Git configuration mutation, remote-URL collection, or credential-helper inspection.
- Added dedicated synthetic fixtures across bounded project discovery, JavaScript/web classification, non-JavaScript classification, repository health, and branch/worktree hygiene.
- Added the Sprint 4 integration gate and machine-readable acceptance coverage matrix for parent issue #8, mapping all nine acceptance criteria 1:1 to committed validation evidence.
- Validated all 20 built-in providers together, including provider/path failure isolation, bounded ownership, project-path privacy, project-local pin preservation, and controlled Windows integration.
- Validated a single controlled report through Sprint 2, Sprint 3, and Sprint 4 release gates in sequence.
- Kept synthetic repositories, local configuration, and generated JSON/Markdown reports under runner temporary storage and deleted them after validation.
- Preserved the project rule that the first authoritative workstation baseline remains deferred until v1.0.0.


## 0.5.0 — 2026-09-22

### PATH & Environment Intelligence

- Added normalized Machine, User, and effective Process PATH modeling with deterministic scope ordering, duplicate detection, dead-entry detection, unresolved-reference handling, and persistent cross-scope comparison.
- Added a synchronized 16-variable approved environment allowlist covering JavaScript, JVM/mobile, Python, .NET, Rust, and Go tooling while explicitly prohibiting arbitrary environment-variable enumeration.
- Added derived command-to-PATH precedence analysis that preserves active and shadowed command-resolution evidence, maps only provable Process PATH origins, and leaves non-PATH or unmapped origins explicit instead of fabricating positions.
- Added JavaScript precedence intelligence for NVM/Node/npm/pnpm, including stale roots, NVM symlink bypass, command collisions, and evidence-backed PNPM_HOME mismatches.
- Added JVM/mobile precedence intelligence for JAVA_HOME, FLUTTER_ROOT, Flutter-bundled versus standalone Dart, ANDROID_HOME, ANDROID_SDK_ROOT, ADB/platform-tools, and approved PUB_CACHE evidence.
- Added Python/.NET/Rust/Go precedence intelligence for PYENV_ROOT, DOTNET_ROOT variants, CARGO_HOME, RUSTUP_HOME, GOROOT, and GOPATH while avoiding .NET architecture inference and preserving GOTOOLCHAIN=local safety.
- Added dedicated aligned/conflicting synthetic fixtures for all Sprint 3 ecosystem precedence providers; all derived precedence providers own zero components and reuse prior evidence instead of rediscovering runtimes.
- Added the Sprint 3 release integration gate and machine-readable acceptance coverage matrix for parent issue #7, covering PATH normalization, missing/duplicate/unresolved state, command precedence, ecosystem conflicts, approved environment inspection, and arbitrary-environment-dump prevention.
- Validated all 15 built-in providers together, including provider failure isolation, read-only behavior, synchronized environment evidence, non-fabricated PATH origins, and the controlled Windows real-machine audit.
- Kept controlled JSON/Markdown reports outside the repository workspace and deleted them after validation.
- Preserved the project rule that the first authoritative workstation baseline remains deferred until v1.0.0.

## 0.4.0 — 2026-09-21

### Runtime & SDK detection

- Added specialized read-only providers for Windows/PowerShell/WinGet, Node.js and JavaScript tooling, Java/JVM, Flutter/Dart/Android, Python, .NET, Rust/Go, and Git/Docker/developer CLIs.
- Added normalized detection for multiple installations, active/default versions, command-resolution precedence, manager/toolchain relationships, approved environment roots, and partial/unavailable states.
- Added safety guards that prevent audit-time installs, upgrades, authentication/session inspection, Docker daemon/context inspection, and other workstation mutation.
- Migrated specialized ownership out of the transitional command inventory; it now has zero remaining components.
- Expanded provider-specific synthetic fixtures and CI validation across all Sprint 2 ecosystems.
- Added the Sprint 2 integration gate with 42 committed fixtures across 8 ecosystem suites and a controlled Windows runner audit.
- Validated 11 built-in providers together with 47 uniquely owned components, no built-in provider failures, and no report-level errors.
- Fixed normalized array-shape handling for single discovered versions, synchronized approved .NET root variables with aggregate audit context, and corrected empty .NET runtime/workload states.
- Kept controlled real-machine JSON/Markdown reports ephemeral under runner temporary storage and removed them after validation.
- Preserved the project rule that authoritative workstation baselines remain deferred until v1.0.0.


## 0.3.0 — 2026-09-21

### Audit core

- Added normalized Draft 2020-12 schemas for complete audit reports and provider results.
- Documented the provider execution contract, status semantics, evidence rules, version-intelligence states, and schema-versioning behavior.
- Added a shared read-only audit core for safe command execution, command resolution, bounded evidence capture, structured diagnostics, provider status calculation, and explicit environment-variable allowlisting.
- Refactored `Audit-Workstation.ps1` into a deterministic provider orchestrator with isolated provider failure handling and normalized JSON/Markdown aggregation.
- Added transitional providers for host information, generic command inventory, environment/PATH baseline health, and WinGet diagnostics.
- Added synthetic provider/report fixtures and CI validation against the approved schemas, including negative contract cases and documented invariants.
- Preserved the required `validate` check while keeping generated workstation reports local-only and the audit read-only.

## 0.2.0 — 2026-09-21

### Repository foundation

- Added repository ownership and editor configuration.
- Added security policy and structured Issue Forms.
- Added canonical `/docs` information architecture.
- Documented repository governance, worktree hygiene, Issue/Project conventions, audit safety, and release policy.
- Aligned contribution and Pull Request conventions with the project workflow.

## 0.1.0 — 2026-09-17

- Added read-only workstation audit.
- Added cross-PC comparison script.
- Added workstation policy configuration.
- Added repository contribution and pull-request conventions.
- Added automated PowerShell and JSON validation.
- Excluded machine-specific diagnostic reports from version control.
