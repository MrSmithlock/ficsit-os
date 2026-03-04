#!/usr/bin/env bash
# ============================================================
# FICSIT OS - customize_airootfs.sh
# Runs inside the chroot during ISO build.
# Sets up users, services, themes, AUR packages.
# ============================================================

set -euo pipefail

ORANGE='\033[0;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
RESET='\033[0m'

log()  { echo -e "${ORANGE}[FICSIT BUILD]${RESET} $*"; }
ok()   { echo -e "${GREEN}[    OK     ]${RESET} $*"; }
err()  { echo -e "${RED}[   ERR    ]${RESET} $*"; }

# ── LOCALE & TIMEZONE ────────────────────────────────────────
log "Configuring locale..."
sed -i 's/#en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf
echo "KEYMAP=us" > /etc/vconsole.conf
ln -sf /usr/share/zoneinfo/UTC /etc/localtime
ok "Locale configured."

# ── CHAOTIC-AUR KEYRING ───────────────────────────────────────
log "Adding Chaotic-AUR keyring..."
pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com 2>/dev/null || true
pacman-key --lsign-key 3056513887B78AEB 2>/dev/null || true
pacman -U --noconfirm \
    'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst' \
    'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst' 2>/dev/null || true
ok "Chaotic-AUR keyring done."

# ── AUR PACKAGES VIA CHAOTIC-AUR ─────────────────────────────
log "Installing AUR packages from Chaotic-AUR..."
AUR_PKGS=(
    "sdrpp"
    "kew"
    "python-meshtastic"
    "wlogout"
    "hyprshot"
    "nwg-displays"
    "zsh-autosuggestions"
    "zsh-syntax-highlighting"
    "oh-my-zsh-git"
    "paru-bin"
)

for pkg in "${AUR_PKGS[@]}"; do
    pacman -S --noconfirm --needed "$pkg" 2>/dev/null && ok "Installed: $pkg" \
        || err "Could not install $pkg from Chaotic-AUR (will try AUR build at runtime)"
done

# meshtastic-tui — build from AUR if not in Chaotic
if ! pacman -Q meshtastic-tui &>/dev/null; then
    log "Building meshtastic-tui from AUR..."
    useradd -m -G wheel _aurbuild 2>/dev/null || true
    echo "_aurbuild ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers.d/_aurbuild
    sudo -u _aurbuild bash -c "
        cd /tmp
        git clone https://aur.archlinux.org/meshtastic-tui.git
        cd meshtastic-tui
        makepkg -si --noconfirm
    " 2>/dev/null && ok "meshtastic-tui built" || err "meshtastic-tui build failed, skipping"
    userdel -r _aurbuild 2>/dev/null || true
    rm -f /etc/sudoers.d/_aurbuild
fi

# ── USERS ─────────────────────────────────────────────────────
log "Setting up users..."
# Live user
useradd -m -G wheel,audio,video,optical,storage,input,network,uucp,dialout \
    -s /bin/zsh -c "FICSIT Pioneer" pioneer 2>/dev/null || true
echo "pioneer:pioneer" | chpasswd
# Root
echo "root:root" | chpasswd
# sudoers
echo "%wheel ALL=(ALL) ALL" >> /etc/sudoers.d/wheel
echo "pioneer ALL=(ALL) NOPASSWD: /usr/bin/shutdown,/usr/bin/reboot,/usr/bin/systemctl suspend" \
    >> /etc/sudoers.d/pioneer
ok "Users configured."

# ── ZSH SETUP ─────────────────────────────────────────────────
log "Configuring Zsh..."
chsh -s /bin/zsh pioneer 2>/dev/null || true
chsh -s /bin/zsh root 2>/dev/null || true

# Install oh-my-zsh for pioneer
if [ ! -d /home/pioneer/.oh-my-zsh ]; then
    sudo -u pioneer sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
        "" --unattended 2>/dev/null || true
fi

# zsh plugins
ZSH_CUSTOM="/home/pioneer/.oh-my-zsh/custom/plugins"
mkdir -p "$ZSH_CUSTOM"
if [ ! -d "$ZSH_CUSTOM/zsh-autosuggestions" ]; then
    git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions \
        "$ZSH_CUSTOM/zsh-autosuggestions" 2>/dev/null || true
fi
if [ ! -d "$ZSH_CUSTOM/zsh-syntax-highlighting" ]; then
    git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting \
        "$ZSH_CUSTOM/zsh-syntax-highlighting" 2>/dev/null || true
fi
chown -R pioneer:pioneer /home/pioneer/.oh-my-zsh 2>/dev/null || true
ok "Zsh configured."

# ── COPY FICSIT CONFIGS TO SKEL ──────────────────────────────
log "Applying FICSIT configs to /etc/skel..."
# These are pre-populated by the build from archiso/airootfs/etc/skel
# But we also apply them to the pioneer home dir for the live session
cp -r /etc/skel/. /home/pioneer/ 2>/dev/null || true
cp -r /etc/skel/. /root/ 2>/dev/null || true
chown -R pioneer:pioneer /home/pioneer/
ok "Configs applied."

