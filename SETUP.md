# ⬡ FICSIT OS — GitHub Setup Guide

Complete instructions for extracting the tar file and publishing
FICSIT OS as a public GitHub repository on every major platform.

---

## Contents of `ficsit-os.tar.gz`

```
ficsit-os-repo/
├── .github/
│   ├── workflows/build-iso.yml      ← CI/CD pipeline skeleton
│   └── ISSUE_TEMPLATE/              ← Bug report & feature request forms
├── .gitignore
├── LICENSE
├── README.md                        ← Full docs + build instructions
│
├── archiso/                         ← Complete ISO build profile
│   ├── profiledef.sh                ← ISO metadata & settings
│   ├── packages.x86_64              ← All 100+ packages to install
│   ├── pacman.conf                  ← Pacman + Chaotic-AUR
│   └── airootfs/                    ← Files overlaid onto the live ISO
│       ├── etc/
│       │   ├── customize_airootfs.sh  ← Runs inside chroot at build time
│       │   ├── skel/.config/          ← Default configs for every new user
│       │   │   ├── hypr/              ← Hyprland, Hyprlock, Hyprpaper
│       │   │   ├── waybar/            ← Status bar config + CSS
│       │   │   ├── kitty/             ← Terminal
│       │   │   ├── wofi/              ← App launcher
│       │   │   ├── sdr++/             ← SDR++ FICSIT theme
│       │   │   ├── meshtastic/        ← Meshtastic TUI
│       │   │   ├── kew/               ← Music player
│       │   │   ├── fastfetch/         ← System info
│       │   │   └── starship.toml      ← Shell prompt
│       │   └── skel/.zshrc            ← Shell config + aliases
│       └── usr/local/bin/
│           ├── ficsit-install         ← Interactive TUI installer
│           ├── ficsit-startup         ← Session init script
│           ├── ficsit-notify          ← Desktop notification helper
│           ├── ficsit-powermenu       ← Power menu (wofi)
│           ├── ficsit-wallpaper       ← Wallpaper switcher
│           └── ficsit-update          ← System updater
│
├── configs/                         ← Readable source copies of all configs
├── themes/                          ← GTK, GRUB, cursor themes
├── scripts/build.sh                 ← One-command ISO build script
└── docs/screenshots/                ← Live OS screenshots (4 × 1920×1080)
```

---

## PART 1 — EXTRACT THE TAR FILE

### Linux / macOS

```bash
tar -xzf ficsit-os.tar.gz
cd ficsit-os-repo
ls
```

You should see: `archiso/  configs/  docs/  scripts/  themes/  README.md  LICENSE  .gitignore`

### Windows

**Option A — WSL (Windows Subsystem for Linux):**
```bash
# Open WSL terminal, navigate to the folder containing the tar
tar -xzf ficsit-os.tar.gz
cd ficsit-os-repo
```

**Option B — Git Bash:**
```bash
tar -xzf ficsit-os.tar.gz
cd ficsit-os-repo
```

