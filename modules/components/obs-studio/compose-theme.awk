# OBS reads the first @OBSThemeVars block. Merge the stock light
# variables in that block and add its icon rules in light mode.
FNR == NR {
    if (/^@OBSThemeVars \{/) { section = 1; next }
    if (section == 1 && /^}/) { section = 2; next }
    if (section == 1) vars = vars $0 "\n"
    if (section == 2) rules = rules $0 "\n"
    next
}
/@YAMI_LIGHT_VARIABLES@/ { printf "%s", vars; next }
/@YAMI_LIGHT_RULES@/ { printf "%s", rules; next }
{ print }
