#!/usr/bin/env bash
set -u
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Cloning repositories from repos.txt and repos.private.txt..."
REPOS_DIR="$HOME/projects"
mkdir -p "$REPOS_DIR"

clone_repos() {
  local repos_file="$1"
  while IFS='|' read -r name url || [ -n "$name" ]; do
    name="$(echo "$name" | xargs)"
    url="$(echo "$url" | xargs)"
    [[ -z "$name" || "$name" == \#* ]] && continue

    dest="$REPOS_DIR/$name"
    if [ -d "$dest/.git" ]; then
      echo "    [skip] $name"
    else
      git clone "$url" "$dest" < /dev/null || echo "    [warn] Failed to clone $name"
    fi
  done < "$repos_file"
}

if [ -f "$DOTFILES_DIR/repos.txt" ]; then
  clone_repos "$DOTFILES_DIR/repos.txt"
else
  echo "    [error] $DOTFILES_DIR/repos.txt not found" >&2
  exit 1
fi

if [ -f "$DOTFILES_DIR/repos.private.txt" ]; then
  clone_repos "$DOTFILES_DIR/repos.private.txt"
else
  echo "    [info] no repos.private.txt, skipping private repos"
fi
