#!/usr/bin/env bash
# Create absolute symlinks from $HOME into this repo.
# Safe to re-run: existing symlinks are replaced, real files/dirs are never touched.
set -euo pipefail

for dir in .config .config/sway; do
	if [[ -L "$HOME/$dir" ]]; then
		echo "Cannot install: ~/$dir is a symlink. Replace it manually with a real directory, preserve local app data, then rerun links.sh." >&2
		exit 1
	fi
done

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# repo path (relative to $DOTFILES) -> link path (relative to $HOME)
LINKS=(
	".bashrc|.bashrc"
	".config/containers/registries.conf|.config/containers/registries.conf"
	".config/dunst|.config/dunst"
	".config/electron25-flags.conf|.config/electron25-flags.conf"
	".config/ghostty|.config/ghostty"
	".config/i3status-rust|.config/i3status-rust"
	".config/kitty|.config/kitty"
	".config/lazygit|.config/lazygit"
	".config/mimeapps.list|.config/mimeapps.list"
	".config/nvim|.config/nvim"
	".config/sway/config|.config/sway/config"
	".config/sway/bg_download.sh|.config/sway/bg_download.sh"
	".config/tmux|.config/tmux"
	".config/waybar|.config/waybar"
	".config/wofi|.config/wofi"
	".agents|.agents"
	".agents/AGENTS.md|.pi/agent/AGENTS.md"
	".pi/agent/settings.json|.pi/agent/settings.json"
	".pi/agent/extensions|.pi/agent/extensions"
	".pi/agent/prompts|.pi/agent/prompts"
)

for entry in "${LINKS[@]}"; do
	IFS='|' read -r src dest <<<"$entry"
	src="$DOTFILES/$src"
	dest="$HOME/$dest"

	if [[ ! -e "$src" ]]; then
		echo "skip  $dest (missing in repo: $src)"
	elif [[ -e "$dest" && ! -L "$dest" ]]; then
		echo "skip  $dest (real file/dir exists, move it into the repo first)"
	else
		mkdir -p "$(dirname "$dest")"
		ln -sfn "$src" "$dest"
		echo "link  $dest -> $src"
	fi
done

# Sway redirects output here before the wallpaper script starts.
mkdir -p "$HOME/.config/sway/log"

# A single linked file (e.g. containers/registries.conf) covers its app.
while IFS= read -r -d '' path; do
	for entry in "${LINKS[@]}"; do
		IFS='|' read -r src _ <<<"$entry"
		[[ $src == "$path" || $src == "$path/"* ]] && continue 2
	done
	echo "drift $path (tracked in repo but not in LINKS)" >&2
done < <(git -C "$DOTFILES" ls-files -z -- .config/ | cut -zd/ -f1,2 | sort -zu)
