# Mixxx 2.5 uses ~/.mixxx even when XDG_CONFIG_HOME is set.
mixxx_skin="$HOME/.mixxx/skins/NixC Matugen"
publish_theme "$cache/mixxx-matugen.qss" "$mixxx_skin/style.qss"
publish_theme "@manifest@" "$mixxx_skin/skin.xml"
