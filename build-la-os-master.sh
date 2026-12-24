#!/usr/bin/env bash
set -euo pipefail

OS_NAME="LA-OS-Office-Edition-v1.0"
DISTRO="bookworm"
ARCH="amd64"
BUILD_DIR="$(pwd)/la-os-build"
ASSETS_DIR="$(pwd)/assets"

echo ">>> [1/7] Cleaning & preparing build directory..."
sudo rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

echo ">>> [2/7] Configuring Debian Live-Build (UEFI + Legacy BIOS + Plymouth + 404 Fix)..."
lb config \
  --distribution "$DISTRO" \
  --architectures "$ARCH" \
  --archive-areas "main contrib non-free non-free-firmware" \
  --mirror-bootstrap "http://deb.debian.org/debian/" \
  --mirror-chroot "http://deb.debian.org/debian/" \
  --mirror-binary "http://deb.debian.org/debian/" \
  --apt-indices false \
  --apt-recommends false \
  --debian-installer none \
  --bootloaders "syslinux,grub-efi" \
  --bootappend-live "boot=live components quiet splash locales=en_IN.UTF-8 timezone=Asia/Kolkata" \
  --binary-images iso-hybrid \
  --iso-application "Sarotech LA OS Office Edition" \
  --iso-publisher "SAROTECH - Prashant Latta" \
  --iso-volume "LA_OS_OFFICE" \
  --memtest none

echo ">>> [3/7] Adding Essential Packages (Student + Cyber Cafe + e-Mitra + General User, Zero Bloat)..."
mkdir -p config/package-lists

cat <<'EOF' > config/package-lists/la-os-core.list.chroot
# --- Core Kernel, Boot, Firmware & Networking ---
linux-image-amd64
live-boot
systemd-sysv
plymouth
plymouth-themes
network-manager
network-manager-gnome
wpasupplicant
blueman
bluez
firmware-linux-free
firmware-misc-nonfree
firmware-iwlwifi
firmware-realtek
intel-microcode
amd64-microcode
ufw

# --- Lightweight Win11-style Desktop (~500MB Idle RAM) ---
xorg
lightdm
lightdm-gtk-greeter
xfce4
xfce4-whiskermenu-plugin
xfce4-pulseaudio-plugin
xfce4-power-manager
xfce4-notifyd
xfce4-taskmanager
thunar
thunar-archive-plugin
tumbler
picom
policykit-1-gnome
gvfs
gvfs-backends
gvfs-fuse
gvfs-mtp
mtp-tools
gtk2-engines-murrine
gnome-themes-extra

# --- GUI OS Installer (Vyavasthit Hard Disk Install) ---
calamares
calamares-settings-debian

# --- 4GB RAM + HDD Speed Optimization ---
zram-tools
preload
earlyoom

# --- Student, Cyber Cafe, e-Mitra & General Daily Essentials ---
firefox-esr
libreoffice-writer
libreoffice-calc
libreoffice-impress
libreoffice-gtk3
evince
pdfarranger
ghostscript
simple-scan
sane-utils
galculator
mousepad
ristretto
mpv
xfce4-screenshooter
file-roller
p7zip-full
unzip
imagemagick
curl
wget
zenity
xdg-utils

# --- Full Printer Stack & Hindi/English Typing + Fonts ---
cups
system-config-printer
hplip
printer-driver-gutenprint
fonts-noto-core
fonts-lohit-deva
ibus
ibus-m17n
m17n-db

# --- Windows (.exe) & Android (Waydroid + F-Droid) On-Demand Bridges ---
wine
wine64
winetricks
weston
python3
ca-certificates
EOF

echo ">>> [4/7] Copying Wallpapers, 70% Tweaked Icons & Plymouth Boot Animation..."
mkdir -p config/includes.chroot/usr/share/backgrounds/la-os
mkdir -p config/includes.chroot/usr/share/icons/LA-OS-Office-70
mkdir -p config/includes.chroot/usr/share/plymouth/themes/la-os
mkdir -p config/includes.chroot/etc/skel/Desktop
mkdir -p config/includes.chroot/etc/skel/.config/autostart
mkdir -p config/includes.chroot/etc/skel/.config/xfce4/panel
mkdir -p config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml
mkdir -p config/includes.chroot/etc/firefox-esr/policies
mkdir -p config/includes.chroot/usr/local/bin
mkdir -p config/includes.chroot/usr/share/applications
mkdir -p config/hooks/live

