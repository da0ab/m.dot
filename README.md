# m.dot

быстрая установка привычного окружения

```
wget -q https://raw.githubusercontent.com/da0ab/m.dot/main/start.sh -O /tmp/start.sh && chmod +x /tmp/start.sh && bash /tmp/start.sh
```



### Xorg + NetworkManager (вы уже упомянули, для полноты)
``
sudo apt install xorg xinit x11-xserver-utils network-manager  i3-wm i3status i3lock xss-lock
``

### Графический интерфейс NetworkManager (для системного трея)
``
sudo apt install network-manager-gnome
``

После установки включите NetworkManager 
``
sudo systemctl enable --now NetworkManager
``



### Агент авторизации PolicyKit (в i3 необходимы всплывающие окна авторизации)
``
sudo apt install policykit-1-gnome
``

### Звук (Debian 13 по умолчанию использует PipeWire)
``
sudo apt install pipewire pipewire-pulse pipewire-alsa
``


После установки policykit-1-gnome необходимо добавить в 
``
~/.config/i3/config:
``

``
exec --no-startup-id /usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1
``

### Утилиты для работы с графикой/мультимедиа
``
sudo apt install feh maim slop xclip alsa-utils brightnessctl
``



# Rust
```
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source ~/.cargo/env

cargo install lsd          # из git: cargo install --git https://github.com/lsd-rs/lsd.git [citation:17]
cargo install zoxide       # аналогично
cargo install jaiba        # официальный способ установки — cargo [citation:22]
```
