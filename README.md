# Dotfiles

Personal Windows + WSL developer environment. Setup is built on top of Microsoft's
[WindowsDeveloperConfig](https://github.com/microsoft/WindowsDeveloperConfig) (WDC) as the base "full setup", with this
repo's personal settings layered on top and the WSL side wired up automatically.

> Work in progress, but the top-level `install.ps1` is the supported entry point.

## Quick start

Start with **WinGet** (App Installer), **Git** for the clone, and a writable `Q:` drive for the default paths.
The installer creates the folders, not the Dev Drive itself. To use another drive, change the clone path and
pass `-SrcRoot` and `-ArtifactRoot` as shown below. **WSL and Ubuntu are not prerequisites.**

From an **elevated** PowerShell (Run as administrator) on Windows:

```powershell
git clone https://github.com/asidlo/dotfiles Q:\src\dotfiles
cd Q:\src\dotfiles
.\install.ps1
```

That single command runs everything, end to end:

1. Microsoft's WindowsDeveloperConfig base setup (apps, dark/distraction-free desktop, WSL + Ubuntu).
2. The WSL "Comfort Shell" (`wsl-comfort`), including the `"Comfort Shell Dark"` Windows Terminal scheme.
3. This repo's personal layer (winget packages, fonts, Dev Drive redirection, NFV toolchain, registry tweaks, symlinks).
4. WSL provisioning: create a **non-root** user and (by default) move the distro's VHDX onto the Dev Drive.
5. This repo's WSL-side `install.sh`, run **inside** the distro as that user, automatically.
6. Optionally (`-InstallUpdates`, `-Restart`), every pending winget and Windows update, then a restart.

On a fresh machine, WDC may reboot to enable WSL. Only WDC resumes itself. After logging back in, re-run
`.\install.ps1` with the same options to finish the remaining phases.

## What `install.ps1` does (phases)

| Phase | Action |
|------:|--------|
| 0 | Preflight: require admin, assert `winget`, enable `winget configure`, start the transcript, and ask for everything interactive up front: the WSL password, plus an Azure DevOps sign-in when `Networking-nfv` still has to be cloned (see [Networking-nfv sign-in](#networking-nfv-sign-in)). |
| 1 | Resolve the vendored WindowsDeveloperConfig assets under `vendor\WindowsDeveloperConfig\`. |
| 2 | WDC base setup: check WinGet's DSC executable, re-register the installed DSC app once if it cannot launch, then apply the vendored `dev-config.winget`. When Terminal settings are already symlinked, skip the two units that would overwrite the linked font and default profile. |
| 3 | `wsl-comfort`: WSL + distro + Comfort Shell + Terminal scheme. |
| 4 | Personal layer: the `catalog\*` tasks below (the delta on top of WDC). |
| 5 | WSL provisioning: create the non-root user, clean stale `/root` dotfiles, move the VHDX to the Dev Drive. |
| 6 | Run this repo's `install.sh` inside WSL as that user. |
| 7 | Opt-in with `-InstallUpdates`: `winget-upgrade`, then `windows-update` (see [Updates and restart](#updates-and-restart)). |
| 8 | `verify-baseline`: confirm everything above landed (last, so the WSL user, the VHDX move and any updates are in place first). |

With `-Restart`, the machine restarts 60 seconds after a clean run.

### Parameters

| Parameter | Default | Effect |
|-----------|---------|--------|
| `-Distro <name>` | `Ubuntu` | WSL distro to target for Phases 3, 5 and 6. |
| `-WslUser <name>` | `$env:USERNAME` (lowercased), or the distro's existing non-root default user | Non-root WSL user to create and run `install.sh` as. Must be a valid Linux user name. |
| `-WslPassword <SecureString>` | prompted | Password for that user. Piped to `chpasswd` over **stdin** — never on a command line, never in the transcript. |
| `-ArtifactRoot <path>` | `Q:\.tools` | Dev Drive root for package caches, toolchains, the WSL VHDX and logs. |
| `-SrcRoot <path>` | `Q:\src` | Where repos are cloned. |
| `-NfvRepoUrl <url>` | `…/One/_git/Networking-nfv` | ADO remote for the Networking-nfv clone. |
| `-NfvRepoPath <path>` | `<SrcRoot>\Networking-nfv` | Clone destination and source of VS, workload and .NET SDK requirements. |
| `-VsInstallPath <path>` | auto-detect | Target a specific matching Enterprise installation instead of discovering it with `vswhere`. |
| `-LogPath <path>` | `<ArtifactRoot>\logs` | Transcript + JSON ledger destination. |
| `-MoveWslToDevDrive` | `$true` | Move the distro's `ext4.vhdx` off `C:`. Use `-MoveWslToDevDrive:$false` to opt out. |
| `-CleanStaleRootDotfiles` | `$true` | Remove dotfile symlinks a previous root-run left under `/root`. |
| `-WslTempPasswordlessSudo` | `$true` | Grant `-WslUser` NOPASSWD sudo for the duration of the WSL phases (3 onward), then revoke it. See [WSL and sudo](#wsl-and-sudo). |
| `-ContinueOnError` | `$true` | Collect failures and report at the end instead of aborting on the first one. |
| `-RestartExplorer` | off | Let `dev-settings` restart Explorer (off by default so it can't kill Explorer mid-install). |
| `-InstallUpdates` | off | Run Phase 7: upgrade every winget package with an upgrade, then install pending Windows updates, including an offered feature update. |
| `-Restart` | off | Restart 60 seconds after the run, but only if no step failed (`shutdown /a` cancels). |
| `-NonInteractive` | off | Never prompt; skip anything that would need input (including the Phase 0 Azure DevOps sign-in). |
| `-SkipWdc` / `-SkipWslComfort` / `-SkipPersonal` / `-SkipWsl` | off | Skip Phase 2 / 3 / 4+8 / 5+6. |
| `-SkipNfvClone` | off | Skip sign-in and cloning. The VS task still reads an existing checkout; without one it installs standalone VS 2022 Enterprise. |
| `-SkipDevDriveEnv` / `-SkipVisualStudio` | off | Skip individual Phase 4 tasks. |

```powershell
# Windows only; run install.sh yourself later inside WSL:
.\install.ps1 -SkipWsl

# Re-apply just the personal layer:
.\install.ps1 -SkipWdc -SkipWslComfort -SkipWsl

# Point the whole thing at a different Dev Drive:
.\install.ps1 -ArtifactRoot 'E:\.tools' -SrcRoot 'E:\src'

# Unattended (no prompts, no VHDX move):
.\install.ps1 -NonInteractive -MoveWslToDevDrive:$false

# Personal machine: don't check for, sign in for, or clone Networking-nfv:
.\install.ps1 -SkipNfvClone -SkipVisualStudio

# New machine: set up, install all updates, then restart if nothing failed:
.\install.ps1 -InstallUpdates -Restart
```

### Updates and restart

Both are off by default.

`-InstallUpdates` adds Phase 7, which runs two catalog tasks:

- `winget-upgrade` upgrades each package `winget upgrade` lists, one at a time, so the summary names any that failed.
  Like `winget upgrade --all`, it leaves pinned packages, packages that need explicit targeting (Chocolatey) and
  packages with an unknown version alone. It **holds back** the packages hosting the run (PowerShell 7, Windows Terminal,
  VS Code), because upgrading one closes the console the run lives in. It also holds back App Installer (winget itself),
  which the Store updates. The step shows a warning naming them; upgrade them afterwards from another shell with
  `winget upgrade --id <id>`. NVM for Windows 2.0.0's *"existing installation"* prompt is answered automatically, as in
  Phase 2.
- `windows-update` installs what Windows Update would install on its own (security, quality, driver and definition
  updates) through the Windows Update Agent API, plus the feature update Settings offers with **Download & install**
  (e.g. *Windows 11, version 26H2*). That offer is an *optional* installation, which a search for regular updates never
  returns, so it gets a search of its own, against the service Windows 11 installs OS and feature updates from (*DCat
  Flighting Prod*); regular updates are searched there as well as on Microsoft Update. Optional and preview updates are
  left out, and so are drivers when the `ExcludeWUDriversInQualityUpdate` policy is set. The feature update goes last;
  if it won't install because a restart is pending, the step warns instead of failing, so `-Restart` still happens.
  Some updates are only offered after the restart the previous round asks for, so re-run after restarting to catch
  those. To see what it would install without installing anything (no elevation needed), run
  `catalog\windows-update\script.ps1 -ListOnly`; `-SkipFeatureUpdate` leaves the feature update out.

`-Restart` schedules `shutdown /r /t 60` once the summary is written. It only does so after a clean run: if any step
failed or the run stopped early, the `restart` row in the summary shows `Skipped` with the reason, and the machine stays
up so you can read it. Warnings don't block the restart.

### Networking-nfv sign-in

`nfv-clone` runs in Phase 4, typically after you've stopped watching the run. If Git Credential Manager (GCM) prompts
then, the clone waits on an unattended sign-in window or fails on auth. So Phase 0 checks for `<NfvRepoPath>\.git` and,
when the clone is missing, runs an `nfv-sign-in` step:

1. If `git` isn't on `PATH` yet (fresh machine; WDC only installs it in Phase 2), it installs `Git.Git` with winget.
2. It runs `git ls-remote <NfvRepoUrl> HEAD`, which starts the same GCM sign-in the clone would. Git stores the credential
   on success, so the Phase 4 clone reuses it without prompting. If a credential is already cached, nothing prompts.
3. If the sign-in fails, `nfv-clone` shows as `Skipped` instead of prompting mid-run, and `verify-baseline` reports the repo as
   missing.

The step doesn't run when the repo already exists, with `-SkipNfvClone` or `-SkipPersonal`, or with `-NonInteractive`
(it records as `Skipped`). The clone itself never prompts. For `-NonInteractive`, sign in before starting the run
or use `-SkipNfvClone`.

If Phases 5/6 are skipped (or WSL wasn't ready), run the WSL side by hand from inside the distro:

```bash
cd /mnt/q/src/dotfiles   # or wherever the repo lives
bash ./install.sh
```

## Logs & failure reporting

`install.ps1` never reports success while silently installing nothing. Every phase and every catalog task is wrapped in
a ledger that captures **terminating errors, anything written to the error stream, and non-zero exit codes**, then
prints a summary table at the end:

```
=== Run summary ===
Phase Task                     Status      Exit Duration  Message
----- ------------------------ -------- ------- --------- -------
4     winget-core              Ok             0 00:04:12
4     nfv-clone                Failed         1 00:00:08  authentication failed
...
  12 ok, 1 warning(s), 1 failed, 0 skipped
```

Failures are reprinted underneath with the captured output and a remediation hint, and the process **exits non-zero**
so a wrapper or CI job can detect it.

| Artifact | Location |
|----------|----------|
| Windows transcript | `<ArtifactRoot>\logs\install-<yyyyMMdd-HHmmss>.log` |
| Machine-readable ledger | `<ArtifactRoot>\logs\install-<yyyyMMdd-HHmmss>.json` |
| WSL log | `~/.local/state/dotfiles/install-<stamp>.log` (inside the distro) |

Both Windows paths are printed at the start *and* the end of the run.

## Dev Drive layout

The `devdrive-env` task keeps large build artifacts off `C:` by pointing the toolchains at `-ArtifactRoot`
(default `Q:\.tools`) via **machine-scoped** environment variables:

| Toolchain | Variables |
|-----------|-----------|
| NuGet / .NET | `NUGET_PACKAGES`, `NUGET_HTTP_CACHE_PATH`, `NUGET_PLUGINS_CACHE_PATH`, `DOTNET_CLI_HOME` |
| npm / pnpm / yarn | `npm_config_cache`, `npm_config_prefix`, `PNPM_HOME`, `PNPM_STORE_DIR`, `YARN_CACHE_FOLDER` |
| Go | `GOPATH`, `GOMODCACHE`, `GOCACHE` |
| Rust | `CARGO_HOME`, `RUSTUP_HOME` |
| Python | `PIP_CACHE_DIR`, `UV_CACHE_DIR` |
| vcpkg | `VCPKG_DEFAULT_BINARY_CACHE`, `VCPKG_DOWNLOADS` |
| JVM | `GRADLE_USER_HOME`, `MAVEN_OPTS` |
| Docker | `DOCKER_CONFIG`, `BUILDX_CONFIG`, plus Docker Desktop's WSL disk in `<ArtifactRoot>\docker\data` (see below) |
| Locations | `DEVDRIVE_SRC` (= `-SrcRoot`), `DEVDRIVE_ARTIFACTS` (= `-ArtifactRoot`) |

**Docker Desktop's WSL disk** is placed at install time. Docker only creates its settings on first launch, so there's
nothing for `devdrive-env` to edit when it runs. Instead, `install.ps1` has `winget-core` pass `--wsl-default-data-root=<ArtifactRoot>\docker\data`
to the Docker Desktop installer (via winget `--custom`, on top of the manifest's own switches). `devdrive-env` then only
*checks* where the disk lives and warns if it's elsewhere. It never edits Docker's files, because re-pointing an existing
install by hand orphans its disk. If Docker Desktop was already installed without the flag:

- **Never launched:** `winget uninstall Docker.DockerDesktop`, then re-run `install.ps1`.
- **Already launched:** in Docker Desktop, open **Settings → Resources → Advanced → Disk image location**. Docker moves
  the disk itself.

`-SkipDevDriveEnv` also leaves Docker's disk location at its default.

`DEVDRIVE_SRC` exists so nothing has to hard-code a drive letter. Windows Terminal expands environment variables in
`startingDirectory`, so `powershell\settings.json` uses `%DEVDRIVE_SRC%` and the profiles follow the Dev Drive wherever
it lands (and fall back to the shell's own default directory if the variable is not set yet). Machine-scoped variables
only reach **new** processes, so restart Windows Terminal — or sign out — after a first run.

`…\.npm-global`, `…\cargo\bin` and `…\go\bin` are prepended to PATH. `TEMP`/`TMP` are deliberately **not** redirected.
The WSL distro's `ext4.vhdx` is moved to `<ArtifactRoot>\wsl\<Distro>\` by Phase 5.

### NFV toolchain

Setup reads the **local checkout**, not the tip of a remote branch. `CloudBuild.json` selects the minimum
Visual Studio Enterprise version within one major release. An NFV checkout requesting 17.14 uses VS 2022
and `NFV.vsconfig` (or `.vsconfig` if the former is absent); 18.10 uses VS 2026 and `.vsconfig`.
The two releases can coexist. Setup only imports components into the selected instance.

`dotnet --version` runs from the checkout so the SDK resolver applies `global.json`. If resolution fails,
setup installs that SDK major with WinGet and checks again. A newer SDK elsewhere on PATH is not sufficient.
After switching branches, rerun `.\catalog\visualstudio\script.ps1` and `.\catalog\verify-baseline\script.ps1`
from an elevated shell. Pass `-NfvRepoPath` to both if the checkout isn't at `Q:\src\Networking-nfv`.

### The `Networking-nfv` Terminal profile

`powershell\settings.json` ships a static **Networking-nfv** profile that opens an elevated VS developer shell in
`%DEVDRIVE_SRC%\Networking-nfv` with the repo's dev modules already loaded. `Command Prompt` is the default profile.

The profile itself carries no paths and no logic — it shells out to
[`powershell\nfv-devshell.ps1`](powershell/nfv-devshell.ps1), which resolves everything at launch. Four things about it
are deliberate:

- **Windows PowerShell 5.1, not `pwsh`.** NFV's `onebox.psm1` and `NFVUT.psm1` call `Get-WmiObject`, which was removed
  in PowerShell 6.
- **`AddModules.ps1` is dot-sourced, never run with `-File`.** It defines shell functions (`root`, `src`), sets
  `REPOROOT`/`OUTPUTROOT` and imports a dozen modules into its *caller's* scope; under `-File` all of it would be
  discarded with the script scope, leaving a prompt with nothing loaded.
- **`vswhere` follows the checkout.** Only a launchable Enterprise instance in the requested release range with MSBuild is eligible.
- **Elevation goes through `sudo`, not `"elevate": true`.** Terminal's own `elevate` cannot put an elevated tab in an
  unelevated window, so it always spawns a *separate* window. `sudo` in inline mode keeps it as a tab — hence the
  `sudo-inline` task. The profile does **not** pass `--inline`, because sudo exits with an error when a mode is
  requested that the machine setting disallows; omitting it degrades to a new window instead of failing outright.

Terminal expands `%VARS%` in `startingDirectory` but **not** in `commandline`, which is why the profile's command line
re-derives `DEVDRIVE_SRC` in PowerShell rather than relying on Terminal to expand it.

## Vendored WindowsDeveloperConfig

`vendor\WindowsDeveloperConfig\` contains the WDC assets used as the base (the `dev-config.winget` DSC document and the
`wsl-comfort` orchestrator), copied verbatim and pinned to an upstream commit. WDC is MIT-licensed; its `LICENSE` is
included. See [`vendor\WindowsDeveloperConfig\PROVENANCE.md`](vendor/WindowsDeveloperConfig/PROVENANCE.md) for the exact
source commit, what is vendored, and how to re-sync to a newer WDC.

## Personal layer: catalog tasks (`catalog/`)

Discrete, idempotent tasks that `install.ps1` Phase 4 runs in order. They can also be composed standalone as Dev Box
catalog tasks.

| Task | Purpose | Run by `install.ps1`? |
|------|---------|-----------------------|
| `winget-core` | Install personal winget tooling **not** covered by WDC (Docker, Starship, eza, zoxide, fd, bat, ripgrep, Clink, fzf, Neovim, lazygit, Go, vim, AzCopy, Teams, Azure CLI, LLVM, Rustup). | ✅ |
| `choco-fonts` | Install Meslo Nerd Font via Chocolatey (idempotent). | ✅ |
| `modules-install` | Install `Az` & `PSDesiredStateConfiguration` PowerShell modules, with up to three attempts per missing module. | ✅ |
| `devdrive-env` | Point NuGet/npm/Go/Rust/Python/vcpkg/JVM/Docker caches at the Dev Drive (machine scope). | ✅ |
| `nfv-clone` | Clone `Networking-nfv` from ADO into `-NfvRepoPath` (no-op if already present). | ✅ |
| `visualstudio` | Resolve the NFV SDK and Enterprise release, then import and verify the checkout's VS components. | ✅ |
| `path-llvm` | Append `C:\Program Files\LLVM\bin` to PATH if present. | ✅ |
| `windows-features` | Enable VirtualMachinePlatform, Containers, WSL, Hyper-V. | ✅ |
| `agency` | Install the `agency` CLI via `aka.ms/InstallTool.ps1` and rehydrate PATH. | ✅ |
| `copilot-plugins` | Ensure the GitHub Copilot CLI is present and install the `anvil` plugin. | ✅ |
| `copilot-providers` | Merge the Microsoft Foundry model provider (`copilot\providers.foundry.json`) into `~\.copilot\providers.json`. See [Copilot CLI: Foundry models](#copilot-cli-foundry-models). | ✅ |
| `wsl-bootstrap` | WSL distro install/config + `etc\wsl.conf` + `win32yank`. | ✅ |
| `docker-wsl-integration` | Turn on Docker Desktop's WSL integration for the default distro and `-Distro` in `settings-store.json`. Skips with a warning if Docker Desktop has never been launched or is running. | ✅ |
| `dev-settings` | Registry/UX tweaks: UAC, dark theme, taskbar/Start cleanup, clocks, explorer, privacy. | ✅ |
| `sudo-inline` | Put Sudo for Windows into **inline** mode so the elevated `Networking-nfv` profile stays a tab instead of taking over a new window. | ✅ |
| `dotfiles-links` | Symlink gitconfig, Starship, Clink, Neovim, Terminal settings and icons. Existing files and directories are renamed to `.pre-link.bak` (numbered if needed) rather than deleted. For an existing Clink directory, only the configuration is linked so open history files stay in place. | ✅ |
| `terminal-profiles` | Add a `settings.json` entry for every fragment profile (Ubuntu, Comfort Shell, Copilot) and every Visual Studio developer prompt (un-hiding the older instances' prompts Terminal hides), and clear Windows Terminal's `generatedProfiles` if another dynamic profile is still unlisted, so none of them get auto-hidden. | ✅ |
| `verify-baseline` | Check core tools, links, NFV checkout, SDK, VS readiness and components, Azure packaging target, agency, anvil, dev-drive vars, WSL, Terminal profiles and sudo mode. | ✅ as Phase 8, after the WSL phases |
| `winget-upgrade` | Upgrade every package `winget upgrade` lists, one at a time, holding back the packages hosting the run. | ✅ as Phase 7, with `-InstallUpdates` |
| `windows-update` | Install the updates Windows Update would install on its own, plus an offered feature update, via the Windows Update Agent API. | ✅ as Phase 7, with `-InstallUpdates` |
| `appx-prune` | Remove non-essential AppX packages (curated keep-list). | ❌ too destructive; run by hand |
| `powershell-profiles` | Deploy `WindowsPowerShell` & `PowerShell` profile scripts from the repo. | ❌ profiles already sync from OneDrive |

> `anvil` is installed with `copilot plugin install burkeholland/anvil`. That form emits a *"direct plugin installs are
> deprecated"* warning, but no marketplace currently publishes anvil, so there is no `anvil@marketplace` to switch to.
> The warning is allow-listed so it never shows up as a failure.

### Copilot CLI: Foundry models

`copilot-providers` adds models deployed in Microsoft Foundry to Copilot CLI's model picker, under the `foundry`
provider. They keep working when GitHub-hosted models are down, and they bill the Azure subscription instead of the
Copilot subscription, but only when you pick one: `/model`, or `copilot --model foundry/grok-4.7`.

- `copilot\providers.foundry.json` lists the endpoint and the deployments. To add a model, deploy it in Foundry (name
  the deployment after the model), add it here, re-run `catalog\copilot-providers\script.ps1` and restart Copilot CLI.
- The task **merges** this into `~\.copilot\providers.json` instead of symlinking it. Copilot CLI writes models you add
  from `/model` into that file, API keys included, and this repo is public.
- There is no API key. The provider's `apiKeyCommand` runs `copilot\foundry-token.ps1`, which gets an Entra token from
  `az` (so `az login` first) and caches it until shortly before it expires.
- On WSL and Linux, `install.sh` does the same with `bin/copilot-providers-merge` (needs `python3`) and
  `copilot/foundry-token.sh`. `az login` there too: WSL has its own Azure CLI sign-in.

### Customizing winget packages

`winget-core` takes a real string **array**: `-Packages 'Neovim.Neovim','Microsoft.AzureCLI'`. Omit it to use the
curated list. Packages already installed by WDC (Python, Node.js, Windows Terminal, PowerToys, Git, VS Code, PowerShell,
uv, …) are intentionally left out of `winget-core`. `-DockerDataRoot <path>` sets Docker Desktop's WSL disk location on a
fresh install. `install.ps1` passes `<ArtifactRoot>\docker\data` unless `-SkipDevDriveEnv` is set.
If elevated WinGet rejects a user-scope portable install (`0x8A15007D`), `winget-core` retries that package once
with `--scope machine`. Phase 2 uses the same installer for `uv` before WDC runs because the elevated WinGet DSC
resource can't request machine scope. Other packages keep their default scope.

## Using tasks in Dev Box

The `catalog/*` tasks can be attached as a Dev Box catalog and referenced declaratively:

```yaml
tasks:
  - name: windows-features
  - name: winget-core
    parameters:
      packages: "Neovim.Neovim Microsoft.AzureCLI"
  - name: choco-fonts
  - name: devdrive-env
    parameters:
      artifactRoot: "Q:\\.tools"
  - name: dev-settings
  - name: sudo-inline
  - name: dotfiles-links
  - name: terminal-profiles
  - name: modules-install
  - name: path-llvm
  - name: verify-baseline
```

## WSL side (`install.sh`)

`install.sh` (auto-run by Phase 6, or runnable by hand inside WSL) symlinks shell configs and best-effort installs CLI
tooling (fd, fzf, bat, ripgrep, zoxide, direnv, treehouse, eza, btop, starship, zsh, gh, az, and — outside
codespaces/devcontainers — rust, lazygit, nvim, go, npm, dotnet, tmux, agency, copilot + anvil). It self-locates via
`realpath`, so running it from the repo (including the `/mnt/...` Windows mount) works. `.gitattributes` keeps repo
`*.sh` files `LF` so they run correctly under WSL.

Like the Windows side, it records every tool install in a ledger and prints a summary at the end rather than aborting on
the first failure; only symlink creation stays fail-fast. It may prompt for your WSL `sudo` password (e.g. `locale-gen`);
run it in an interactive terminal. On Ubuntu, Debian, Mariner, and Azure Linux a root invocation installs `sudo` first
when it is missing (via `scripts/ensure-sudo.sh`); a non-root user without `sudo` must run `scripts/ensure-sudo.sh` as
root once, then rerun `install.sh`.

Each step runs with its **stdin closed**. A step that stops to ask a question has nobody to answer it, and because
stdout is piped through `tee` the prompt can stay buffered while the run just looks frozen — which is what VS Code's
`copilot` shim did with *"Install GitHub Copilot CLI? ['y/N']"*. With `/dev/null` on stdin the same prompt fails
immediately, lands in the step log, and the summary points at it.

`install.sh` also links `pbcopy`, `pbpaste`, `open` and `xdg-open` from `bin/` into `~/.local/bin`. `xdg-open` is there
for the auth flows rather than for you: the NuGet credential providers launch their device-code browser through it and
GCM searches `$PATH` for it before anything else, yet Azure Linux ships no `xdg-utils`. On a display-less remote the
shim hands the URL to the VS Code client's browser helper.

### Windows interop shims

`etc/wsl.conf` sets `appendWindowsPath=false` so the ~15 Windows directories stay out of `$PATH` inside WSL. The side
effect is that Windows executables stop resolving by name, which silently breaks anything that looks them up with
`command -v` — the Agency installer shells out to `cmd.exe` and fails sign-in with *"Error obtaining access token …
Authentication failed"*, `bin/pbcopy` degrades to its OSC52 fallback, `bin/open`'s `cmd.exe /c start` fallback dies,
and `docker login` (so `az acr login` and devcontainer `initializeCommand`s that call it) fails with *"error storing
credentials … `docker-credential-desktop.exe`: executable file not found in $PATH"*.

`scripts/wsl-interop-shims.sh` (the first step `install.sh` runs) symlinks `cmd.exe`, `clip.exe`, `wsl.exe`,
`powershell.exe` and `explorer.exe` into `~/.local/bin`, plus VS Code's `code` launcher and Docker Desktop's
`docker-credential-desktop.exe` when they're installed. That keeps the clean `$PATH`, needs no `sudo`, and leaves
interop itself untouched — the symlinks still execute through `binfmt_misc`. Run it by hand any time:

```bash
bash scripts/wsl-interop-shims.sh
```

It is idempotent and refuses to overwrite a non-symlink of the same name.

On Ubuntu and other apt-based WSL distros without `wslu`, `scripts/agency.sh` installs a small `wslview`
fallback in `~/.local/bin`. It passes a file or URL to Windows PowerShell as data, keeping `&` and other
query-string characters intact. The WSL browser bridge also looks in that directory.

### Non-root WSL user

`wsl-comfort` suppresses the Ubuntu OOBE, so a fresh distro has **no user other than `root`** — which is why an earlier
run linked every dotfile into `/root`. Phase 5 fixes that:

1. `scripts\wsl-provision-user.sh` creates `-WslUser` with a zsh shell, adds it to `sudo`/`wheel`/`adm`, sets the
   password from **stdin** (never from a command line), and writes `[user] default=` into `/etc/wsl.conf`.
2. `scripts\wsl-clean-root-dotfiles.sh` removes the stale `/root` symlinks — but **only** entries that are symlinks
   resolving back into this repo. Real files and legitimately-installed trees (`/root/.nvm`, `.cargo`, `.rustup`,
   `.tmux/plugins`, …) are left alone.
3. The distro's `ext4.vhdx` is moved to `<ArtifactRoot>\wsl\<Distro>\` (skipped, not failed, if the drive can't hold it).

Phase 6 then runs `install.sh` as `wsl -d <Distro> -u <WslUser>`.

### WSL and sudo

`Invoke-Step` captures WSL output through a PowerShell pipeline, so the distro is handed **no controlling pty**.
`/dev/tty` still exists as a device node inside WSL, so a naive `[ -e /dev/tty ]` check passes and `sudo -v` prompts on
a terminal nobody can answer — the step then dies on sudo's five-minute `passwd_timeout`. And because sudo's default
`timestamp_type=tty` degrades to `ppid` without a tty, even an answered prompt would not carry into the per-tool
scripts `install.sh` spawns; each would prompt again.

So the run is bracketed instead:

1. `scripts\wsl-sudoers-temp.sh grant <user>` writes `/etc/sudoers.d/99-dotfiles-install` (`0440 root:root`), validated
   with `visudo -cf` **before** it is installed and verified with `runuser … sudo -n true` afterwards.
2. Every WSL step runs. Their `sudo -n true` fast path succeeds, so nothing ever prompts.
3. `scripts\wsl-sudoers-temp.sh revoke` removes it from a `finally` block. A leftover from a killed run is also revoked
   before each grant, and the revoke runs even when `-WslTempPasswordlessSudo:$false`.

The grant is taken **before Phase 3**, not at Phase 6. `wsl-comfort` (Phase 3) authenticates sudo three separate times
of its own — twice in `comfort-shell-bootstrap.sh` and once in the Homebrew installer it spawns — so granting at Phase 6
left those prompting. On a first run the distro or `-WslUser` may not exist that early; the grant then records `Skipped`
and Phase 6 takes it instead. Revocation is idempotent and runs from the script's **top-level** `finally`, so the
drop-in is removed even if a later phase throws.

Use `-WslTempPasswordlessSudo:$false` to opt out; `install.sh` will then require an interactive shell, and now fails in
under a second with instructions instead of hanging for five minutes.

## Idempotency & re-runs

- Every `install.ps1` phase is safe to re-run; re-run the whole script after any WDC reboot.
- Chocolatey bootstrap only runs if `choco` is missing; fonts/modules check before installing.
- LLVM PATH edit only happens if not already present.
- `devdrive-env` skips any variable already pointing at the right place.
- `nfv-clone`, `visualstudio`, `agency` and `copilot-plugins` all no-op when the target is already there.
- `verify-baseline` exits non-zero if any required item is missing (useful in CI/image validation), and `install.ps1`
  propagates that as a failed step, listing the missing items under it in the run summary.

## Troubleshooting

| Symptom | Resolution |
|---------|------------|
| `winget configure` not available | Update **App Installer** from the Microsoft Store; Phase 0 also runs `winget configure --enable`. |
| WDC fails on `Microsoft.Windows/Registry` with DSC 3.3 | [microsoft/winget-cli#6770](https://github.com/microsoft/winget-cli/issues/6770): with WinGet before 1.31, Phase 2 uses a SHA-256-verified DSC 3.2.3 archive cached under `<ArtifactRoot>\wdc`. It temporarily enables `ConfigurationProcessorPath` if needed and restores the previous setting in `finally`. To retry only WDC, run `.\install.ps1 -NonInteractive -SkipPersonal -SkipWsl -SkipWslComfort`. |
| WDC step rebooted | Log back in and re-run `.\install.ps1`. |
| "The Windows Subsystem for Linux is not installed" before Phase 1 | Older versions called the Windows `wsl.exe` stub to look up a user before installing WSL. Preflight now checks for a registered distro first. Leave WDC enabled for first-time setup. |
| WDC step paused on an *"existing NVM for Windows installation was detected"* dialog | NVM for Windows 2.0.0's installer shows that prompt even when silent. Phase 2 now answers **Yes** automatically; if it still appears (e.g. running `winget configure` by hand), click **Yes**. |
| `wdc-base-setup` shows **Warning**: *"WDC NodeJS unit tried to install OpenJS.NodeJS.LTS … over the newer Node.js …"* | A newer Node.js MSI is already installed (e.g. via nvm), winget doesn't match it to `OpenJS.NodeJS.LTS`, and the LTS MSI won't downgrade it (1603, "A later version of Node.js is already installed"). This is harmless and Node is present. It only counts as a warning when `NodeJS` is the *only* failed unit. To silence it, uninstall the standalone "Node.js" entry and let nvm manage Node. |
| A step failed | Read the summary table at the end of the run; each failure lists captured output and a remediation hint. Full detail is in `<ArtifactRoot>\logs\install-<stamp>.log`. |
| `-Restart` didn't restart | The `restart` row in the summary says why: a step failed, or the run stopped early. Fix it, then restart by hand or re-run with `-Restart`. |
| `winget-upgrade` shows **Warning**: *"held back Microsoft.PowerShell …"* | Expected when a package hosting the run has an upgrade: upgrading it would close the console. Run `winget upgrade --id <id>` from a different shell (for pwsh, from Windows PowerShell). |
| `windows-update` failed with *"the Windows Update service (wuauserv) is disabled"* | Set the **Windows Update** service back to *Manual* (`Set-Service wuauserv -StartupType Manual`), or drop `-InstallUpdates`. Policy-managed machines may re-disable it; update them through their management tool. |
| Settings still offers *Windows 11, version …* after `-InstallUpdates` | Fixed: that **Download & install** offer is an optional installation, and `windows-update` used to search only for regular ones. Run `catalog\windows-update\script.ps1 -ListOnly` to see what it finds now. If `windows-update` warns that the feature update was *left for after the restart*, restart, then re-run it. |
| `nfv-sign-in` failed (or `nfv-clone` shows *"Phase 0 nfv-sign-in failed"*) | Run `git ls-remote <NfvRepoUrl> HEAD` and complete the GCM sign-in, then re-run `install.ps1`. Pass `-SkipNfvClone` if you don't need the repo on this machine. |
| `nfv-clone` failed on auth | Sign in to Git Credential Manager, then `git clone <NfvRepoUrl> <NfvRepoPath>` by hand, or re-run `install.ps1`. |
| `visualstudio` can't read the NFV manifests | Check `nfv-clone` and the checkout's `CloudBuild.json`, `global.json` and VS configuration. Use `-SkipVisualStudio` to omit toolchain setup and verification. |
| Visual Studio reports a restart or missing components | Restart after installer exit `3010`, then rerun setup. Check `%TEMP%\dd_installer_*.log` for component IDs unavailable on your architecture; a successful import can still omit them. |
| `NFV Azure packaging` is missing | The App Gateway project imports `Microsoft.WindowsAzure.targets` from Azure Cloud Services tools. If unavailable for this VS release or architecture, use a supported build environment. The SDK alone doesn't supply this import. |
| Phase 5/6 skipped ("distro not ready") | Ensure the distro exists (`wsl -l -v`), then re-run `.\install.ps1` or run `install.sh` by hand inside WSL. |
| Dotfiles landed in `/root` | An older run had no non-root user. Re-run `install.ps1`; Phase 5 creates the user and cleans the stale `/root` links. |
| VHDX move failed | Free space on the target drive, or `-MoveWslToDevDrive:$false` to leave it on `C:`. |
| `install.sh` errors on `\r` | Ensure `*.sh` files are `LF` (enforced by `.gitattributes`; run `git add --renormalize .` if needed). |
| `wsl-install-sh` failed after ~5 minutes on sudo | Fixed: the run now grants temporary passwordless sudo, see [WSL and sudo](#wsl-and-sudo). If `wsl-sudo-revoke` reported a warning, remove `/etc/sudoers.d/99-dotfiles-install` by hand. |
| Prompted for your WSL sudo password during `wsl-comfort` | Fixed: the grant moved from Phase 6 to before Phase 3. If `wsl-sudo-temp` shows `Skipped`, the distro or user did not exist yet — expected on a first run. |
| Terminal profiles (WSL, Comfort Shell, VS dev shells) missing from the dropdown | Terminal remembers every generated profile in `state.json` and force-hides the ones that are no longer in `settings.json`, so deleting a `profiles.list` entry by hand hides that profile *permanently*. Run `catalog\terminal-profiles\script.ps1`: it adds fragment profiles (WSL distros, Comfort Shell, Copilot) and VS developer prompts back to `settings.json`, which works with Terminal open (restart Terminal if the dropdown doesn't change). For another dynamic profile, such as Azure Cloud Shell, close **every** Terminal window first, run it, then start Terminal again. |
| Only the VS 18 developer prompts show in Terminal, not **VS 2022**'s | Terminal only shows the prompts for the newest Visual Studio, and writes the older instances' entries with `"hidden": true`. `terminal-profiles` sets those to `false` and adds entries for any instance that isn't listed yet; an entry you've customised beyond `guid`/`name`/`source`/`hidden` is left alone. Run `catalog\terminal-profiles\script.ps1`, then restart Terminal if they still don't show. |
| `verify-baseline` reports **Terminal fragment profiles** missing on a first run | Fixed. The WSL profile's GUID is derived from the local distro ID, and Terminal remembered it (via `wsl-comfort`'s reload) before `dotfiles-links` swapped in the repo's `settings.json`, which only has other machines' Ubuntu entries. `terminal-profiles` now appends the missing entry. On a machine set up before the fix, run `catalog\terminal-profiles\script.ps1`; Terminal can stay open. |
| Terminal wrote new `profiles.list` entries into `powershell\settings.json` | Expected. Terminal (or `terminal-profiles`) persists a stub for each generated profile, and their GUIDs are machine-specific (the WSL one is derived from the local distro ID, the VS ones from the instance ID). Commit or ignore them, but don't prune them — see the row above. |
| Terminal opens in the wrong drive | `%DEVDRIVE_SRC%` isn't set in that process. Re-run `devdrive-env`, then restart Windows Terminal (machine variables only reach new processes). |
| `Networking-nfv` opens in a **separate window** instead of a tab | Sudo isn't in inline mode on that machine. Run `catalog\sudo-inline\script.ps1` from an elevated shell (`sudo config` reports the current mode). |
| `Networking-nfv` warns "repo not found" or "Visual Studio not found" | The launcher degrades instead of dying, so the tab stays usable. Run `catalog\nfv-clone\script.ps1` or `catalog\visualstudio\script.ps1`, then open a new tab. |
| `Networking-nfv` prompts for UAC every time | Expected — `sudo` elevates per launch. Use the `Developer PowerShell for VS 2022` profile when you don't need admin. |
| `agency` reports "Error obtaining access token" / "Authentication failed" | The Agency installer runs `cmd.exe`, which `appendWindowsPath=false` removes from `$PATH`. Run `bash scripts/wsl-interop-shims.sh`, then `bash scripts/agency.sh` — see [Windows interop shims](#windows-interop-shims). `install.sh` now does both automatically. |
| `pbcopy` doesn't reach the Windows clipboard, or `open` fails in WSL | Same cause as the row above: `clip.exe` / `cmd.exe` aren't on `$PATH`. Run `bash scripts/wsl-interop-shims.sh` and open a new shell. |
| Devcontainer build, `az acr login` or `docker login` in WSL fails: *"error storing credentials … `docker-credential-desktop.exe`: executable file not found in $PATH"* | Docker Desktop sets `"credsStore": "desktop.exe"`, and the helper isn't on `$PATH`. Docker's WSL integration links it into `/usr/bin`, but only as a symlink into `/Docker/host`, which dangles whenever that mount is missing, so turning the integration on doesn't fix it reliably. Run `bash scripts/wsl-interop-shims.sh` to link the Windows binary into `~/.local/bin`, then retry (**Dev Containers: Rebuild and Reopen in Container**). New installs do this automatically if Docker Desktop is installed before `install.sh` runs. |
| `install.sh` hangs on `copilot.sh` until you press Enter | Fixed. VS Code's Copilot Chat extension puts its own `copilot` shim on `$PATH` in integrated terminals; `command -v` found it, so the script skipped the install and the shim then asked *"Install GitHub Copilot CLI? ['y/N']"* on a stdin nobody was reading. `scripts/copilot.sh` now resolves past that shim, and every step runs with stdin closed. |
| `dotnet.sh` fails with `/usr/local/bin/xdg-open: Permission denied` | Fixed. The devcontainer-credprovider installer writes its own `xdg-open` shim to `/usr/local/bin`, which a non-root user cannot do, and its `set -e` failed the whole step over it. `scripts/dotnet.sh` now links `bin/xdg-open` into `~/.local/bin` and passes `SKIP_XDG_OPEN=true`. |
| Missing tool after `winget-core` | Confirm the winget ID (`winget search <name> --source winget`); re-run with an explicit `-Packages` override. |
| `devdrive-env` warns *"Docker Desktop … WSL disk …"* | Docker Desktop was installed before it could be given `--wsl-default-data-root`. See [Dev Drive layout](#dev-drive-layout) for the uninstall-and-re-run or Settings-UI fix. |
| Font not in terminal | Log off / rebuild font cache; verify Meslo under `%WINDIR%\Fonts`. |
| Symlink errors | Ensure the repo path is accessible; check permissions and OneDrive sync state. |
