{
  echo '<* if {{ is_dark_mode }} *>'
  sed -Ef "$palette" "$stockThemes/dark-ardour.colors"
  echo '<* else *>'
  sed -Ef "$palette" "$stockThemes/captain_light-ardour.colors"
  echo '<* endif *>'
} > "$out"
