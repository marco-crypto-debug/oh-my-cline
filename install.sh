#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"

install_link() {
  local target_dir="$1"
  local link_path="$target_dir/oh-my-cline"
  mkdir -p "$target_dir"
  if [[ -L "$link_path" ]]; then
    rm -f "$link_path"
  elif [[ -d "$link_path" ]]; then
    rm -rf "$link_path"
  fi
  ln -s "$REPO_DIR" "$link_path"
  echo "Linked $link_path -> $REPO_DIR"
}

if [[ -d "$HOME/AgentHub/skills" ]]; then
  install_link "$HOME/AgentHub/skills"
fi

if [[ -L "$HOME/.agents/skills" ]] && [[ "$(readlink "$HOME/.agents/skills")" == "$HOME/AgentHub/skills" ]]; then
  echo "~/.agents/skills already points to ~/AgentHub/skills (oh-my-cline active)"
else
  install_link "$HOME/.agents/skills"
fi

echo "Done! Invoke /oh-my-cline in Cline."