# ── GRUB THEME ────────────────────────────────────────────────
log "Installing FICSIT GRUB theme..."
mkdir -p /boot/grub/themes/ficsit
cp -r /usr/share/ficsit/grub-theme/* /boot/grub/themes/ficsit/ 2>/dev/null || true
ok "GRUB theme installed."

# ── SERVICES ──────────────────────────────────────────────────
log "Enabling systemd services..."
systemctl enable NetworkManager.service
systemctl enable bluetooth.service
systemctl enable ly.service
systemctl enable acpid.service
systemctl enable tlp.service
systemctl enable upower.service
systemctl enable fstrim.timer
systemctl enable reflector.timer 2>/dev/null || true

# pipewire as user service
sudo -u pioneer systemctl --user enable pipewire.service 2>/dev/null || true
sudo -u pioneer systemctl --user enable pipewire-pulse.service 2>/dev/null || true
sudo -u pioneer systemctl --user enable wireplumber.service 2>/dev/null || true
ok "Services enabled."

# ── UDEV RULES (SDR, uConsole) ───────────────────────────────
log "Installing udev rules..."
cat > /etc/udev/rules.d/99-ficsit-sdr.rules << 'UDEV'
# RTL-SDR
SUBSYSTEM=="usb", ATTRS{idVendor}=="0bda", ATTRS{idProduct}=="2838", GROUP="plugdev", MODE="0664", SYMLINK+="rtlsdr"
SUBSYSTEM=="usb", ATTRS{idVendor}=="0bda", ATTRS{idProduct}=="2832", GROUP="plugdev", MODE="0664"
# HackRF
SUBSYSTEM=="usb", ATTRS{idVendor}=="1d50", ATTRS{idProduct}=="604b", GROUP="plugdev", MODE="0664", SYMLINK+="hackrf"
# AirSpy
SUBSYSTEM=="usb", ATTRS{idVendor}=="1d50", ATTRS{idProduct}=="60a1", GROUP="plugdev", MODE="0664"
# Meshtastic / Serial
SUBSYSTEM=="tty", ATTRS{idVendor}=="10c4", ATTRS{idProduct}=="ea60", GROUP="uucp", MODE="0664", SYMLINK+="meshtastic"
SUBSYSTEM=="tty", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", GROUP="uucp", MODE="0664", SYMLINK+="meshtastic"
# ClockworkPi uConsole
SUBSYSTEM=="tty", ATTRS{idVendor}=="0403", ATTRS{idProduct}=="6001", GROUP="uucp", MODE="0664"
UDEV
ok "udev rules installed."

# ── MODPROBE (disable DVB for RTL-SDR) ───────────────────────
cat > /etc/modprobe.d/ficsit-sdr.conf << 'MOD'
# FICSIT OS: Prevent kernel DVB driver from grabbing RTL-SDR
blacklist dvb_usb_rtl28xxu
blacklist rtl2832
blacklist rtl2830
MOD
ok "modprobe rules set."

# ── NETWORKMANAGER ────────────────────────────────────────────
cat > /etc/NetworkManager/conf.d/ficsit.conf << 'NM'
[main]
dhcp=internal
plugins=keyfile

[connectivity]
uri=http://www.archlinux.org/check_network_status.txt

[device]
wifi.backend=iwd
NM

# ── XDG USER DIRS ─────────────────────────────────────────────
sudo -u pioneer xdg-user-dirs-update 2>/dev/null || true
mkdir -p /home/pioneer/{Pictures/screenshots,Music,Documents,ficsit-recordings,Downloads}
chown -R pioneer:pioneer /home/pioneer/

# ── WAYLAND SESSION FILE ──────────────────────────────────────
cat > /usr/share/wayland-sessions/hyprland.desktop << 'SESSION'
[Desktop Entry]
Name=Hyprland
Comment=FICSIT OS — Hyprland Wayland Compositor
Exec=Hyprland
Type=Application
SESSION

# ── FICSIT ASCII LOGO ─────────────────────────────────────────
cat > /usr/share/ficsit/ascii/ficsit-logo.txt << 'ASCII'

  ██████╗ ██╗ ██████╗███████╗██╗████████╗
  ██╔════╝██║██╔════╝██╔════╝██║╚══██╔══╝
  █████╗  ██║██║     ███████╗██║   ██║
  ██╔══╝  ██║██║     ╚════██║██║   ██║
  ██║     ██║╚██████╗███████║██║   ██║
  ╚═╝     ╚═╝ ╚═════╝╚══════╝╚═╝   ╚═╝
   ██████╗ ███████╗
  ██╔═══██╗██╔════╝
  ██║   ██║███████╗
  ██║   ██║╚════██║
  ╚██████╔╝███████║
   ╚═════╝ ╚══════╝
ASCII

# ── MOTD ──────────────────────────────────────────────────────
cat > /etc/motd << 'MOTD'

  ⬡  FICSIT OS — Pioneer-Grade Arch Linux
  ─────────────────────────────────────────
  Run 'pioneer' for system info
  Run 'ficsit-install' to install to disk
  Default credentials: pioneer / pioneer

MOTD

log "customize_airootfs.sh complete. FICSIT OS is ready for ISO packaging."