**Option C — GUI tools:**
- [7-Zip](https://www.7-zip.org/) → right-click the `.tar.gz` → 7-Zip → Extract Here
- [WinRAR](https://www.rarlab.com/) → right-click → Extract Here

> Note: Extract twice — first `.gz` → `.tar`, then `.tar` → folder.

---

## PART 2 — INSTALL GIT

Skip this section if you already have Git (`git --version` to check).

### Linux (Arch / FICSIT OS)
```bash
sudo pacman -S git
```

### Linux (Ubuntu / Debian)
```bash
sudo apt update && sudo apt install git
```

### macOS
```bash
# Option A — Homebrew
brew install git

# Option B — Xcode Command Line Tools (no Homebrew needed)
xcode-select --install
# Click Install in the popup
```

### Windows
1. Download the installer from **[git-scm.com/download/win](https://git-scm.com/download/win)**
2. Run it — accept all defaults
3. Open **Git Bash** (installed alongside Git) for all commands below

---

## PART 3 — CONFIGURE GIT

Run these once. They set your name and email on all commits.

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
```

Verify:
```bash
git config --list | grep user
# user.name=Your Name
# user.email=you@example.com
```

---

## PART 4 — CREATE A GITHUB ACCOUNT & REPOSITORY

1. **Create an account** (if you don't have one): [github.com/signup](https://github.com/signup)

2. **Create a new empty repository:**
   - Go to [github.com/new](https://github.com/new)
   - **Repository name:** `ficsit-os`
   - **Description:** `⬡ Pioneer-Grade Arch Linux · Satisfactory-themed · Hyprland · SDR++ · Meshtastic`
   - **Visibility:** ✅ Public (required for free GitHub Actions minutes and free Releases downloads)
   - ❌ **Do NOT tick** "Add a README file"
   - ❌ **Do NOT tick** "Add .gitignore"
   - ❌ **Do NOT tick** "Choose a license"
   - Click **Create repository**

3. **Copy your repository URL** from the next page — it looks like:
   - SSH:   `git@github.com:YOUR_USERNAME/ficsit-os.git`
   - HTTPS: `https://github.com/YOUR_USERNAME/ficsit-os.git`

---

## PART 5 — SET UP AUTHENTICATION

You need to prove to GitHub you own the account before you can push.
Pick one method:

---

### Method A — SSH Key (Recommended)

SSH keys authenticate automatically — no password prompts after setup.

**Step 1 — Generate a key:**
```bash
ssh-keygen -t ed25519 -C "you@example.com"
# Press Enter to accept default file location (~/.ssh/id_ed25519)
# Optionally set a passphrase, or press Enter for none
```

**Step 2 — Copy the public key:**
```bash
# Linux / macOS
cat ~/.ssh/id_ed25519.pub

# Windows Git Bash
cat ~/.ssh/id_ed25519.pub

# Windows — copy directly to clipboard
clip < ~/.ssh/id_ed25519.pub
```

**Step 3 — Add to GitHub:**
1. Go to **[github.com/settings/keys](https://github.com/settings/keys)**
2. Click **New SSH key**
3. Title: `my-laptop` (or any name)
4. Key type: Authentication Key
5. Paste the public key
6. Click **Add SSH key**

**Step 4 — Test it:**
```bash
ssh -T git@github.com
# Expected output: Hi YOUR_USERNAME! You've successfully authenticated...
# (You may see a prompt about host authenticity — type "yes" and press Enter)
```

✅ **Use this remote URL:** `git@github.com:YOUR_USERNAME/ficsit-os.git`

---

### Method B — Personal Access Token (HTTPS)

Simpler to set up, but you'll paste the token as a password each time
(or let your OS credential manager save it).

**Step 1 — Generate a token:**
1. Go to **[github.com/settings/tokens](https://github.com/settings/tokens)**
2. Click **Generate new token (classic)**
3. Note: `ficsit-os push`
4. Expiration: 90 days (or "No expiration" if you prefer)
5. Scopes: ✅ tick **repo** (full control of private repos)
6. Click **Generate token**
7. **Copy the token immediately** — GitHub will never show it again

**Step 2 — Save the token:**

- **Linux:** `git config --global credential.helper store`
  (saves in plaintext to `~/.git-credentials` — fine for personal machines)
- **macOS:** `git config --global credential.helper osxkeychain`
  (saves securely in Keychain)
- **Windows:** credential manager is enabled by default in Git for Windows

When Git asks for a password on first push, paste the token.

✅ **Use this remote URL:** `https://github.com/YOUR_USERNAME/ficsit-os.git`

---

## PART 6 — INITIALISE AND PUSH THE REPOSITORY

Make sure you're inside the extracted folder:

```bash
cd ficsit-os-repo
```

Run these commands **in order:**

```bash
# 1. Initialise a git repository
git init

# 2. Set the branch name to main
git branch -M main

# 3. Stage every file (including hidden .github/ and .gitignore)
git add .

# 4. Verify what's staged — you should see ~90 files
git status

# 5. Create the first commit
git commit -m "feat: initial FICSIT OS release 🏭

- Full archiso build profile (packages, airootfs, profiledef)
- Hyprland + Waybar + Hyprlock + Hyprpaper configurations
- Kitty terminal with FICSIT Dark colorscheme
- SDR++ FICSIT theme + RTL-SDR/HackRF udev rules
- Meshtastic TUI configuration
- Interactive TUI installer with Chromebook/uConsole profiles
- GRUB and GTK FICSIT themes
- GitHub Actions CI/CD skeleton
- OS screenshots"

# 6. Connect to your GitHub repository
# Replace YOUR_USERNAME with your actual GitHub username

# If using SSH (Method A):
git remote add origin git@github.com:YOUR_USERNAME/ficsit-os.git

# If using HTTPS (Method B):
# git remote add origin https://github.com/YOUR_USERNAME/ficsit-os.git

# 7. Push!
git push -u origin main
```

**Expected output:**
```
Enumerating objects: 95, done.
Counting objects: 100% (95/95), done.
Delta compression using up to N threads
Compressing objects: 100% (78/78), done.
Writing objects: 100% (95/95), 380.00 KiB | 1.20 MiB/s, done.
Total 95 (delta 4), reused 0 (delta 0), pack-reused 0
remote: Resolving deltas: 100% (4/4), done.
To github.com:YOUR_USERNAME/ficsit-os.git
 * [new branch]      main -> main
Branch 'main' set up to track remote branch 'main' from 'origin'.
```

🎉 **Your repo is now live at `https://github.com/YOUR_USERNAME/ficsit-os`**

---

## PART 7 — FINISH THE GITHUB REPO PAGE

These optional steps make the repo look professional:

### Add Topics / Tags
1. Go to your repo page on GitHub
2. Click the **⚙ gear icon** next to "About" (top right of the description)
3. Add topics: `arch-linux` `linux` `wayland` `hyprland` `satisfactory` `sdr` `meshtastic` `chromebook` `clockworkpi` `uconsole`
4. Click **Save changes**

### Enable Issues & Discussions
Go to **Settings → General → Features** and ensure Issues is ticked.
The bug report and feature request templates in `.github/ISSUE_TEMPLATE/` will
appear automatically.

### Check the Actions Tab
Go to the **Actions** tab. You'll see the build workflow listed.
Click **"I understand my workflows, go ahead and enable them"** if prompted.

> The workflow will run on every push to `main` but will fail at the
> ISO build step on GitHub's free runners (loop device restriction).
> This is expected — see Part 9 for publishing an actual ISO.

---

## PART 8 — BUILD THE ISO

The ISO must be built on an Arch Linux environment. Two options:

### Option A — Arch Linux Machine / VM

```bash
# Inside the extracted ficsit-os-repo folder:

# Install the one required tool
sudo pacman -S archiso

# Optional: add your own Satisfactory wallpapers
cp ~/my-screenshot.png \
    archiso/airootfs/usr/share/ficsit/wallpapers/ficsit_factory_main.png
cp ~/my-hub.png \
    archiso/airootfs/usr/share/ficsit/wallpapers/ficsit_hub_interior.png

# Build (~20 min, needs ~8 GB free disk space, internet connection)
sudo ./scripts/build.sh --iso

# The ISO appears here:
ls output/ficsit-os-*.iso
```

### Option B — Docker (any OS: Windows, macOS, Ubuntu)

Install Docker:
- Windows / macOS: [docker.com/get-started](https://www.docker.com/get-started)
- Ubuntu: `sudo apt install docker.io && sudo systemctl start docker`

Then:

```bash
# From inside ficsit-os-repo/

# Linux / macOS
docker run --rm --privileged \
  -v "$(pwd)":/ficsit-os \
  -w /ficsit-os \
  archlinux:latest \
  bash -c "pacman -Sy --noconfirm archiso git && ./scripts/build.sh --iso"

# Windows PowerShell (use full path)
docker run --rm --privileged `
  -v "C:\Users\YourName\ficsit-os-repo":/ficsit-os `
  -w /ficsit-os `
  archlinux:latest `
  bash -c "pacman -Sy --noconfirm archiso git && ./scripts/build.sh --iso"
```

The ISO appears in `output/` when complete.

---

## PART 9 — PUBLISH THE ISO AS A GITHUB RELEASE

Once you have the `.iso` file, publish it so anyone can download it:

### Option A — GitHub CLI (fastest)

```bash
# Install gh CLI
# Arch:   sudo pacman -S github-cli
# Ubuntu: sudo apt install gh
# macOS:  brew install gh
# Windows: winget install GitHub.cli

# Authenticate
gh auth login
# Follow the prompts — select GitHub.com, HTTPS or SSH, browser auth

# Generate checksum
sha256sum output/ficsit-os-*.iso > output/ficsit-os.sha256

# Create the release and upload the ISO in one command
gh release create v2025.03.01 \
  output/ficsit-os-*.iso \
  output/ficsit-os.sha256 \
  --title "⬡ FICSIT OS v2025.03.01" \
  --notes "## ⬡ FICSIT OS v2025.03.01

Pioneer-Grade Arch Linux Distribution.

### Installation
1. Flash to USB:
   \`\`\`
   sudo dd if=ficsit-os-2025.03.01-x86_64.iso of=/dev/sdX bs=4M status=progress oflag=sync
   \`\`\`
2. Boot from USB
3. Login: \`pioneer\` / \`pioneer\`
4. Run: \`sudo ficsit-install\`

### Verify download
\`\`\`
sha256sum -c ficsit-os.sha256
\`\`\`

### Hardware
- Generic x86_64 PC / Laptop
- Chromebook (requires MrChromebox UEFI firmware)
- ClockworkPi uConsole (RK3566 + HackerGadgets upgrade)"
```

### Option B — GitHub Web UI

1. Go to `https://github.com/YOUR_USERNAME/ficsit-os`
2. Click **Releases** (right sidebar) → **Draft a new release**
3. **Choose a tag:** type `v2025.03.01` → click **Create new tag**
4. **Release title:** `⬡ FICSIT OS v2025.03.01`
5. **Description:** paste your release notes
6. **Attach binaries:** drag your `.iso` and `.sha256` files into the box
7. Click **Publish release**

✅ Anyone can now download the ISO from:
`https://github.com/YOUR_USERNAME/ficsit-os/releases`

---

## PART 10 — ONGOING WORKFLOW

```bash
# Make a change (e.g. tweak waybar)
nano configs/waybar/style.css

# Sync it into the archiso skel too
cp configs/waybar/style.css archiso/airootfs/etc/skel/.config/waybar/style.css

# Commit and push
git add .
git commit -m "fix: reduce waybar padding on uConsole"
git push

# When ready for a new release: tag it
git tag v2025.04.01
git push origin v2025.04.01

# Rebuild ISO and publish
sudo ./scripts/build.sh --iso
gh release create v2025.04.01 output/ficsit-os-*.iso --title "⬡ FICSIT OS v2025.04.01"
```

---

## TROUBLESHOOTING

| Problem | Cause | Fix |
|---------|-------|-----|
| `Permission denied (publickey)` | SSH key not loaded | `ssh-add ~/.ssh/id_ed25519` |
| `Repository not found` | Wrong remote URL | `git remote set-url origin git@github.com:YOU/ficsit-os.git` |
| `rejected — non-fast-forward` | Remote has commits you don't | `git pull --rebase origin main && git push` |
| `git add .` misses `.github/` | Shouldn't happen, but verify | `git add -A && git status` |
| Accidentally committed ISO | File too large for GitHub | See below |
| Docker build: `permission denied` | Docker not running as root | `sudo docker run ...` or add user to `docker` group |
| Windows path error in Docker | Path format wrong | Use full Windows path with forward slashes: `C:/Users/Name/ficsit-os-repo` |

**Accidentally committed a large ISO:**
```bash
git rm --cached output/*.iso
echo "output/" >> .gitignore
git add .gitignore
git commit -m "chore: remove ISO from git tracking"
git push
# If already pushed:
git push --force-with-lease
```

**Check what remote you're connected to:**
```bash
git remote -v
# origin  git@github.com:YOUR_USERNAME/ficsit-os.git (fetch)
# origin  git@github.com:YOUR_USERNAME/ficsit-os.git (push)
```

**Switch from HTTPS to SSH (or vice versa):**
```bash
# Switch to SSH
git remote set-url origin git@github.com:YOUR_USERNAME/ficsit-os.git

# Switch to HTTPS
git remote set-url origin https://github.com/YOUR_USERNAME/ficsit-os.git
```

---

## QUICK REFERENCE CARD

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ⬡ FICSIT OS — GitHub Quick Reference
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  EXTRACT
  tar -xzf ficsit-os.tar.gz && cd ficsit-os-repo

  INIT + PUSH
  git init
  git branch -M main
  git add .
  git commit -m "feat: initial FICSIT OS release"
  git remote add origin git@github.com:YOU/ficsit-os.git
  git push -u origin main

  BUILD ISO (Arch Linux)
  sudo pacman -S archiso
  sudo ./scripts/build.sh --iso

  BUILD ISO (Docker, any OS)
  docker run --rm --privileged \
    -v "$(pwd)":/ficsit-os -w /ficsit-os \
    archlinux:latest \
    bash -c "pacman -Sy --noconfirm archiso && ./scripts/build.sh --iso"

  PUBLISH RELEASE
  gh release create v2025.03.01 output/ficsit-os-*.iso \
    --title "⬡ FICSIT OS v2025.03.01"

  MAKE A CHANGE
  nano configs/waybar/style.css
  git add . && git commit -m "fix: description"
  git push

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ⬡ Pioneer systems online. Welcome back.
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```