if [ -d "$ASSETS_DIR/wallpapers" ]; then
  cp -r "$ASSETS_DIR/wallpapers/"* config/includes.chroot/usr/share/backgrounds/la-os/ || true
fi

if [ -d "$ASSETS_DIR/icons/LA-OS-Office-70" ]; then
  cp -r "$ASSETS_DIR/icons/LA-OS-Office-70/"* config/includes.chroot/usr/share/icons/LA-OS-Office-70/ || true
fi

if [ -d "$ASSETS_DIR/plymouth/la-os" ]; then
  cp -r "$ASSETS_DIR/plymouth/la-os/"* config/includes.chroot/usr/share/plymouth/themes/la-os/ || true
fi

echo ">>> [5/7] Creating Chroot Hooks (4GB RAM/HDD Tweaks, Branding, Win11 Theme, Plymouth)..."

# Hook 1: Optimization, Branding, Firewall & Debloat Unwanted Daemons
cat <<'EOF' > config/hooks/live/01-la-os-optimize.hook.chroot
#!/bin/sh
set -e

# 1. OS Identity Branding (Sarotech LA OS)
cat <<'OSREL' > /etc/os-release
PRETTY_NAME="Sarotech LA OS (Office Edition v1.0)"
NAME="Sarotech LA OS"
VERSION_ID="1.0"
VERSION="1.0 (Office Edition)"
ID=laos
ID_LIKE=debian
HOME_URL="https://github.com/prashantlatta123-max"
OSREL

# 2. ZRAM Setup (50% LZ4 Compressed RAM for 4GB machines)
cat <<'ZRAM' > /etc/default/zramswap
ALGO=lz4
PERCENT=50
PRIORITY=100
ZRAM

# 3. HDD & Low-RAM Kernel Tweaks
cat <<'SYSCTL' > /etc/sysctl.d/99-la-os-hdd.conf
vm.swappiness=10
vm.vfs_cache_pressure=50
vm.dirty_ratio=10
vm.dirty_background_ratio=5
SYSCTL

# 4. LightDM Login Screen Branding
if [ -f /etc/lightdm/lightdm-gtk-greeter.conf ]; then
  sed -i 's|^#*background=.*|background=/usr/share/backgrounds/la-os/sarotech-branding.jpg|' /etc/lightdm/lightdm-gtk-greeter.conf
  sed -i 's|^#*theme-name=.*|theme-name=Fluent-round-Dark|' /etc/lightdm/lightdm-gtk-greeter.conf
  sed -i 's|^#*icon-theme-name=.*|icon-theme-name=LA-OS-Office-70|' /etc/lightdm/lightdm-gtk-greeter.conf
fi

# 5. Update Icon Cache
if [ -d /usr/share/icons/LA-OS-Office-70 ]; then
  gtk-update-icon-cache -f -t /usr/share/icons/LA-OS-Office-70 || true
fi

# 6. Enable Essential Services & Firewall, Disable Useless Background Bloat
systemctl enable zramswap.service 2>/dev/null || true
systemctl enable earlyoom.service 2>/dev/null || true
systemctl enable preload.service 2>/dev/null || true
systemctl enable cups.service 2>/dev/null || true
systemctl enable bluetooth.service 2>/dev/null || true
systemctl enable ufw.service 2>/dev/null || true
ufw --force enable 2>/dev/null || true

# Disable rarely used background services to save RAM & HDD I/O
systemctl disable ModemManager.service 2>/dev/null || true
systemctl disable avahi-daemon.service 2>/dev/null || true
systemctl disable avahi-daemon.socket 2>/dev/null || true
EOF
chmod +x config/hooks/live/01-la-os-optimize.hook.chroot

# Hook 2: Fluent Win11 Dark Theme Auto-Install
cat <<'EOF' > config/hooks/live/02-la-os-win11-theme.hook.chroot
#!/bin/sh
set -e

apt-get update
apt-get install -y --no-install-recommends git sassc

