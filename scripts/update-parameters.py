"""Update single-character parameter commands from an explicit UnicodeData.txt."""

import re
import sys
from pathlib import Path

styles = {
    "mathbb": "DOUBLE-STRUCK",
    "mathcal": "SCRIPT",
    "mathfrak": "FRAKTUR",
    "mathbf": "BOLD",
    "mathit": "ITALIC",
    "mathsf": "SANS-SERIF",
    "mathtt": "MONOSPACE",
}
records = [line.split(";") for line in Path(sys.argv[1]).read_text().splitlines()]
path = Path(__file__).resolve().parents[1] / "lua/flash-any/tables/latex.tsv"
owned = tuple(command + "{" for command in (*styles, "frac"))
rows = {
    tuple(line.split("\t"))
    for line in path.read_text().splitlines()
    if not line.split("\t")[1].startswith(owned)
}
for command, style in styles.items():
    forms = {}
    # Prefer mathematical alphabet characters; BMP letterlike symbols fill gaps.
    for prefix in ("MATHEMATICAL " + style, "BLACK-LETTER" if style == "FRAKTUR" else style):
        for fields in records:
            if not re.fullmatch(re.escape(prefix) + r" (?:CAPITAL|SMALL|DIGIT) [A-Z]+", fields[1]):
                continue
            decomposition = fields[5].split()
            if len(decomposition) == 2 and decomposition[0] == "<font>":
                argument = chr(int(decomposition[1], 16))
                if argument.isascii() and argument.isalnum():
                    forms.setdefault(argument, chr(int(fields[0], 16)))
    if command == "mathit":
        fields = next(fields for fields in records if fields[1] == "PLANCK CONSTANT")
        assert fields[5] == "<font> 0068"
        forms["h"] = chr(int(fields[0], 16))
    assert len(forms) == (62 if command in {"mathbb", "mathbf", "mathsf", "mathtt"} else 52), command
    rows.update((text, command + "{" + argument + "}") for argument, text in forms.items())
for fields in records:
    if fields[1].startswith("VULGAR FRACTION "):
        numeric = "0/3" if fields[1] == "VULGAR FRACTION ZERO THIRDS" else fields[8]
        numerator, denominator = numeric.split("/")
        rows.add((chr(int(fields[0], 16)), "frac{" + numerator + "}{" + denominator + "}"))
path.write_text("".join(text + "\t" + code + "\n" for text, code in sorted(rows)))
print(f"{len({text for text, _ in rows})} symbols / {len(rows)} commands")
