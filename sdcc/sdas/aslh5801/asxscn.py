#!/usr/bin/env python3
"""Compare an sdas listing with the opcode bytes written in its comments.

The comparison follows asxscn for a hex listing with 16-bit addresses:
the two error columns are skipped, each assembled byte is three columns
(relocation flag plus two hex digits), and a cycle count in column 22
drops the last field. -c reads the last semicolon. -i does not require
the relocation flags to match.
"""

import sys

NERR = 2
# hex, 2 address bytes: skip to address, address width, field count, field width
ADDR_AT = 3
ADDR_WIDTH = 4
FIELDS = 6
FIELD_WIDTH = 3


def _at(text, i):
    return text[i] if 0 <= i < len(text) else "\0"


def _hex_digit(ch):
    return ch in "0123456789abcdefABCDEF"


def _digits(text, i, n):
    for _ in range(n):
        if not _hex_digit(_at(text, i)):
            return False
        i += 1
    return True


def _blank(code, ic, expect, ie, n):
    blanks = 0
    for _ in range(n):
        c = _at(code, ic)
        if c in " \t\0":
            blanks += 1
        if c not in "\0\t":
            ic += 1
        e = _at(expect, ie)
        if e in " \t\0":
            blanks += 1
        if e not in "\0\t":
            ie += 1
    return blanks == n + n, ic, ie


def _same(code, ic, expect, ie, n, ignore):
    for _ in range(n):
        c = _at(code, ic)
        e = _at(expect, ie)
        if c.lower() != e.lower():
            both_digits = _hex_digit(c) and _hex_digit(e)
            if both_digits or not ignore:
                return False, ic, ie
        if c != "\0":
            ic += 1
        if e != "\0":
            ie += 1
    return True, ic, ie


def scan(path, last_semi=False, ignore=False):
    """Return (differences, lines_compared)."""
    diffs = 0
    compared = 0
    with open(path, "r", errors="replace") as handle:
        for raw in handle:
            line = raw.rstrip("\r\n").rstrip()
            if len(line) <= ADDR_AT:
                continue
            i = NERR
            ok = True
            while i < ADDR_AT:
                if _at(line, i) != " ":
                    ok = False
                    break
                i += 1
            if not ok:
                continue
            if line[ADDR_AT:ADDR_AT + ADDR_WIDTH].strip(" ") == "":
                continue
            if not _digits(line, ADDR_AT, ADDR_WIDTH):
                continue
            p = ADDR_AT + ADDR_WIDTH
            if not _hex_digit(_at(line, p + 1)):
                continue
            if last_semi:
                semi = line.rfind(";", p)
            else:
                semi = line.find(";", p)
            if semi < 0 or semi + 1 >= len(line):
                continue
            compared += 1
            fields = FIELDS - 1 if len(line) > 22 and line[22] == "[" else FIELDS
            q = semi + 1
            width = FIELD_WIDTH
            if _hex_digit(_at(line, q)):
                p += 1
                width -= 1
            match, p, q = _same(line, p, line, q, width, ignore)
            if not match:
                print("''%s''" % line)
                diffs += 1
                continue
            for _ in range(fields - 1):
                # blank() only looks; it does not consume the field.
                empty, _, _ = _blank(line, p, line, q, FIELD_WIDTH)
                if empty:
                    break
                match, p, q = _same(line, p, line, q, FIELD_WIDTH, ignore)
                if not match:
                    print("''%s''" % line)
                    diffs += 1
                    break
    return diffs, compared


def error_letters(path):
    """Return how many listing lines show a different error letter than their comment."""
    bad = 0
    seen = 0
    with open(path, "r", errors="replace") as handle:
        for raw in handle:
            line = raw.rstrip("\r\n")
            if len(line) < ADDR_AT + ADDR_WIDTH:
                continue
            if not ("a" <= line[0] <= "z" or "A" <= line[0] <= "Z"):
                continue
            if line[1:3] != "  " or not _digits(line, ADDR_AT, ADDR_WIDTH):
                continue
            seen += 1
            semi = line.find(";")
            if semi < 0 or semi + 1 >= len(line) or not line[semi + 1].isalpha():
                print("''%s''" % line)
                bad += 1
                continue
            if line[0].lower() != line[semi + 1].lower():
                print("''%s''" % line)
                bad += 1
    return bad, seen


def main(argv):
    last_semi = False
    ignore = False
    letters = False
    files = []
    for arg in argv[1:]:
        if arg == "-c":
            last_semi = True
        elif arg == "-i":
            ignore = True
        elif arg == "--letters":
            letters = True
        elif arg.startswith("-"):
            print("usage: asxscn.py [-c] [-i] [--letters] listing", file=sys.stderr)
            return 2
        else:
            files.append(arg)
    if len(files) != 1:
        print("usage: asxscn.py [-c] [-i] [--letters] listing", file=sys.stderr)
        return 2
    if letters:
        bad, seen = error_letters(files[0])
        print("%d error-letter difference(s) in %d line(s) of %s" % (bad, seen, files[0]))
        return 1 if bad or seen == 0 else 0
    diffs, compared = scan(files[0], last_semi, ignore)
    if compared == 0:
        print("?ASXSCN-E-Invalid File Format")
        return 1
    print("%d code difference(s) found in file %s" % (diffs, files[0]))
    return 1 if diffs else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
