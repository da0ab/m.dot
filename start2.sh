#!/usr/bin/env bash
set -uo pipefail

# ============================================================
# Debian: установка i3wm + набор инструментов одним скриптом
# Запуск: bash install.sh
# ============================================================

GIT_DIR="$HOME/GIT"
DOTFILE_DIR="$GIT_DIR/my-git"
DOTFILE_REPO="https://github.com/da0ab/i3w.dotfile"

# ---------- Обёртки: ошибка не валит скрипт ----------
run() {
    echo ">>> $*"
    if ! "$@"; then
        echo "!!! ОШИБКА (продолжаю): $*" >&2
    fi
}

run_sudo() {
    echo ">>> sudo $*"
    if ! sudo "$@"; then
        echo "!!! ОШИБКА (продолжаю): sudo $*" >&2
    fi
}

# ---------- 0. Подготовка ----------
echo ">>> [0/6] Подготовка: tmp-каталог и screen..."

mkdir -p "$HOME/tmp"
mkdir -p "$HOME/screen"

# ---------- 1. Базовые зависимости + пакеты из apt ----------
echo ">>> [1/6] Установка базовых зависимостей и пакетов apt..."

run_sudo apt update

run_sudo apt install -y xorg xinit x11-xserver-utils firmware-iwlwifi \
    network-manager network-manager-gnome lxpolkit vim coreutils curl git \
    build-essential cmake meson ninja-build pkg-config python3 python3-pip \
    python3-venv i3-wm i3status i3lock xss-lock polybar picom rofi alacritty \
    pipewire pipewire-pulse pipewire-alsa cargo unzip zip p7zip-full tar gzip \
    bzip2 xz-utils feh maim slop alsa-utils brightnessctl libncursesw5-dev \
    libreadline-dev gettext ripgrep fd-find xclip libtool-bin

# sudo apt remove rustc cargo
# curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
# source ~/.cargo/env

# Примечание:
# - lsd / alacritty / stylua ставятся через cargo (шаг 2)
# - nvim / nnn / zoxide / fzf ставятся из git (шаг 3)

# ---------- 2. Установка через cargo ----------
echo ">>> [2/6] Установка lsd / alacritty / stylua через cargo..."

export PATH="$HOME/.cargo/bin:$PATH"

run cargo install lsd
# run cargo install alacritty
run cargo install stylua

# ---------- 3. Установка из git (всё в ~/GIT) ----------
echo ">>> [3/6] Создание $GIT_DIR и установка git-инструментов..."

mkdir -p "$GIT_DIR"
cd "$GIT_DIR"

# wget https://ziglang.org/download/0.17.0/zig-linux-x86_64-0.17.0.tar.xz
# tar -xf zig-linux-x86_64-0.17.0.tar.xz
# sudo mv zig-linux-x86_64-0.17.0 /opt/zig


# ---- neovim ----
if [ ! -d "$GIT_DIR/neovim" ]; then
    run git clone https://github.com/neovim/neovim.git
fi
cd "$GIT_DIR/neovim"
run make CMAKE_BUILD_TYPE=Release
run_sudo make install
cd "$GIT_DIR"

# ---- nnn ----
if [ ! -d "$GIT_DIR/nnn" ]; then
    run git clone https://github.com/jarun/nnn.git
fi
cd "$GIT_DIR/nnn"
run make O_NERD=1
run_sudo make install
run mkdir -p "$HOME/.config/nnn/plugins"
run sh -c "$(curl -Ls https://raw.githubusercontent.com/jarun/nnn/master/plugins/getplugs)"
cd "$GIT_DIR"

# ---- zoxide ----
# Официальный скрипт установки, репозиторий не клонируется в GIT_DIR
run sh -c "$(curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh)"

# ---- fzf ----
# Официально рекомендуется клонировать в ~/.fzf
if [ ! -d "$HOME/.fzf" ]; then
    run git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
fi
run "$HOME/.fzf/install" --all

# ---------- 4. Загрузка dotfiles ----------
echo ">>> [4/6] Загрузка dotfiles в $DOTFILE_DIR..."

mkdir -p "$GIT_DIR"
if [ ! -d "$DOTFILE_DIR" ]; then
    run git clone "$DOTFILE_REPO" "$DOTFILE_DIR"
else
    cd "$DOTFILE_DIR" && run git pull
fi

# ---------- 5. Развёртывание dotfiles ----------
echo ">>> [5/6] Развёртывание dotfiles..."

cd "$DOTFILE_DIR"

# создать /etc/screen, если нет
if [ ! -d "/etc/screen" ]; then
    run_sudo mkdir -p /etc/screen
fi

# .config -> ~/.config
if [ -d ".config" ]; then
    run cp -r .config/* "$HOME/.config/"
fi

# .fonts -> ~/.fonts
if [ -d ".fonts" ]; then
    run mkdir -p "$HOME/.fonts"
    run cp -r .fonts/* "$HOME/.fonts/"
    run fc-cache -f -v
fi

# .bashrc.d -> ~/.bashrc.d
if [ -d ".bashrc.d" ]; then
    run mkdir -p "$HOME/.bashrc.d"
    run cp -r .bashrc.d/* "$HOME/.bashrc.d/"
fi

# .bashrc -> ~/.bashrc
if [ -f ".bashrc" ]; then
    run cp .bashrc "$HOME/.bashrc"
fi

# .xinitrc -> ~/.xinitrc
if [ -f ".xinitrc" ]; then
    run cp .xinitrc "$HOME/.xinitrc"
fi

# keyboard -> /etc/default/keyboard
if [ -f "keyboard" ]; then
    run_sudo cp keyboard /etc/default/keyboard
elif [ -f ".keyboard" ]; then
    run_sudo cp .keyboard /etc/default/keyboard
fi

# console-setup -> /etc/default/console-setup
if [ -f "console-setup" ]; then
    run_sudo cp console-setup /etc/default/console-setup
elif [ -f ".console-setup" ]; then
    run_sudo cp .console-setup /etc/default/console-setup
fi

# issue -> /etc/issue
if [ -f "issue" ]; then
    run_sudo cp issue /etc/issue
elif [ -f ".issue" ]; then
    run_sudo cp .issue /etc/issue
fi

# ---------- 6. Завершение ----------
echo ">>> [6/6] Установка завершена."
echo ""
echo "Выполните для применения окружения:"
echo "  source ~/.bashrc"
echo "  exec i3   # или выберите i3 на экране входа"
echo ""
echo "Важно:"
echo "  - zoxide требует ручного добавления в ~/.bashrc: eval \"\$(zoxide init bash)\""
echo "  - Интеграция fzf с shell уже прописана в ~/.bashrc скриптом install --all"
