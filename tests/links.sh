#!/usr/bin/env bash
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home"
repo="$tmp/repo"
git init -q "$repo"
cp "$(dirname "$0")/../links.sh" "$repo/"
mkdir -p "$repo/.config/"{nvim,containers,local}
touch "$repo/.config/nvim/init.lua" "$repo/.config/containers/registries.conf"
git -C "$repo" add .config

mkdir -p "$tmp/legacy"
ln -s "$repo/.config" "$tmp/legacy/.config"
touch "$repo/.bashrc"
if HOME="$tmp/legacy" "$repo/links.sh" >/dev/null 2>"$tmp/warnings"; then
	exit 1
fi
[[ -L $tmp/legacy/.config && $tmp/legacy/.config -ef $repo/.config ]]
[[ ! -e $tmp/legacy/.bashrc ]]
grep -Fq '.config' "$tmp/warnings"

"$repo/links.sh" >/dev/null
[[ -d $HOME/.config && ! -L $HOME/.config ]]
[[ -L $HOME/.config/nvim && $HOME/.config/nvim -ef $repo/.config/nvim ]]
[[ ! -L $HOME/.config/containers && -L $HOME/.config/containers/registries.conf ]]
[[ ! -e $HOME/.config/local ]]

mkdir "$repo/.config/new app"
touch "$repo/.config/new app/"{one,two} "$repo/.config/local/state"
git -C "$repo" add '.config/new app'
"$repo/links.sh" >/dev/null 2>"$tmp/warnings"
[[ $(wc -l <"$tmp/warnings") -eq 1 ]]
grep -Fq '.config/new app' "$tmp/warnings"
[[ ! -e "$HOME/.config/new app" ]]

sed -i '/^LINKS=(/a ".config/new app|.config/new app"' "$repo/links.sh"
"$repo/links.sh" >/dev/null 2>"$tmp/warnings"
[[ -L "$HOME/.config/new app" && "$HOME/.config/new app" -ef "$repo/.config/new app" ]]
[[ ! -s $tmp/warnings ]]
