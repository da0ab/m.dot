#!/bin/bash
set -e

# --- Neovim ---
curl -LO https://github.com/neovim/neovim/releases/download/v0.12.0/nvim-linux-x86_64.tar.gz
tar xzvf nvim-linux-x86_64.tar.gz -C "$HOME"
# Теперь бинарник: $HOME/nvim-linux-x86_64/bin/nvim

# --- nnn ---
wget https://github.com/jarun/nnn/releases/download/v5.3/nnn-musl-static-5.3.x86_64.tar.gz
tar xzf nnn-musl-static-5.3.x86_64.tar.gz
mkdir -p "$HOME/.local/bin"
mv nnn-musl-static "$HOME/.local/bin/nnn"
chmod +x "$HOME/.local/bin/nnn"

# --- PATH в .bashrc (идемпотентно) ---
grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' ~/.bashrc || \
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
grep -qxF 'export PATH="$HOME/nvim-linux-x86_64/bin:$PATH"' ~/.bashrc || \
  echo 'export PATH="$HOME/nvim-linux-x86_64/bin:$PATH"' >> ~/.bashrc

# --- Применить ---
source ~/.bashrc

echo "Готово. Проверьте: nvim --version && nnn --version"
