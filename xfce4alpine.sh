#!/bin/sh

# get the basics
doas apk upgrade -U
doas apk add alpine-conf wget lsblk mount nano ntfs-3g 7zip fastfetch curl grep sed git openssh sudo man-pages mandoc bash bash-completion bash-doc util-linux-misc python3 w3m w3m-image w3m-doc xz shadow

# setup flatpak
doas apk add xdg-desktop-portal-gtk xdg-utils xdg-user-dirs flatpak
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

# setup dbus, udev and xorg:
doas apk add dbus dbus-x11
doas rc-update add dbus
doas setup-devd udev
doas setup-xorg-base xfce4 lightdm-gtk-greeter xfce4-terminal xfce4-screensaver xfce4-screenshooter xfce-polkit \
elogind polkit-elogind adw-gtk3 adwaita-xfce-icon-theme adwaita-icon-theme librewolf xarchiver mousepad \
gnome-disk-utility e2fsprogs-extra udisks2 gvfs-full

# add audio support and install additional packages:
doas apk add pipewire pipewire-tools pipewire-pulse pipewire-alsa pipewire-jack wireplumber xfce4-pulseaudio-plugin pavucontrol
doas addgroup "$USER" audio
doas addgroup "$USER" video

## add openrc runlevels
mkdir -p "/home/$USER/.config/rc/runlevels/xorg"
rc-update -U add pipewire xorg
rc-update -U add pipewire-pulse xorg
mkdir -p "/home/$USER/.config/rc/runlevels/wayland"
rc-update -U add pipewire wayland
rc-update -U add pipewire-pulse wayland

## write start_audio_services.sh to /home/$USER/.config
printf '\n%s\n' '## set $XDG_RUNTIME_DIR manually
if [ -z "$XDG_RUNTIME_DIR" ]; then
        XDG_RUNTIME_DIR="/tmp/$(id -u)-runtime-dir"
        mkdir -pm 0700 "$XDG_RUNTIME_DIR"
        export XDG_RUNTIME_DIR
fi

## add openrc runlevels
mkdir -p "/home/$USER/.config/rc/runlevels/xorg"
rc-update -U add pipewire xorg
rc-update -U add pipewire-pulse xorg
mkdir -p "/home/$USER/.config/rc/runlevels/wayland"
rc-update -U add pipewire wayland
rc-update -U add pipewire-pulse wayland

## start openrc xorg and wayland user services
openrc -U xorg
openrc -U wayland
' > "/home/$USER/.config/.start_audio_services.sh"

## add .start_audio_services.sh to .profile if it isn't there already
! grep -q "sh /home/$USER/.config/.start_audio_services.sh" "/home/$USER/.profile" && \
printf '%s\n%s\n' '## start audio services on login' \
"sh /home/$USER/.config/.start_audio_services.sh" >> "/home/$USER/.profile"

# add avahi to allow for local network browsing with thunar:
doas apk add avahi avahi-tools
doas rc-update add avahi-daemon
doas rc-service avahi-daemon start

# add fonts:
doas apk add fontconfig font-terminus font-inconsolata font-dejavu font-noto font-noto-cjk font-awesome font-noto-extra

# add boot services:
doas rc-update add elogind
doas rc-update add lightdm
doas rc-update add fuse

printf "\n[ INSTALL DONE, PLEASE REBOOT!! ]\n\n"; exit
