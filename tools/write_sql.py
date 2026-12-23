"""Writes the tables in sql/domain_names--*.sql: capital letters, signs that no name may hold, endings of Arab countries.

    python3 tools/write_sql.py

The first two come from the Unicode data of Python. The endings come from tools/arab-domains.json, which is
https://arabyhost.com/api/v1/arab-domains.json
"""
import glob
import json
import os
import unicodedata

HERE = os.path.dirname(os.path.abspath(__file__))


def capitals():
    """The two arguments of translate(). Latin, Greek, Cyrillic, Armenian; ASCII goes through lower()."""
    pairs = []
    for c in map(chr, [*range(0x80, 0x250), *range(0x370, 0x588), *range(0x1E00, 0x2000)]):
        small = c.lower()
        if small != c and len(small) == 1 and unicodedata.normalize("NFKC", c) == c:
            pairs.append((c, small))
    return "      '%s',\n      '%s'\n" % tuple("".join(side) for side in zip(*pairs))


def signs():
    """A class of everything that is no letter, no mark and no digit. Two joiners are allowed: Persian needs them."""
    ranges, now = [[0x01, 0x2C], [0x2E, 0x2F], [0x3A, 0x5E], [0x60, 0x60], [0x7B, 0x7F]], None
    for c in range(0x80, 0x110000):
        kind = unicodedata.category(chr(c))
        if kind == "Cn":
            continue  # belongs to nobody yet: goes with its neighbours
        if kind[0] in "LMN" or c in (0x200C, 0x200D):
            now = None
        elif now:
            now[1] = c
        else:
            now = [c, c]
            ranges.append(now)
    ranges = [r for r in ranges if not (r[1] >= 0xD800 and r[0] <= 0xDFFF)] + [[0xE000, 0xF8FF]]

    def sign(c):
        return "\\u%04X" % c if c < 0x10000 else "\\U%08X" % c

    lines, line = [], ""
    for first, last in ranges:
        line += sign(first) if first == last else sign(first) + "-" + sign(last)
        if len(line) > 105:
            lines.append(line)
            line = ""
    lines.append(line)
    return "      '([%s])'\n" % "'\n      '".join(lines)


def endings():
    def text(value):
        return "'%s'" % value.replace("'", "''")

    with open(os.path.join(HERE, "arab-domains.json"), encoding="utf-8") as f:
        rows = json.load(f)["data"]
    return ",\n".join("    (%s)" % ", ".join(map(text, (r["unicode"], r["tld"], r["country"]["code"], r["country"]["en"], r["country"]["ar"])))
                      for r in rows) + "\n"


def main():
    for name in glob.glob(os.path.join(HERE, "..", "sql", "domain_names--*.sql")):
        with open(name, encoding="utf-8") as f:
            sql = f.read()
        for what in (capitals, signs, endings):
            begin, end = "-- <%s>\n" % what.__name__, "-- </%s>\n" % what.__name__
            before, rest = sql.split(begin)
            sql = before + begin + what() + end + rest.split(end)[1]
        with open(name, "w", encoding="utf-8") as f:
            f.write(sql)
        print(os.path.basename(name), len(sql.encode("utf-8")), "bytes")


if __name__ == "__main__":
    main()
