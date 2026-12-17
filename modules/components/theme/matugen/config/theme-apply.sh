cursor="BreezeX-RosePine-Linux"
cursor_size=24
ui_font="Noto Sans"

cache="$HOME/.cache/matugen"
config="$HOME/.config"
xdg_config="${XDG_CONFIG_HOME:-$config}"
xdg_data="${XDG_DATA_HOME:-$HOME/.local/share}"
mkdir -p "$cache"
exec 9>"$cache/theme-apply.lock"
flock 9

# --restore: replay the last wallpaper/mode (used at login).
if [ "${1:-}" = "--restore" ]; then
  [ -f "$cache/last-args" ] || exit 0
  mapfile -d "" -t last < "$cache/last-args"
  set -- "${last[@]}"
fi

wallpaper="${1:-}"
mode="${2:-dark}"

if [ -z "$wallpaper" ] || [ ! -f "$wallpaper" ]; then
  echo "usage: theme-apply <wallpaper> [dark|light]" >&2
  exit 1
fi
wallpaper=$(realpath -s -- "$wallpaper")

# Material scheme: tonal-spot (balanced, soft accents; MATUGEN_SCHEME
# overrides). Light mode also gets --lightness-light, which pulls
# every tone ~7% darker: stock Material light surfaces are tone 98,
# almost pure white; this turns them into soft wallpaper tints.
scheme="${MATUGEN_SCHEME:-scheme-tonal-spot}"
case "$mode" in
  dark)
    icons="Papirus-Dark"; gtk_theme="adw-gtk3-dark"; prefer_dark=1
    lightness=(--lightness-dark 0)
    ;;
  light)
    icons="Papirus-Light"; gtk_theme="adw-gtk3"; prefer_dark=0
    lightness=(--lightness-light -0.07)
    ;;
  *) echo "mode must be dark or light" >&2; exit 1 ;;
esac

