#!/usr/bin/env bash
# Bootstrap these dotfiles: init submodules, create local override files, stow packages.
# Usage: ./bootstrap.sh [-p PROFILE]... [-n] [-h]
#   -p PROFILE  extra profile to stow on top of "common" (always included): x11
#   -n          dry run: print what would happen, change nothing
#   -h          show this help
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# Packages per profile. Plain case (not an associative array) so this runs on
# macOS's stock bash 3.2 before Homebrew is installed.
profile_pkgs() {
    case $1 in
        common) echo "bash git inputrc nvim tmux gitui util bin" ;;
        x11)    echo "alacritty dunst fusuma i3 picom polybar rofi screenlayout ideavimrc Scripts xborder" ;;
        *)      return 1 ;;
    esac
}

profiles=(common)
dry_run=0

usage() { sed -n '2,6s/^# \{0,1\}//p' "$0"; exit "${1:-0}"; }
log()   { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
run()   { if (( dry_run )); then printf '    [dry-run] %s\n' "$*"; else "$@"; fi; }

while getopts ":p:nh" opt; do
    case $opt in
        p) profile_pkgs "$OPTARG" >/dev/null || { echo "unknown profile: $OPTARG" >&2; usage 1; }
           [[ $OPTARG == common ]] || profiles+=("$OPTARG") ;;
        n) dry_run=1 ;;
        h) usage ;;
        *) usage 1 ;;
    esac
done

command -v stow >/dev/null || { echo "stow is not installed" >&2; exit 1; }

# 1. Submodules: only init ones that aren't checked out yet, so work in
#    progress inside an existing submodule is never touched.
log "Submodules"
while read -r line; do
    [[ $line == -* ]] || continue
    path=$(awk '{print $2}' <<<"$line")
    run git -C "$DOTFILES" submodule update --init --recursive -- "$path" \
        || echo "    warning: could not init $path (network?); re-run bootstrap later" >&2
done < <(git -C "$DOTFILES" submodule status)

# 2. Machine-local override files, copied from templates/ only if missing.
log "Local override files"
for tmpl in "$DOTFILES"/templates/*; do
    target="$HOME/.$(basename "$tmpl")"
    if [[ -e $target ]]; then echo "    keep ~/${target#"$HOME/"}"; else run cp "$tmpl" "$target"; fi
done

# 3. Pre-create shared dirs so stow links files *inside* them rather than
#    symlinking the whole dir into the repo (apps would then write into the repo).
run mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share" "$HOME/.local/state"

# 4. Move real files that would block stow into a timestamped backup dir.
backup_conflicts() {
    local pkg=$1 src rel target
    while IFS= read -r -d '' src; do
        rel=${src#"$DOTFILES/$pkg/"}
        target="$HOME/$rel"
        [[ -e $target || -L $target ]] || continue
        # Already ours: a direct link, or a file inside a folded dir link.
        [[ $target -ef $src ]] && continue
        run mkdir -p "$(dirname "$BACKUP_DIR/$rel")"
        run mv "$target" "$BACKUP_DIR/$rel"
        echo "    backed up ~/$rel"
    done < <(find "$DOTFILES/$pkg" -name .git -prune -o \( -type f -o -type l \) -print0)
}

# 5. Stow each package of each selected profile.
for profile in "${profiles[@]}"; do
    log "Profile: $profile"
    for pkg in $(profile_pkgs "$profile"); do
        [[ -d $DOTFILES/$pkg ]] || { echo "    skip $pkg (not in repo)"; continue; }
        backup_conflicts "$pkg"
        run stow --dir="$DOTFILES" --target="$HOME" --restow "$pkg"
        echo "    stowed $pkg"
    done
done

if [[ -d $BACKUP_DIR ]]; then log "Backups saved in $BACKUP_DIR"; fi
log "Done. Open a new shell to pick up changes."