TMP_THEME="/tmp/fluent-theme"
if git clone --depth 1 https://github.com/vinceliuice/Fluent-gtk-theme.git "$TMP_THEME"; then
  cd "$TMP_THEME"
  ./install.sh -d /usr/share/themes -c dark -s compact --tweaks round noborder || true
  cd /
  rm -rf "$TMP_THEME"
fi

apt-get purge -y git sassc || true
apt-get autoremove -y --purge || true
apt-get clean
EOF
chmod +x config/hooks/live/02-la-os-win11-theme.hook.chroot

# Hook 3: Plymouth Boot Animation & GRUB Branding
cat <<'EOF' > config/hooks/live/03-la-os-plymouth.hook.chroot
#!/bin/sh
set -e

if [ -f /usr/share/plymouth/themes/la-os/la-os.plymouth ]; then
  plymouth-set-default-theme -R la-os || true
fi

if [ -f /etc/default/grub ]; then
  sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"/' /etc/default/grub
  sed -i 's/^GRUB_DISTRIBUTOR=.*/GRUB_DISTRIBUTOR="Sarotech LA OS"/' /etc/default/grub
fi
EOF
chmod +x config/hooks/live/03-la-os-plymouth.hook.chroot

echo ">>> [6/7] Configuring Win11 UI (/etc/skel), Browser Bookmarks, Wine .exe Handler, Android & e-Mitra Tools..."

# 1. Firefox ESR Enterprise Policies (Pre-loaded Student + e-Mitra + Cyber Cafe Bookmarks)
cat <<'EOF' > config/includes.chroot/etc/firefox-esr/policies/policies.json
{
  "policies": {
    "DisableTelemetry": true,
    "DisablePocket": true,
    "DontCheckDefaultBrowser": true,
    "Bookmarks": [
      { "Title": "SSO Rajasthan", "URL": "https://sso.rajasthan.gov.in", "Placement": "toolbar" },
      { "Title": "e-Mitra Portal", "URL": "https://emitra.rajasthan.gov.in", "Placement": "toolbar" },
      { "Title": "DigiLocker", "URL": "https://www.digilocker.gov.in", "Placement": "toolbar" },
      { "Title": "NCERT Books", "URL": "https://ncert.nic.in/textbook.php", "Placement": "toolbar" },
      { "Title": "F-Droid Apps", "URL": "https://f-droid.org", "Placement": "toolbar" }
    ]
  }
}
EOF

# 2. Windows .exe Double-Click Launcher (Wine Association)
cat <<'EOF' > config/includes.chroot/usr/share/applications/wine-exe-runner.desktop
[Desktop Entry]
Type=Application
Name=Run Windows App (Wine)
Exec=wine start /unix %f
MimeType=application/x-ms-dos-executable;application/x-msi;application/x-ms-shortcut;
NoDisplay=false
Icon=application-x-executable
EOF

# 3. GTK Theme, Custom Icon Theme & Fonts
cat <<'EOF' > config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Fluent-round-Dark"/>
    <property name="IconThemeName" type="string" value="LA-OS-Office-70"/>
  </property>
  <property name="Gtk" type="empty">
    <property name="FontName" type="string" value="Noto Sans 10"/>
  </property>
</channel>
EOF

# 4. Window Manager (Win11 Right-side Buttons, Picom Compositor)
cat <<'EOF' > config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Fluent-round-Dark"/>
    <property name="button_layout" type="string" value="O|HMC"/>
    <property name="title_font" type="string" value="Noto Sans Bold 10"/>
    <property name="use_compositing" type="bool" value="false"/>
    <property name="snap_to_border" type="bool" value="true"/>
    <property name="snap_to_windows" type="bool" value="true"/>
  </property>
</channel>
EOF

