#!/usr/bin/env python3
"""Build a searchable catalog from Unicode's fully qualified emoji list."""

import json
import re
import sys

entries = []
group = ""

with open(sys.argv[1], encoding="utf-8") as source:
    for line in source:
        if line.startswith("# group: "):
            group = line.removeprefix("# group: ").strip()
            continue

        if "; fully-qualified" not in line:
            continue

        codepoints, description = line.split(";", 1)
        name_match = re.search(r"\bE\d+(?:\.\d+)?\s+(.+)$", description)
        if name_match is None:
            continue

        entries.append(
            {
                "emoji": "".join(chr(int(codepoint, 16)) for codepoint in codepoints.split()),
                "name": name_match.group(1),
                "group": group,
            }
        )

json.dump(entries, sys.stdout, ensure_ascii=False, separators=(",", ":"))
