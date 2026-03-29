#!/usr/bin/env bash
# ============================================================
# FICSIT OS — Master Build Script
# scripts/build.sh
# ============================================================
# Usage:
#   sudo ./scripts/build.sh --iso        # Build ISO
#   sudo ./scripts/build.sh --clean      # Clean build artifacts
#   sudo ./scripts/build.sh --check      # Check dependencies only
#   sudo ./scripts/build.sh              # Interactive menu
# ============================================================

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE_DIR="$REPO_ROOT/archiso"
BUILD_WORK="/home/mrsmithlock/Flash/ficsit-work"
BUILD_OUT="$REPO_ROOT/output"

# Create output dir early so LOG_FILE path is valid
mkdir -p "$BUILD_OUT"
LOG_FILE="$BUILD_OUT/build-$(date +%Y%m%d-%H%M%S).log"

# ── COLORS ───────────────────────────────────────────────────
O='\033[0;33m'; B='\033[1;33m'; G='\033[0;32m'
R='\033[0;31m'; C='\033[0;36m'; N='\033[0m'

# ── LOGGING ──────────────────────────────────────────────────
# IMPORTANT: Every log/warn/ok/info/err call uses >&2
# This keeps stdout clean so prepare_profile() can safely
# return the profile path via echo without contamination.
log()  { echo -e "${O}[FICSIT]${N} $*" | tee -a "$LOG_FILE" >&2; }
ok()   { echo -e "${G}[  OK  ]${N} $*" | tee -a "$LOG_FILE" >&2; }
err()  { echo -e "${R}[ ERR  ]${N} $*" | tee -a "$LOG_FILE" >&2; exit 1; }
info() { echo -e "${C}[ INFO ]${N} $*" >&2; }
warn() { echo -e "${B}[ WARN ]${N} $*" >&2; }

banner() {
cat << 'EOF'

  ███████╗██╗ ██████╗███████╗██╗████████╗     ██████╗ ███████╗
  ██╔════╝██║██╔════╝██╔════╝██║╚══██╔══╝    ██╔═══██╗██╔════╝
  █████╗  ██║██║     ███████╗██║   ██║       ██║   ██║███████╗
  ██╔══╝  ██║██║     ╚════██║██║   ██║       ██║   ██║╚════██║
  ██║     ██║╚██████╗███████║██║   ██║       ╚██████╔╝███████║
  ╚═╝     ╚═╝ ╚═════╝╚══════╝╚═╝   ╚═╝        ╚═════╝ ╚══════╝
  ─────────────────────────────────────────────────────────────
         ISO BUILD SYSTEM  ·  github.com/ficsit-os/ficsit-os
  ─────────────────────────────────────────────────────────────

EOF
}

# ── CHECK DEPENDENCIES ───────────────────────────────────────
check_deps() {
    info "Checking build dependencies..."

    if [[ $EUID -ne 0 ]]; then
        err "Must run as root. Use: sudo ./scripts/build.sh --iso"
    fi

    local missing=()
    local deps=("mkarchiso" "git" "mformat" "xorriso" "mksquashfs")
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &>/dev/null; then
            missing+=("$dep")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        err "Missing tools: ${missing[*]}
  Install with: sudo pacman -S archiso dosfstools mtools libisoburn squashfs-tools"
    fi

    ok "All dependencies present"
}

# ── PREPARE PROFILE ──────────────────────────────────────────
# All output in this function goes to stderr via log/warn/ok.
# The ONLY thing written to stdout is the final profile path.
# This makes it safe to capture: PROFILE="$(prepare_profile)"
prepare_profile() {
    local WORK_PROFILE="$BUILD_WORK/profile"

    log "Cleaning previous build work..."
    rm -rf "$BUILD_WORK"
    mkdir -p "$BUILD_WORK" "$BUILD_OUT"

    log "Copying archiso releng base..."
    cp -r /usr/share/archiso/configs/releng "$WORK_PROFILE"

    log "Overlaying FICSIT customizations..."
    cp "$PROFILE_DIR/profiledef.sh"    "$WORK_PROFILE/"
    cp "$PROFILE_DIR/packages.x86_64" "$WORK_PROFILE/"
    cp "$PROFILE_DIR/pacman.conf"      "$WORK_PROFILE/"

    # Overlay our airootfs on top of releng's
    cp -r "$PROFILE_DIR/airootfs/." "$WORK_PROFILE/airootfs/"

    # Fix permissions on executable scripts
    chmod +x "$WORK_PROFILE/profiledef.sh"
    chmod +x "$WORK_PROFILE/airootfs/etc/customize_airootfs.sh"
    find "$WORK_PROFILE/airootfs/usr/local/bin/" -name "ficsit-*" \
        -exec chmod +x {} \; 2>/dev/null || true

    # Wallpaper check — warn only, build continues fine without them
    local wallpaper_dir="$WORK_PROFILE/airootfs/usr/share/ficsit/wallpapers"
    mkdir -p "$wallpaper_dir"
    if [[ ! -f "$wallpaper_dir/ficsit_factory_main.png" ]]; then
        warn "No wallpapers found — desktop will have no background image."
        warn "To add them later, copy Satisfactory screenshots into:"
        warn "  archiso/airootfs/usr/share/ficsit/wallpapers/"
        warn "  ficsit_factory_main.png  ficsit_hub_interior.png"
        warn "  ficsit_pipeline_sunset.png  ficsit_uconsole.png (1280x480)"
    fi

    # Copy GRUB theme
    mkdir -p "$WORK_PROFILE/airootfs/usr/share/ficsit/grub-theme"
    cp -r "$REPO_ROOT/themes/grub/." \
        "$WORK_PROFILE/airootfs/usr/share/ficsit/grub-theme/" 2>/dev/null || true

    # Chaotic-AUR keyring (pre-built AUR packages: sdr++, kew, etc.)
    log "Adding Chaotic-AUR keyring..."
    pacman-key --recv-key 3056513887B78AEB \
        --keyserver keyserver.ubuntu.com >> "$LOG_FILE" 2>&1 || true
    pacman-key --lsign-key 3056513887B78AEB >> "$LOG_FILE" 2>&1 || true
    pacman -U --noconfirm \
        'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst' \
        'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst' \
        >> "$LOG_FILE" 2>&1 || \
        warn "Chaotic-AUR keyring failed — AUR packages will build from source instead"

    ok "Profile prepared at $WORK_PROFILE"

    # ── stdout ONLY — captured by PROFILE="$(prepare_profile)" ──
    echo "$WORK_PROFILE"
}