# 5. Win11 Centered Bottom Taskbar (xfce4-panel.xml)
cat <<'EOF' > config/includes.chroot/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-panel" version="1.0">
  <property name="configver" type="int" value="2"/>
  <property name="panels" type="array">
    <value type="int" value="1"/>
    <property name="dark-mode" type="bool" value="true"/>
    <property name="panel-1" type="empty">
      <property name="position" type="string" value="p=8;x=0;y=0"/>
      <property name="length" type="uint" value="100"/>
      <property name="position-locked" type="bool" value="true"/>
      <property name="icon-size" type="uint" value="26"/>
      <property name="size" type="uint" value="44"/>
      <property name="background-style" type="uint" value="1"/>
      <property name="background-rgba" type="array">
        <value type="double" value="0.09"/>
        <value type="double" value="0.10"/>
        <value type="double" value="0.13"/>
        <value type="double" value="0.92"/>
      </property>
      <property name="plugin-ids" type="array">
        <value type="int" value="1"/>
        <value type="int" value="2"/>
        <value type="int" value="3"/>
        <value type="int" value="4"/>
        <value type="int" value="5"/>
        <value type="int" value="6"/>
        <value type="int" value="7"/>
        <value type="int" value="8"/>
        <value type="int" value="9"/>
      </property>
    </property>
  </property>
  <property name="plugins" type="empty">
    <property name="plugin-1" type="string" value="separator">
      <property name="expand" type="bool" value="true"/>
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-2" type="string" value="whiskermenu"/>
    <property name="plugin-3" type="string" value="tasklist">
      <property name="show-labels" type="bool" value="false"/>
      <property name="grouping" type="uint" value="1"/>
      <property name="flat-buttons" type="bool" value="true"/>
      <property name="show-handle" type="bool" value="false"/>
    </property>
    <property name="plugin-4" type="string" value="separator">
      <property name="expand" type="bool" value="true"/>
      <property name="style" type="uint" value="0"/>
    </property>
    <property name="plugin-5" type="string" value="systray">
      <property name="square-icons" type="bool" value="true"/>
      <property name="icon-size" type="int" value="18"/>
    </property>
    <property name="plugin-6" type="string" value="pulseaudio">
      <property name="enable-keyboard-shortcuts" type="bool" value="true"/>
    </property>
    <property name="plugin-7" type="string" value="power-manager-plugin"/>
    <property name="plugin-8" type="string" value="clock">
      <property name="digital-layout" type="uint" value="1"/>
      <property name="digital-time-format" type="string" value="%I:%M %p"/>
      <property name="digital-date-format" type="string" value="%d-%m-%Y"/>
    </property>
    <property name="plugin-9" type="string" value="showdesktop"/>
  </property>
</channel>
EOF

# 6. Whisker Start Menu (Uses Custom LA OS Start Logo)
cat <<'EOF' > config/includes.chroot/etc/skel/.config/xfce4/panel/whiskermenu-2.rc
button-icon=distributor-logo
button-single-row=true
show-button-title=false
show-button-icon=true
launcher-show-name=true
launcher-show-description=false
launcher-icon-size=2
category-icon-size=1
view-mode=2
position-search-alternate=true
position-commands-alternate=true
menu-width=540
menu-height=520
menu-opacity=95
EOF

# 7. Lightweight Picom (Rounded Corners, Zero Heavy Blur)
cat <<'EOF' > config/includes.chroot/etc/skel/.config/picom.conf
backend = "xrender";
vsync = true;
corner-radius = 8;
rounded-corners-exclude = [
  "window_type = 'dock'",
  "window_type = 'desktop'"
];
shadow = true;
shadow-radius = 10;
shadow-opacity = 0.35;
fading = true;
fade-in-step = 0.05;
fade-out-step = 0.05;
blur-background = false;
EOF

# 8. Auto-Wallpaper, Picom & First-Boot Welcome Hub
cat <<'EOF' > config/includes.chroot/usr/local/bin/la-os-apply-wallpaper
#!/usr/bin/env bash
sleep 2
WALL="/usr/share/backgrounds/la-os/default-crystal.jpg"
if [ -f "$WALL" ]; then
  for prop in $(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep "last-image"); do
    xfconf-query -c xfce4-desktop -p "$prop" -s "$WALL"
  done
fi
pkill picom 2>/dev/null || true
picom --config "$HOME/.config/picom.conf" -b 2>/dev/null || true

# Start IBus for Hindi/English Typing
ibus-daemon -drx 2>/dev/null || true

