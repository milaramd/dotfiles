#!/usr/bin/env bash
set -euo pipefail

# ── Root check ─────────────────────────────────────────────────────────────────
if [[ $EUID -ne 0 ]]; then
    echo "ERROR: Run this script with sudo." >&2
    exit 1
fi

REAL_USER="${SUDO_USER:-}"
if [[ -z "$REAL_USER" ]]; then
    echo "ERROR: Could not determine invoking user. Use sudo, not a root shell." >&2
    exit 1
fi

REAL_HOME=$(getent passwd "$REAL_USER" | cut -d: -f6)
REAL_UID=$(id -u "$REAL_USER")

run_as_user() {
    sudo -u "$REAL_USER" \
        XDG_RUNTIME_DIR="/run/user/$REAL_UID" \
        DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$REAL_UID/bus" \
        "$@"
}

# ── Package lists ──────────────────────────────────────────────────────────────
PACMAN_PACKAGES=(
    networkmanager
    sddm
    kitty
    hyprland
    git
    base-devel
    waybar
    hyprlock
    nautilus
    firefox
    gnome-text-editor
    wofi
    slurp
    grim
    wl-clipboard   # provides wl-copy and wl-paste
    wtype
    wireplumber
    playerctl
    brightnessctl
    swaync
    hyprpolkitagent
    vim
)

AUR_PACKAGES=(
    swayosd
    swww
    bibata-modern-classic
    claude-code
)

# ── Helpers ────────────────────────────────────────────────────────────────────
is_installed() { pacman -Qi "$1" &>/dev/null; }

section() { echo; echo "══════════════════════════════════════════"; echo "  $*"; echo "══════════════════════════════════════════"; }

# ── System update ──────────────────────────────────────────────────────────────
section "System update"
pacman -Syu --noconfirm

# ── Pacman packages ────────────────────────────────────────────────────────────
section "Pacman packages"
TO_INSTALL=()
for pkg in "${PACMAN_PACKAGES[@]}"; do
    if is_installed "$pkg"; then
        echo "  [skip]    $pkg"
    else
        echo "  [queue]   $pkg"
        TO_INSTALL+=("$pkg")
    fi
done

