#!/bin/bash
# Uses installed plugins read-only; never installs or updates plugins/tools.
set -euo pipefail
config=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
plugins=${NVIM_TEST_PLUGINS:-${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy}
which_key=${NVIM_TEST_WHICH_KEY:-$plugins/which-key.nvim}
if [[ ! -d "$plugins/lazy.nvim" || ! -d "$which_key" ]]; then
    echo 'Install configured plugins first, or set NVIM_TEST_PLUGINS / NVIM_TEST_WHICH_KEY.' >&2
    exit 1
fi
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
mkdir -p "$scratch/data/nvim/lazy" "$scratch/config"
cp -R "$config" "$scratch/config/nvim"
for plugin in "$plugins"/*; do
    [[ $(basename "$plugin") == which-key.nvim ]] && continue
    ln -s "$plugin" "$scratch/data/nvim/lazy/$(basename "$plugin")"
done
ln -s "$which_key" "$scratch/data/nvim/lazy/which-key.nvim"
export XDG_CONFIG_HOME="$scratch/config" XDG_DATA_HOME="$scratch/data"
export XDG_STATE_HOME="$scratch/state" XDG_CACHE_HOME="$scratch/cache"
export NVIM_TEST_CONFIG="$scratch/config/nvim"
cd -- "$scratch"
nvim --headless -u NONE -i NONE -l "$config/tests/check.lua"