# First-boot Welcome Popup (runs once)
if [ ! -f "$HOME/.la-os-welcomed" ]; then
  touch "$HOME/.la-os-welcomed"
  zenity --info --width=440 --title="Welcome to Sarotech LA OS" \
    --text="Sarotech LA OS (Office Edition v1.0) mein aapka swagat hai!\n\n• 4GB RAM + HDD Optimized (ZRAM Active)\n• e-Mitra Photo Resizer & PDF Tools Desktop par hain\n• Windows (.exe) files par seedha double-click karein\n• Android (F-Droid) apps ke liye Desktop shortcut chalayein\n\nDeveloper: Prashant Latta (SAROTECH)"
fi
EOF
chmod +x config/includes.chroot/usr/local/bin/la-os-apply-wallpaper

cat <<'EOF' > config/includes.chroot/etc/skel/.config/autostart/la-os-init.desktop
[Desktop Entry]
Type=Application
Name=LA OS UI & Welcome Init
Exec=/usr/local/bin/la-os-apply-wallpaper
OnlyShowIn=XFCE;
EOF

# 9. On-Demand Android (Waydroid + F-Droid Basic) Bridge via Weston
cat <<'EOF' > config/includes.chroot/usr/local/bin/la-os-android-setup
#!/usr/bin/env bash
set -e
zenity --info --title="LA OS Android Bridge" --text="Yeh tool Waydroid aur F-Droid Basic ko setup karega. Internet connected hona chahiye.\n(Band rehne par yeh 0 MB RAM leta hai.)"

if ! command -v waydroid >/dev/null 2>&1; then
  pkexec bash -c '
    curl -s https://repo.waydro.id | bash
    apt-get install -y waydroid
    waydroid init -s VANILLA
  '
fi

mkdir -p "$HOME/.la-os"
if [ ! -f "$HOME/.la-os/F-Droid-Basic.apk" ]; then
  wget -O "$HOME/.la-os/F-Droid-Basic.apk" "https://f-droid.org/F-DroidBasic.apk" || true
fi

weston --width=1024 --height=680 -- waydroid show-full-ui &
sleep 8
waydroid app install "$HOME/.la-os/F-Droid-Basic.apk" 2>/dev/null || true
EOF
chmod +x config/includes.chroot/usr/local/bin/la-os-android-setup

cat <<'EOF' > config/includes.chroot/etc/skel/Desktop/Android-FDroid.desktop
[Desktop Entry]
Version=1.0
Type=Application
Name=Android Apps (F-Droid)
Comment=Install & Run Android Apps on LA OS
Exec=/usr/local/bin/la-os-android-setup
Icon=system-software-install
Terminal=false
Categories=Utility;
EOF
chmod +x config/includes.chroot/etc/skel/Desktop/Android-FDroid.desktop

# 10. e-Mitra & Cyber Cafe Photo/Sign Resizer (20KB - 50KB)
cat <<'EOF' > config/includes.chroot/usr/local/bin/la-os-photo-resize
#!/usr/bin/env bash
FILE=$(zenity --file-selection --title="e-Mitra Photo / Sign Select Karein")
[ -z "$FILE" ] && exit 0
TARGET_KB=$(zenity --entry --title="Target Size (KB)" --text="Kitne KB ke andar chahiye? (jaise 50 ya 20)" --entry-text="50")
[ -z "$TARGET_KB" ] && exit 0
OUT="${FILE%.*}_resized_${TARGET_KB}kb.jpg"
convert "$FILE" -strip -define jpeg:extent="${TARGET_KB}kb" "$OUT"
zenity --info --text="Ready! File save ho gayi:\n$OUT"
EOF
chmod +x config/includes.chroot/usr/local/bin/la-os-photo-resize

cat <<'EOF' > config/includes.chroot/etc/skel/Desktop/eMitra-Photo-Resizer.desktop
[Desktop Entry]
Version=1.0
Type=Application
Name=e-Mitra Photo Resizer
Comment=Photo aur Sign ko turant 20KB-50KB mein badlein
Exec=/usr/local/bin/la-os-photo-resize
Icon=camera-photo
Terminal=false
Categories=Office;
EOF
chmod +x config/includes.chroot/etc/skel/Desktop/eMitra-Photo-Resizer.desktop

echo ">>> [7/7] Building Bootable Sarotech LA OS ISO..."
sudo lb build

mv live-image-amd64.hybrid.iso "../${OS_NAME}-amd64.iso"
echo ">>> SUCCESS! ISO Ready: ${OS_NAME}-amd64.iso"
