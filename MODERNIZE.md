# Dotfiles modernization checklist

Goal: one repo, reproducible on any machine (WSL, work Mac, future Arch + Hyprland laptop), no dead paths.
Managed with **chezmoi** (copy mode, source at the default `~/.local/share/chezmoi`).
Each step is shown as a diff and confirmed before it's applied.

## Phase 0: Baseline
- [x] 0.1 Commit the current uncommitted changes (bashrc, .gcloudrc deletion, tmux)

## Phase 1: Repo hygiene
- [x] 1.1 Fix `.gitmodules`: drop the bogus `nvim/.config/nvim/` entry, set the real branch
- [x] 1.2 Drop the fzf submodule; delete `fzf/.fzf.bash`
- [x] 1.3 Delete clutter: `rofi/config.rasi.bk`, `Scripts/testscript.sh`
- [x] 1.4 Track the global git ignore; remove the broken `excludesFile`

## Phase 2: Move to chezmoi
- [x] 2.1 Local override hooks: `~/.bashrc.local`, `[include] ~/.gitconfig.local`
- [x] 2.2 Group packages: common (bash git inputrc nvim tmux gitui util bin) vs x11 (legacy i3 laptop). Becomes `.chezmoiignore` rules in 2.7
- [x] 2.3 `bootstrap.sh` for stow. Superseded; removed in 2.10
- [x] 2.4 Install chezmoi on this machine (`~/.local/bin/chezmoi`, v2.75.0)
- [x] 2.5 Restructure: `.chezmoiroot` = `home/`, rename packages to chezmoi names (`dot_`, `executable_`). Renames only
- [x] 2.6 `.chezmoi.toml.tmpl`: work out OS/WSL automatically, ask once for machine flags (e.g. x11)
- [x] 2.7 `.chezmoiignore`: legacy X11 configs only where asked for; skip Linux-only files on the Mac
- [x] 2.8 `.chezmoiexternal.toml`: nvim and fzf-git.sh as external git repos (drop both submodules; keep the dirty nvim edits)
- [x] 2.9 Packages: mise config (`fzf eza fd bat delta ripgrep uv gh`) + a `run_onchange` script that runs `mise install`; README lists system packages
- [x] 2.10 Remove `bootstrap.sh` + `templates/`; README: `chezmoi init --apply matefehervari`
- [x] 2.11 Deployed here (2026-12-25): repo at `~/.local/share/chezmoi`, nvim checkout now standalone, backups in `~/.dotfiles-backup/2026-12-25/`. **`.bashrc`, `.profile`, `.bash/`, `.gitconfig` are held back** in `.chezmoiignore` until phases 3, 5, 6; remove that block as each goes live
- [ ] 2.12 Work Mac: Brewfile, templates for BSD-tool differences (no `ls --color`/`dircolors`)

## Phase 3: bashrc rewrite
- [ ] 3.1 `path_add` helper (dedupes, skips missing dirs); replace the PATHS array; `$HOME` instead of `/home/mate`
- [ ] 3.2 Remove dead exports/PATH entries (uni, Atom, Bluespec, RISC-V, jdk-17, maven, weylus, go, nodejs, polybar…)
- [ ] 3.3 Rename `NVIM` → `NVIM_CFG`; fix the `TEXINPUT` typo (or drop it)
- [ ] 3.4 Guard optional tools (eza, bat, fd, delta, trash); stop aliasing `rm`
- [ ] 3.5 Fix aliases: `pls` → function, drop `pythonenv`/`py`/`todo`/`fgrep`/`egrep`/`g++`/`mvnc`/old `cd` aliases
- [ ] 3.6 Move `bind` lines into `.inputrc`
- [ ] 3.7 History: bigger size, lighter sync
- [ ] 3.8 fzf setup: guarded `eval "$(fzf --bash)"`, guarded fzf-git
- [ ] 3.9 venv auto-activation (uv-only setup): lighter hook that searches parent dirs, or drop it for `uv run`
- [ ] 3.10 Per-machine branching in the bashrc through chezmoi templates (`dot_bashrc.tmpl`, `.chezmoi.os` / `.wsl`), so each machine gets a clean file with no runtime checks: WSL PATH filter, macOS/BSD vs GNU tools, `~/.local/bin`, mise activation
- [ ] 3.11 Remove nvm/ghcup/cargo duplication (each sourced once, guarded)

## Phase 4: ps1 + completions
- [ ] 4.1 Strip dead code from `ps1.bash`; wrap colour codes in `\[ \]`; use `git branch --show-current`; add to `PROMPT_COMMAND` instead of overwriting it
- [ ] 4.2 Delete `.tmux_completion.sh` (bash-completion ships tmux completion); clean up `.custom_completions`

## Phase 5: .profile
- [ ] 5.1 Set PATH/XDG before sourcing `.bashrc`; export `XDG_CONFIG_HOME`; guard cargo/opam/ghcup/Toolbox

## Phase 6: gitconfig
- [x] 6.1 Fix `excludesFile` (done in 1.4)
- [ ] 6.2 Git identity from chezmoi data (`name`/`email`, kept in the local chezmoi.toml, not the repo). Work Mac: work identity by default, plus `[includeIf "gitdir:~/<personal dir>/"]` pointing at a personal file that overrides name, email and signing key (new prompts: personal dir, signing key). Credential helper per OS
- [ ] 6.3 Set pager to delta (guarded), `zdiff3`, `Gvdiffsplit`, and modern defaults (`push.autoSetupRemote`, `rerere`, etc.)

## Phase 6b: tmux
- [ ] 6b.1 `dot_tmux.conf.tmpl`: URL opener per OS (`open` on macOS, `xdg-open` on Linux, `wslview`/`explorer.exe` on WSL); replace `fzf-tmux` with `fzf --tmux`
- [ ] 6b.2 Work overlay: `tmux-break-to-branch.sh` binding (and similar work-only bits) only on the work Mac, via a `work` flag in `.chezmoi.toml.tmpl`

## Phase 7: Legacy laptop configs (low priority; consider vaguely later)
The i3/X11 configs and tmux auto-attach come from the early laptop setup. The future laptop is Arch +
Hyprland, which will get fresh configs, so keep these only as reference.
- [ ] 7.1 Decide: keep the i3/X11 configs behind a flag, archive them, or delete them once Hyprland is set up
- [ ] 7.2 tmux auto-attach on shell start (`.tmux_init.sh`, `tmux-wrapper`): keep opt-in or drop
- [ ] 7.3 Hardcoded `/home/mate` in Scripts, polybar, i3, screenlayout, xborder; the i3 session points at `~/.dotfiles`
- [ ] 7.4 Arch + Hyprland laptop: a pacman package list, Hyprland configs (new work)

## Phase 9: nvim (later)
- [ ] 9.1 Bring the local nvim checkout (`91c5970` + 6 uncommitted edits) up to the new `master` (`4c78dee`, glove80 merged; old branches are now tags); `git fetch --prune`; review the config for nvim 0.12
- [ ] 9.2 Nested submodules in the nvim config (`java-debug`, `vscode-java-test`): keep, or let mason install them
