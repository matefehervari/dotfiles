# Dotfiles modernization checklist

Goal: one repo, reproducible on any machine (X11 laptop, WSL, servers), no dead paths.
Each step is shown as a diff and confirmed before it's applied.

## Phase 0: Baseline
- [x] 0.1 Commit or stash the current uncommitted changes (bashrc, .gcloudrc deletion, tmux, nvim pointer)

## Phase 1: Repo hygiene
- [x] 1.1 Fix `.gitmodules`: drop the bogus `nvim/.config/nvim/` entry, set the real branch, strip the trailing space on the fzf URL
- [x] 1.2 Drop the fzf submodule (install fzf ≥0.48 as a binary instead); delete `fzf/.fzf.bash`
- [x] 1.3 Delete clutter: `rofi/config.rasi.bk`, `Scripts/testscript.sh`
- [x] 1.4 Track the global git ignore (`git/.config/git/ignore`)

## Phase 2: Restructure for multiple machines
- [x] 2.1 Hook for local overrides: shared `.bashrc` sources `~/.bashrc.local`, and `.gitconfig` uses `[include] ~/.gitconfig.local`
- [x] 2.2 Profiles: common = bash git inputrc nvim tmux gitui util bin; x11 = alacritty dunst fusuma i3 picom polybar rofi screenlayout ideavimrc Scripts xborder; never stowed = jetbrains, .claude. WSL is detected at runtime, so there is no wsl package
- [x] 2.3 `bootstrap.sh`: install packages, init submodules, stow the right profile, back up any clashing files
- [ ] 2.4 Package manifest (apt list + binaries for eza, fd, bat, delta, fzf, nvim, trash-cli, gh, uv)
- [ ] 2.5 `mac` profile: which packages to stow on the work Mac, Mac-only configs, a Brewfile in 2.4; the bashrc must cope with BSD tools (no `ls --color`/`dircolors`)

## Phase 3: bashrc rewrite
- [ ] 3.1 `path_add` helper (dedupes, skips missing dirs); replace the PATHS array; `$HOME` instead of `/home/mate`
- [ ] 3.2 Remove dead exports/PATH entries (uni, Atom, Bluespec, RISC-V, jdk-17, maven, weylus, go, nodejs, polybar…)
- [ ] 3.3 Rename `NVIM` → `NVIM_CFG`; fix the `TEXINPUT` typo (or drop it)
- [ ] 3.4 Guard optional tools (eza, bat/batcat, fd/fdfind, delta, trash); stop aliasing `rm`
- [ ] 3.5 Fix aliases: `pls` → function, drop `pythonenv`/`py`/`todo`/`fgrep`/`egrep`/`g++`/`mvnc`/old `cd` aliases
- [ ] 3.6 Move `bind` lines into `.inputrc`
- [ ] 3.7 History: bigger size, lighter sync
- [ ] 3.8 tmux auto-attach: make it opt-in (no ssh/editor terminals), put it at the very end, drop the `/tmp` counter race
- [ ] 3.9 fzf setup: guarded `eval "$(fzf --bash)"`, guarded fzf-git
- [ ] 3.10 venv auto-activation (uv-only setup): keep a lighter hook that searches parent dirs for `.venv`, or remove it and rely on `uv run`
- [ ] 3.11 Merge in what only exists on this machine: WSL PATH filter (in the wsl profile), `~/.local/bin`
- [ ] 3.12 Remove nvm/ghcup/cargo duplication (each sourced once, guarded)

## Phase 4: ps1 + completions
- [ ] 4.1 Strip dead code from `ps1.bash`; wrap colour codes in `\[ \]`; use `git branch --show-current`; add to `PROMPT_COMMAND` instead of overwriting it
- [ ] 4.2 Delete `.tmux_completion.sh` (bash-completion ships tmux completion); clean up `.custom_completions`

## Phase 5: .profile
- [ ] 5.1 Set PATH/XDG before sourcing `.bashrc`; export `XDG_CONFIG_HOME`; guard cargo/opam/ghcup/Toolbox

## Phase 6: gitconfig
- [x] 6.1 Fix `excludesFile` (remove it → the XDG default applies)
- [ ] 6.2 Move the credential helper and name to `.gitconfig.local`; add a sample that uses the gh helper
- [ ] 6.3 Set pager to delta (guarded), `zdiff3`, `Gvdiffsplit`, and modern defaults (`push.autoSetupRemote`, `rerere`, etc.)

## Phase 7: Scripts / X11 configs
- [ ] 7.1 Replace hardcoded `/home/mate` in Scripts, polybar, i3, screenlayout, xborder
- [ ] 7.2 rofi: `config.rasi` imports `launchers/type-4/style-5.rasi` (adi1090x themes, not in the repo). Decide: vendor it, install it via bootstrap (x11 profile), or keep it machine-local

## Phase 8: Deploy on this machine
- [ ] 8.1 Back up the stock `~/.bashrc`, `~/.profile`, `~/.gitconfig`; run bootstrap (common + wsl)
- [ ] 8.2 Open a new shell and check: no errors, PATH has no duplicates, prompt works

## Phase 9: nvim (later)
- [ ] 9.1 Reconcile the nvim submodule: local checkout `91c5970` + dirty edits vs the recorded `4c87a1e` (`nvim-0.11-glove80`); review the config for nvim 0.12
- [ ] 9.2 The nvim config has its own nested submodules (`java-debug`, `vscode-java-test` from Microsoft); decide whether to keep them or let a plugin manager / mason install them