# ── BUILD ISO ────────────────────────────────────────────────
build_iso() {
    log "Starting FICSIT OS ISO build..."
    log "This will take 15-40 minutes. Grab a coffee, Pioneer. ☕"
    log "Full log: $LOG_FILE"
    echo >&2

    # prepare_profile sends all human output to stderr,
    # and prints only the path on stdout — safe to capture.
    local PROFILE
    PROFILE="$(prepare_profile)"

    # Sanity check the path before passing it to mkarchiso
    if [[ ! -d "$PROFILE" ]]; then
        err "Profile directory not found: '$PROFILE'
  prepare_profile() failed. Check the log: $LOG_FILE"
    fi

    log "Running mkarchiso on profile: $PROFILE"
    mkarchiso -v \
        -w "$BUILD_WORK/work" \
        -o "$BUILD_OUT" \
        "$PROFILE" 2>&1 | tee -a "$LOG_FILE"

    # Find the output ISO
    local ISO
    ISO="$(ls "$BUILD_OUT"/ficsit-os-*.iso 2>/dev/null | head -1 || true)"

    if [[ -z "$ISO" ]]; then
        err "Build finished but no ISO found in $BUILD_OUT
  Check the log for errors: $LOG_FILE"
    fi

    # Generate checksums
    md5sum    "$ISO" > "${ISO%.iso}.md5"
    sha256sum "$ISO" > "${ISO%.iso}.sha256"

    echo >&2
    ok "═══════════════════════════════════════════════"
    ok " ISO BUILT SUCCESSFULLY  ⬡"
    ok " File:   $ISO"
    ok " Size:   $(du -h "$ISO" | cut -f1)"
    ok " SHA256: $(cut -d' ' -f1 "${ISO%.iso}.sha256")"
    ok "═══════════════════════════════════════════════"
    echo >&2
    info "Flash to USB (replace /dev/sdX with your drive — check with lsblk first!):"
    info "  sudo dd if=$(basename "$ISO") of=/dev/sdX bs=4M status=progress oflag=sync"
    echo >&2
    info "Upload to GitHub Releases:"
    info "  gh release create v\$(date +%Y.%m.%d) $ISO --title '⬡ FICSIT OS'"
    echo >&2
}

# ── CLEAN ────────────────────────────────────────────────────
clean() {
    log "Cleaning build work directory ($BUILD_WORK)..."
    rm -rf "$BUILD_WORK"
    ok "Cleaned. Output ISOs in $BUILD_OUT are preserved."
}

# ── INTERACTIVE MENU ─────────────────────────────────────────
interactive_menu() {
    check_deps
    echo >&2
    echo -e "${O}  What would you like to do?${N}" >&2
    echo -e "  ${B}1)${N} Build ISO" >&2
    echo -e "  ${B}2)${N} Check dependencies only" >&2
    echo -e "  ${B}3)${N} Clean build work directory" >&2
    echo -e "  ${B}4)${N} Exit" >&2
    echo >&2
    read -rp "  Choice [1-4]: " choice
    case "$choice" in
        1) build_iso ;;
        2) ok "All dependencies present and ready to build." ;;
        3) clean ;;
        4) exit 0 ;;
        *) build_iso ;;
    esac
}

# ── MAIN ─────────────────────────────────────────────────────
: > "$LOG_FILE"
banner

case "${1:-interactive}" in
    --iso)         check_deps; build_iso ;;
    --clean)       clean ;;
    --check)       check_deps; ok "Ready to build!" ;;
    interactive|*) interactive_menu ;;
esac