# Pick the source color. matugen lists the wallpaper's main colors
# best-first (Material's own ranking, which already weighs how much
# of the image each color covers). Keep its top pick unless that one
# is really grey (HSL saturation < 12%, e.g. a grey photo with a red
# car); then take the most saturated candidate. Saturation, not raw
# RGB spread, so dark-but-tinted colors (navy, slate) count as
# colors: a mostly black-and-slate wallpaper gives a slate theme, not
# one tinted by a small red detail. An explicit index also stops
# matugen from asking interactively.
saturation() {
  local hex="${1#\#}" r g b max min sum
  r=$((16#${hex:0:2})); g=$((16#${hex:2:2})); b=$((16#${hex:4:2}))
  max=$r; min=$r
  for c in $g $b; do
    [ "$c" -gt "$max" ] && max=$c
    [ "$c" -lt "$min" ] && min=$c
  done
  sum=$((max + min))
  [ "$sum" -gt 255 ] && sum=$((510 - sum))
  [ "$sum" -eq 0 ] && { echo 0; return; }
  echo $((100 * (max - min) / sum))
}
mapfile -t candidates < <(matugen image "$wallpaper" --show-source-colors 2>/dev/null | grep -oE '#[0-9a-fA-F]{6}')
index=0
if [ "${#candidates[@]}" -gt 0 ] && [ "$(saturation "${candidates[0]}")" -lt 12 ]; then
  best_sat=12
  for i in "${!candidates[@]}"; do
    sat=$(saturation "${candidates[$i]}")
    if [ "$sat" -gt "$best_sat" ]; then
      index=$i
      best_sat=$sat
    fi
  done
fi

matugen image "$wallpaper" \
  --mode "$mode" \
  --type "$scheme" \
  --source-color-index "$index" \
  "${lightness[@]}" \
  --quiet

# shellcheck source=/dev/null
. "$cache/colors.sh"

# Replace a file even if it is a stale (read-only) home-manager link.
put() { mkdir -p "$(dirname "$2")"; rm -f "$2"; cp -f "$1" "$2"; }
link() { mkdir -p "$(dirname "$2")"; ln -sfn "$1" "$2"; }

# Publish complete files, skipping identical contents on restore.
publish_theme() {
  local temporary
  if cmp -s -- "$1" "$2"; then return; fi
  mkdir -p -- "$(dirname -- "$2")"
  temporary=$(mktemp -- "$2.XXXXXX")
  if ! { cat -- "$1" > "$temporary" && mv -fT -- "$temporary" "$2"; }; then
    rm -f -- "$temporary"
    return 1
  fi
}

for publisher in "${theme_publishers[@]}"; do
  # shellcheck source=/dev/null
  . "$publisher"
done

# SDDM (login screen): same wallpaper and colors. It runs as its own
# user and can't read ~, so both go to /var/lib/nixc-theme (made
# writable for us by the sddm module); pixie reads theme.conf.user.
sddm_dir=/var/lib/nixc-theme
if [ -w "$sddm_dir" ]; then
  ext="${wallpaper##*.}"
  rm -f "$sddm_dir"/wallpaper.*
  cp -f "$wallpaper" "$sddm_dir/wallpaper.$ext"
  chmod 644 "$sddm_dir/wallpaper.$ext"
  sed "s|@WALLPAPER@|$sddm_dir/wallpaper.$ext|" "$cache/sddm-theme.conf" \
    > "$sddm_dir/theme.conf.user.tmp"
  chmod 644 "$sddm_dir/theme.conf.user.tmp"
  mv -f "$sddm_dir/theme.conf.user.tmp" "$sddm_dir/theme.conf.user"
fi

# hyprlock reads ~/.cache/matugen/wallpaper as its background.
ln -sfn "$wallpaper" "$cache/wallpaper"
link "$cache/hyprlock.conf" "$config/hypr/hyprlock.conf"

# GTK 3/4: theme, icons, cursor, dark preference and colors.
for v in 3.0 4.0; do
  link "$cache/gtk.css" "$xdg_config/gtk-$v/gtk.css"
  rm -f "$xdg_config/gtk-$v/settings.ini"
  printf '%s\n' \
    "[Settings]" \
    "gtk-theme-name=$gtk_theme" \
    "gtk-icon-theme-name=$icons" \
    "gtk-cursor-theme-name=$cursor" \
    "gtk-cursor-theme-size=$cursor_size" \
    "gtk-font-name=$ui_font 11" \
    "gtk-application-prefer-dark-theme=$prefer_dark" \
    > "$xdg_config/gtk-$v/settings.ini"
done
gsettings set org.gnome.desktop.interface color-scheme "prefer-$mode" || true
gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme" || true
gsettings set org.gnome.desktop.interface icon-theme "$icons" || true
gsettings set org.gnome.desktop.interface cursor-theme "$cursor" || true
gsettings set org.gnome.desktop.interface cursor-size "$cursor_size" || true

# KDE apps can load the same palette through kdeglobals or as a
# named KColorScheme. Apps pick up the colors on next launch.
sed "s/@ICON_THEME@/$icons/" "$cache/kdeglobals" > "$cache/kdeglobals.tmp"
put "$cache/kdeglobals.tmp" "$xdg_config/kdeglobals"
publish_theme "$cache/kdeglobals.tmp" "$xdg_data/color-schemes/Matugen.colors"
for qt in qt6ct qt5ct; do
  style=Darkly
  [ "$qt" = qt5ct ] && style=Fusion
  rm -f "$xdg_config/$qt/$qt.conf"
  mkdir -p "$xdg_config/$qt"
  printf '%s\n' \
    "[Appearance]" \
    "color_scheme_path=$cache/qt-colors.conf" \
    "custom_palette=true" \
    "icon_theme=$icons" \
    "standard_dialogs=default" \
    "style=$style" \
    "" \
    "[Fonts]" \
    "fixed=\"JetBrainsMono Nerd Font,11\"" \
    "general=\"$ui_font,11\"" \
    > "$xdg_config/$qt/$qt.conf"
done

# wlogout: GTK can't load SVGs in wlogout's environment, so render
# the stock icons to PNG, colored like the text.
rm -rf "$cache/icons"
mkdir -p "$cache/icons"
for f in "$wlogout_assets"/*.svg; do
  sed "s|<path |<path fill=\"$on_surface\" |g" "$f" \
    | rsvg-convert --width 256 --height 256 \
      --output "$cache/icons/$(basename "$f" .svg).png"
done
link "$cache/icons" "$config/wlogout/icons"
link "$cache/wlogout.css" "$config/wlogout/style.css"

# swaync reads ~/.config/swaync/style.css before /etc/xdg.
link "$cache/swaync.css" "$config/swaync/style.css"
timeout 3s swaync-client --reload-css >/dev/null 2>&1 || true

# kitty: recolor every open window (each instance appends its PID
# to the socket name). New windows include kitty-colors.conf.
for sock in /tmp/kitty-theme.sock*; do
  [ -S "$sock" ] || continue
  "$kitten" @ --to "unix:$sock" \
    set-colors --all --configured "$cache/kitty-colors.conf" >/dev/null 2>&1 || true
done

# tmux: re-source the colors in the running server (if any).
tmux source-file -q "$cache/tmux-colors.conf" >/dev/null 2>&1 || true

# Neovim: tell every running instance to reload its colors.
for sock in "${XDG_RUNTIME_DIR:-/run/user/$UID}"/nvim.*; do
  [ -S "$sock" ] || continue
  nvim --clean --headless --server "$sock" \
    --remote-expr 'execute("lua pcall(_G.MatugenReload)")' >/dev/null 2>&1 || true
done

# Hyprland: borders/shadow (also loaded at startup by common/theme.lua)
# and the cursor.
if hyprctl activewindow >/dev/null 2>&1; then
  hyprctl eval "dofile('$cache/hyprland-colors.lua')" >/dev/null || true
  hyprctl setcursor "$cursor" "$cursor_size" >/dev/null 2>&1 || true
fi

printf '%s\0' "$wallpaper" "$mode" > "$cache/last-args.tmp"
mv -fT -- "$cache/last-args.tmp" "$cache/last-args"