if [[ ${#TO_INSTALL[@]} -gt 0 ]]; then
    echo
    echo "Installing: ${TO_INSTALL[*]}"
    pacman -S --noconfirm --needed "${TO_INSTALL[@]}"
else
    echo "All pacman packages already installed."
fi

# ── yay ───────────────────────────────────────────────────────────────────────
section "yay (AUR helper)"
if command -v yay &>/dev/null; then
    echo "yay already installed — skipping."
else
    echo "Building yay from AUR..."
    BUILD_DIR=$(mktemp -d)
    chown "$REAL_USER:$REAL_USER" "$BUILD_DIR"
    run_as_user git clone https://aur.archlinux.org/yay.git "$BUILD_DIR/yay"
    run_as_user bash -c "cd '$BUILD_DIR/yay' && makepkg -si --noconfirm"
    rm -rf "$BUILD_DIR"
    echo "yay installed."
fi

# ── AUR packages ──────────────────────────────────────────────────────────────
section "AUR packages"
AUR_TO_INSTALL=()
for pkg in "${AUR_PACKAGES[@]}"; do
    if is_installed "$pkg"; then
        echo "  [skip]    $pkg"
    else
        echo "  [queue]   $pkg"
        AUR_TO_INSTALL+=("$pkg")
    fi
done

if [[ ${#AUR_TO_INSTALL[@]} -gt 0 ]]; then
    echo
    echo "Installing: ${AUR_TO_INSTALL[*]}"
    run_as_user yay -S --noconfirm --needed "${AUR_TO_INSTALL[@]}"
else
    echo "All AUR packages already installed."
fi

# ── Cursor theme ──────────────────────────────────────────────────────────────
section "Cursor theme (bibata-modern-classic, size 20)"

# System-wide X11 default
mkdir -p /usr/share/icons/default
cat > /usr/share/icons/default/index.theme <<'EOF'
[Icon Theme]
Name=Default
Comment=Default cursor theme
Inherits=bibata-modern-classic
EOF

# GTK 3 / 4
for gtk_dir in "$REAL_HOME/.config/gtk-3.0" "$REAL_HOME/.config/gtk-4.0"; do
    mkdir -p "$gtk_dir"
    settings="$gtk_dir/settings.ini"
    if [[ -f "$settings" ]]; then
        sed -i '/gtk-cursor-theme-name/d; /gtk-cursor-theme-size/d' "$settings"
        # Add after [Settings] header
        sed -i '/\[Settings\]/a gtk-cursor-theme-name=bibata-modern-classic\ngtk-cursor-theme-size=20' "$settings"
    else
        cat > "$settings" <<'EOF'
[Settings]
gtk-cursor-theme-name=bibata-modern-classic
gtk-cursor-theme-size=20
EOF
    fi
done
chown -R "$REAL_USER:$REAL_USER" "$REAL_HOME/.config/gtk-3.0" "$REAL_HOME/.config/gtk-4.0"

# Hyprland env conf
HYPR_ENV="$REAL_HOME/.config/hypr/env/env.conf"
if [[ -f "$HYPR_ENV" ]]; then
    grep -qxF 'env = XCURSOR_THEME,bibata-modern-classic' "$HYPR_ENV" || \
        echo 'env = XCURSOR_THEME,bibata-modern-classic' >> "$HYPR_ENV"
    grep -qxF 'env = XCURSOR_SIZE,20' "$HYPR_ENV" || \
        echo 'env = XCURSOR_SIZE,20' >> "$HYPR_ENV"
    chown "$REAL_USER:$REAL_USER" "$HYPR_ENV"
fi

echo "Cursor theme configured."

# ── systemd user services ──────────────────────────────────────────────────────
section "systemd user services"

SYSTEMD_USER="$REAL_HOME/.config/systemd/user"
mkdir -p "$SYSTEMD_USER"

# swayosd ── OSD server for volume/brightness feedback
cat > "$SYSTEMD_USER/swayosd.service" <<'EOF'
[Unit]
Description=SwayOSD server
PartOf=graphical-session.target
After=graphical-session.target
ConditionEnvironment=WAYLAND_DISPLAY

[Service]
Type=simple
ExecStart=/usr/bin/swayosd-server
Restart=on-failure

[Install]
WantedBy=graphical-session.target
EOF

# swww ── animated wallpaper daemon
cat > "$SYSTEMD_USER/swww.service" <<'EOF'
[Unit]
Description=swww wallpaper daemon
PartOf=graphical-session.target
After=graphical-session.target
ConditionEnvironment=WAYLAND_DISPLAY

[Service]
Type=simple
ExecStart=/usr/bin/swww-daemon
ExecStop=/usr/bin/swww kill
Restart=on-failure

[Install]
WantedBy=graphical-session.target
EOF

# waybar
cat > "$SYSTEMD_USER/waybar.service" <<'EOF'
[Unit]
Description=Waybar status bar
PartOf=graphical-session.target
After=graphical-session.target
ConditionEnvironment=WAYLAND_DISPLAY

[Service]
Type=simple
ExecStart=/usr/bin/waybar
ExecReload=/bin/kill -SIGUSR2 $MAINPID
Restart=on-failure
RestartSec=3

[Install]
WantedBy=graphical-session.target
EOF

# swaync ── already ships a service, but we write a user override to ensure it's present
# Use the upstream service via `systemctl --user enable swaync` (provided by the package).
# We write a drop-in only if the system-provided one is absent.
if [[ ! -f /usr/lib/systemd/user/swaync.service ]]; then
    cat > "$SYSTEMD_USER/swaync.service" <<'EOF'
[Unit]
Description=Swaync notification daemon
PartOf=graphical-session.target
After=graphical-session.target
ConditionEnvironment=WAYLAND_DISPLAY

[Service]
Type=dbus
BusName=org.freedesktop.Notifications
ExecStart=/usr/bin/swaync
ExecReload=/usr/bin/swaync-client --reload-config ; /usr/bin/swaync-client --reload-css
Restart=on-failure

[Install]
WantedBy=graphical-session.target
EOF
fi

# hyprpolkitagent ── upstream service present; write user copy if absent
if [[ ! -f /usr/lib/systemd/user/hyprpolkitagent.service ]]; then
    cat > "$SYSTEMD_USER/hyprpolkitagent.service" <<'EOF'
[Unit]
Description=Hyprland Polkit Authentication Agent
PartOf=graphical-session.target
After=graphical-session.target
ConditionEnvironment=WAYLAND_DISPLAY

[Service]
ExecStart=/usr/lib/hyprpolkitagent/hyprpolkitagent
Slice=session.slice
TimeoutStopSec=5sec
Restart=on-failure

[Install]
WantedBy=graphical-session.target
EOF
fi

# hyprlock — screen locker; not a persistent daemon, triggered by keybind or
# hypridle. No service unit needed.

chown -R "$REAL_USER:$REAL_USER" "$SYSTEMD_USER"

# Reload and enable
echo "Reloading systemd user daemon..."
run_as_user systemctl --user daemon-reload

for svc in swayosd swww waybar swaync hyprpolkitagent; do
    if run_as_user systemctl --user enable "$svc.service" 2>/dev/null; then
        echo "  [enabled] $svc"
    else
        echo "  [warn]    could not enable $svc — check manually after login"
    fi
done

# ── Dotfiles ──────────────────────────────────────────────────────────────────
section "Dotfiles"

DOTFILES_REPO="https://github.com/milaramd/dotfiles.git"
DOTFILES_TMP=$(mktemp -d)

echo "Cloning dotfiles..."
run_as_user git clone --depth=1 "$DOTFILES_REPO" "$DOTFILES_TMP"

echo "Copying files into $REAL_HOME..."
# rsync everything except the repo metadata and the install script itself
rsync -av --exclude='.git' --exclude='install.sh' "$DOTFILES_TMP/" "$REAL_HOME/"
chown -R "$REAL_USER:$REAL_USER" "$REAL_HOME"

rm -rf "$DOTFILES_TMP"
echo "Dotfiles deployed."

# ── System services ────────────────────────────────────────────────────────────
section "System services"
systemctl enable --now NetworkManager
systemctl enable sddm
echo "NetworkManager and SDDM enabled."

# ── Done ───────────────────────────────────────────────────────────────────────
section "Done"
echo "All packages installed and services configured."
echo
echo "Next steps:"
echo "  • Reboot to start SDDM and a fresh Hyprland session"
echo "  • User services start automatically with the graphical session"
echo "  • hyprlock is triggered by keybind (Super+L) or hypridle — no service needed"
