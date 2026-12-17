{
  echo '<* if {{ is_dark_mode }} *>'
  sed "/^  <Theme>$/r $darkPalette" "$stockThemes/Blender_Dark.xml"
  echo '<* else *>'
  sed -Ef "$lightPalette" "$stockThemes/Blender_Light.xml"
  echo '<* endif *>'
} > "$out"
