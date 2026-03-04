# ⬡ FICSIT OS

```
 ███████╗██╗ ██████╗███████╗██╗████████╗     ██████╗ ███████╗
 ██╔════╝██║██╔════╝██╔════╝██║╚══██╔══╝    ██╔═══██╗██╔════╝
 █████╗  ██║██║     ███████╗██║   ██║       ██║   ██║███████╗
 ██╔══╝  ██║██║     ╚════██║██║   ██║       ██║   ██║╚════██║
 ██║     ██║╚██████╗███████║██║   ██║       ╚██████╔╝███████║
 ╚═╝     ╚═╝ ╚═════╝╚══════╝╚═╝   ╚═╝        ╚═════╝ ╚══════╝
```

> *"There is no FICSIT without sacrifice. There is no progress without production."*

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Base](https://img.shields.io/badge/base-Arch%20Linux-1793d1)
![Platform](https://img.shields.io/badge/platform-x86__64%20%7C%20ARM64-orange)
![WM](https://img.shields.io/badge/WM-Hyprland-orange)
![Status](https://img.shields.io/badge/status-build--ready-brightgreen)

A custom Arch Linux distribution themed after **Satisfactory** by Coffee Stain Studios.
Industrial orange (`#F5A623`), dark factory aesthetics, Pioneer-grade tools.
Designed for **Chromebooks** and the **ClockworkPi uConsole**.

---

## 📸 Screenshots

| Desktop + SDR++ + kew | Lock Screen |
|---|---|
| ![Desktop](docs/screenshots/01_desktop.png) | ![Lock Screen](docs/screenshots/02_lockscreen.png) |

| Meshtastic TUI | Interactive Installer |
|---|---|
| ![Meshtastic](docs/screenshots/03_meshtastic.png) | ![Installer](docs/screenshots/04_installer.png) |

---

## 🗂️ What Is In This Repository

This repo is the **complete source** of FICSIT OS — every config, script, theme,
and build system needed to produce a bootable ISO.

| Directory | Contents |
|-----------|----------|
| `archiso/` | Full archiso build profile — packages, airootfs, boot config |
| `archiso/airootfs/etc/skel/` | All default user configs pre-populated |
| `archiso/airootfs/usr/local/bin/` | FICSIT system scripts + interactive installer |
| `configs/` | Human-readable source copies of every config file |
| `themes/` | GTK theme, GRUB theme, cursor theme |
| `scripts/build.sh` | Master one-command build script |
| `.github/workflows/` | GitHub Actions CI/CD skeleton |
| `docs/screenshots/` | Live OS screenshots |

---

## ⬇️ Getting a Bootable ISO

> **Why isn't the ISO built automatically?**
> GitHub's free CI runners don't support the privileged loop-device access that
> `mkarchiso` requires to build squashfs/ISO images. The ISO must be built once
> on a real Arch Linux environment. This takes ~20 minutes and produces a file
> you can then upload to GitHub Releases for everyone to download.

### Two Build Options

| | Option A — Arch Linux | Option B — Docker (any OS) |
|---|---|---|
| **Requires** | Arch install / VM / live USB | Docker Desktop |
| **Time** | ~20 min | ~30 min |
| **Works on** | Arch Linux | Windows, macOS, Ubuntu |

---

### Option A — Build on Arch Linux

```bash
# Install the one required package
sudo pacman -S archiso

# Clone this repo
git clone https://github.com/YOUR_USERNAME/ficsit-os.git
cd ficsit-os

# Optional: drop in your own Satisfactory wallpapers
cp ~/my-factory-screenshot.png \
    archiso/airootfs/usr/share/ficsit/wallpapers/ficsit_factory_main.png

# Build (~20 min, needs ~8 GB free space)
sudo ./scripts/build.sh --iso

# Done — your ISO is here:
ls output/ficsit-os-*.iso
```

---

### Option B — Build with Docker (Windows / macOS / Ubuntu)

**Step 1 — Install Docker:**
- Windows/macOS: [docker.com/get-started](https://www.docker.com/get-started)
- Ubuntu: `sudo apt install docker.io && sudo systemctl start docker`

**Step 2 — Build:**

```bash
git clone https://github.com/YOUR_USERNAME/ficsit-os.git
cd ficsit-os

docker run --rm --privileged \
  -v "$(pwd)":/ficsit-os \
  -w /ficsit-os \
  archlinux:latest \
  bash -c "pacman -Sy --noconfirm archiso git && ./scripts/build.sh --iso"

ls output/ficsit-os-*.iso
```

> **Windows (PowerShell):** Replace `$(pwd)` with the full path:
> `-v "C:/Users/YourName/ficsit-os":/ficsit-os`

---

### Flash to USB

```bash
# Linux / macOS
# IMPORTANT: Verify /dev/sdX is your USB with lsblk first!
sudo dd if=output/ficsit-os-*.iso of=/dev/sdX bs=4M status=progress oflag=sync

# Windows
# Use Rufus (rufus.ie) or Balena Etcher (balena.io/etcher)
```

---

### Upload ISO to GitHub Releases

Once built, publish it so anyone can download:

```bash
# With GitHub CLI (sudo pacman -S github-cli  or  brew install gh)
gh auth login
gh release create v2025.03.01 output/ficsit-os-*.iso \
  --title "⬡ FICSIT OS v2025.03.01" \
  --notes "Flash to USB. Boot. Run: sudo ficsit-install"
```

Or via the GitHub web UI:
1. Go to your repo → **Releases** → **Draft a new release**
2. Tag: `v2025.03.01`
3. Drag the `.iso` file into the assets box
4. Click **Publish release**

---

## 🖥️ Installation

### From the Live ISO

1. Flash ISO to USB and boot from it
2. Login: `pioneer` / `pioneer`
3. Connect WiFi if needed: `nmtui`
4. Run the installer:

```bash
sudo ficsit-install
```

The TUI installer handles disk partitioning, formatting, base system install,
GRUB/rEFInd, user creation, services, AUR packages, and deploys all FICSIT
configs automatically. Supports optional LUKS2 encryption and BTRFS subvolumes.

---

## 💻 Hardware Support

### Chromebook

```
Esc + Refresh + Power  →  Ctrl+D   (enable Developer Mode)
mrchromebox.tech/firmware-util.sh   (install UEFI firmware)
Boot USB → sudo ficsit-install → select "Chromebook" profile
```

- rEFInd installed automatically for Chromebook UEFI
- `libinput` touchpad with tap-to-click and natural scroll
- Brightness and media keys mapped

### ClockworkPi uConsole (RK3566 + HackerGadgets CM4/5 + AIO Board)

- 1280×480 compact Hyprland layout applied automatically
- RTL-SDR on AIO USB port auto-detected → desktop notification
- Meshtastic LoRa on AIO UART auto-detected → desktop notification
- Optimised font sizes for the 4" screen

---

## 📦 Software Stack

| Category | Software |
|----------|---------|
| Window Manager | Hyprland |
| Status Bar | Waybar |
| Lock Screen | Hyprlock |
| Wallpaper | Hyprpaper |
| Terminal | Kitty |
| Display Manager | ly |
| App Launcher | Wofi |
| File Manager | Yazi |
| Browser | Firefox |
| Shell | Zsh + Oh My Zsh + Starship |
| SDR | SDR++ |
| Mesh Radio | Meshtastic TUI |
| Music | kew |
| Notifications | Mako |
| Audio | PipeWire + WirePlumber |
| Networking | NetworkManager |
| Bluetooth | Bluez + Blueman |

AUR packages via [Chaotic-AUR](https://aur.chaotic.cx/).

---

## ⌨️ Keybindings

| `Super + Enter` | Terminal | `Super + Shift + S` | SDR++ |
|---|---|---|---|
| `Super + D` | Launcher | `Super + Shift + M` | Meshtastic |
| `Super + Q` | Close | `Super + M` | Music (kew) |
| `Super + F` | Fullscreen | `Super + E` | Files |
| `Super + L` | Lock | `Print` | Screenshot |
| `Super + 1–9` | Workspaces | `Super + Shift + E` | Exit |

---

## 🎨 Color Palette

`#F5A623` FICSIT Orange · `#0F0F0F` Factory Black · `#1A1A1A` Hub Dark
`#D4A853` Pioneer Gold · `#FF4136` Danger Red · `#2ECC40` Conveyor Green

---

## 🤝 Contributing

Fork → branch → change → `sudo ./scripts/build.sh --iso` → PR.
Keep the aesthetic: `#F5A623`, dark backgrounds, JetBrains Mono.

---

## 📋 License

MIT — see [LICENSE](LICENSE)

*Fan project. Not affiliated with Coffee Stain Studios AB.*

---

# 📤 UPLOADING TO GITHUB — FULL GUIDE

## Prerequisites

- A **GitHub account** — [github.com/signup](https://github.com/signup)
- **Git** installed on your machine

```bash
# Install Git
# Arch:   sudo pacman -S git
# Ubuntu: sudo apt install git
# macOS:  brew install git
# Windows: git-scm.com/download/win

# Configure
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
```

---

## Step 1 — Create the GitHub Repository

1. Go to **[github.com/new](https://github.com/new)**
2. **Repository name:** `ficsit-os`
3. **Description:** `⬡ Pioneer-Grade Arch Linux · Satisfactory-themed · Hyprland`
4. **Visibility:** Public
5. ❌ **Do NOT** tick "Initialize repository"
6. Click **Create repository**
7. Copy the URL shown — you'll need it in Step 3

---

## Step 2 — Set Up Authentication

### SSH (recommended — no passwords after setup)

```bash
# Generate a key
ssh-keygen -t ed25519 -C "you@example.com"
# Press Enter through all prompts

# Show the public key
cat ~/.ssh/id_ed25519.pub
```

1. Go to **[github.com/settings/keys](https://github.com/settings/keys)**
2. **New SSH key** → paste the output → **Add SSH key**

```bash
# Verify it works
ssh -T git@github.com
# Expected: Hi USERNAME! You've successfully authenticated.
```

### HTTPS with Personal Access Token

1. Go to **[github.com/settings/tokens](https://github.com/settings/tokens)**
2. **Generate new token (classic)**
3. Name: `ficsit-os` · Scope: ✅ `repo` · Expiry: 90 days
4. **Copy the token** (shown only once — save it!)

When Git asks for a password, paste this token.

---

## Step 3 — Push the Repo

```bash
# Enter the repo folder (extracted from ficsit-os-github-repo.zip)
cd ficsit-os-repo

# Initialize git
git init
git branch -M main

# Add everything
git add .

# Initial commit
git commit -m "feat: initial FICSIT OS release

Complete Arch Linux distribution config:
- archiso build profile with packages + airootfs overlay
- Hyprland + Waybar + Hyprlock + Hyprpaper
- Kitty terminal FICSIT Dark colorscheme
- SDR++ FICSIT theme
- Meshtastic TUI config
- Interactive TUI installer
- Chromebook and uConsole hardware profiles
- GitHub Actions workflow skeleton"

# Add your GitHub repo as remote
# SSH:
git remote add origin git@github.com:YOUR_USERNAME/ficsit-os.git

# HTTPS (alternative):
# git remote add origin https://github.com/YOUR_USERNAME/ficsit-os.git

# Push!
git push -u origin main
```

---

## Step 4 — Add Screenshots

```bash
# Copy the screenshots into the repo
cp /path/to/01_desktop.png    docs/screenshots/
cp /path/to/02_lockscreen.png docs/screenshots/
cp /path/to/03_meshtastic.png docs/screenshots/
cp /path/to/04_installer.png  docs/screenshots/

git add docs/screenshots/
git commit -m "docs: add live OS screenshots"
git push
```

---

## Step 5 — Build and Publish the ISO

```bash
# Build (Arch Linux or Docker — see top of README)
sudo ./scripts/build.sh --iso

# Generate checksum
sha256sum output/ficsit-os-*.iso > output/ficsit-os.sha256

# Publish as a GitHub Release
# Install gh CLI: sudo pacman -S github-cli
gh auth login
gh release create v2025.03.01 \
  output/ficsit-os-*.iso \
  output/ficsit-os.sha256 \
  --title "⬡ FICSIT OS v2025.03.01" \
  --notes "## ⬡ FICSIT OS v2025.03.01

Flash to USB and boot. Run \`sudo ficsit-install\` to install.

### Verify download
\`\`\`
sha256sum -c ficsit-os.sha256
\`\`\`

### Flash to USB
\`\`\`
sudo dd if=ficsit-os-2025.03.01-x86_64.iso of=/dev/sdX bs=4M status=progress oflag=sync
\`\`\`"
```

---

## Step 6 — Future Updates

```bash
# Edit configs, test, commit, push
nano configs/waybar/style.css
git add . && git commit -m "fix: waybar spacing on uConsole"
git push

# Publish a new version
git tag v2025.03.15
git push origin v2025.03.15
sudo ./scripts/build.sh --iso
gh release create v2025.03.15 output/ficsit-os-*.iso \
  --title "⬡ FICSIT OS v2025.03.15"
```

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `Permission denied (publickey)` | `ssh-add ~/.ssh/id_ed25519` |
| `Repository not found` | `git remote set-url origin git@github.com:YOU/ficsit-os.git` |
| `rejected — non-fast-forward` | `git pull --rebase origin main && git push` |
| Accidentally committed ISO | `git rm --cached output/*.iso && echo "output/" >> .gitignore && git commit -m "chore: untrack ISO"` |
| Docker build fails on Windows | Use PowerShell, ensure Docker Desktop is running, use full path |

---

```
⬡ FICSIT OS | Pioneer systems online. Welcome back.
```
