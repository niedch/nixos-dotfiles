#!/usr/bin/env bash

# Reload GTK3 apps / Chromium (they watch gtk-theme-name, not color-scheme).
# Toggle to a different *real* theme and back to force notify::gtk-theme-name.
current_theme="$(gsettings get org.gnome.desktop.interface gtk-theme)"
current_theme="${current_theme#\'}"; current_theme="${current_theme%\'}"

if [[ "$current_theme" == "Adwaita" ]]; then
    gsettings set org.gnome.desktop.interface gtk-theme "adw-gtk3"
else
    gsettings set org.gnome.desktop.interface gtk-theme "Adwaita"
fi
sleep 0.1
gsettings set org.gnome.desktop.interface gtk-theme "$current_theme"

# Reload GTK4 / libadwaita apps (they watch color-scheme).
current_scheme="$(gsettings get org.gnome.desktop.interface color-scheme)"
current_scheme="${current_scheme#\'}"; current_scheme="${current_scheme%\'}"

if [[ "$current_scheme" == "prefer-dark" ]]; then
    gsettings set org.gnome.desktop.interface color-scheme "prefer-light"
else
    gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"
fi
sleep 0.1
gsettings set org.gnome.desktop.interface color-scheme "$current_scheme"
