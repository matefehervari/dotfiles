# dotfiles

Managed with [chezmoi](https://chezmoi.io). Everything that lands in `$HOME` lives in
`home/` (see `.chezmoiroot`); the rest of the repo (this README, `MODERNIZE.md`,
`jetbrains/`) is never applied.

## New machine

1. System packages (everything else comes from mise, see `home/dot_config/mise/config.toml`):
   - **Ubuntu/Debian**
     ```sh
     sudo add-apt-repository ppa:neovim-ppa/unstable   # Ubuntu only; Debian's neovim is old
     sudo apt install git curl tmux bash-completion build-essential unzip neovim
     ```
   - **macOS**: `brew install bash bash-completion@2 tmux neovim`
2. Install chezmoi and apply in one go:
   ```sh
   sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply matefehervari
   ```
   It asks once per machine: legacy i3/X11 configs? git name? git email?
   (Stored in `~/.config/chezmoi/chezmoi.toml`, not in this repo.)
3. Open a new shell.

## Daily use

| Task | Command |
|---|---|
| Edit a dotfile | `chezmoi edit ~/.bashrc` (then `chezmoi apply`) |
| See drift between repo and home | `chezmoi diff` |
| Apply the repo to home | `chezmoi apply` |
| Pull a file edited in place back into the repo | `chezmoi re-add ~/.bashrc` |
| Pull upstream changes and apply | `chezmoi update` |
| Work on the repo (git) | `chezmoi cd` |

## Machine-local overrides

`~/.bashrc.local` and `~/.gitconfig.local` are created once from templates and then
belong to the machine: never overwritten, never tracked. Use them for one-off PATH
entries, credential helpers, work-only settings.

## Externals

- `~/.config/nvim`: a git clone of [myNvim](https://github.com/matefehervari/myNvim),
  made once by `run_once_after_clone-nvim.sh` if missing. chezmoi never pulls it:
  edit, commit, pull and push from there yourself.
- `~/.local/share/fzf-git/fzf-git.sh`: downloaded, refreshed weekly.
