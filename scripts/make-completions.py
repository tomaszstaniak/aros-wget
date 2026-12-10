#!/usr/bin/env python3
"""Turn the preprocessed src/main.c (stdin) into a Limpet completion file.

Called by scripts/make-completions.sh; argument: the file to write.
Format: "option <spellings> [value]" and "#: <what it does>".
"""
import re, sys

src = sys.stdin.read()
a = src.index("\nprint_help (void)")
body = src[a:src.index("};", a)]
text = "".join(s.encode().decode("unicode_escape")
               for s in re.findall(r'"((?:[^"\\]|\\.)*)"', body))
WORDS = {"progress": "bar dot", "secure-protocol": "auto SSLv3 TLSv1 TLSv1_1 TLSv1_2 TLSv1_3 PFS",
         "certificate-type": "PEM DER", "private-key-type": "PEM DER", "report-speed": "bits",
         "restrict-file-names": "unix windows nocontrol ascii lowercase uppercase",
         "compression": "auto gzip none", "regex-type": "posix"}
line = re.compile(r"^  (?:(-\w),)?\s+(--[a-z0-9-]+)(?:(\[?)=(\S+?)\]?)?(?:\s{2,}(.*))?$")
out = ["# wget: options for TAB in Limpet, made by scripts/make-completions.sh",
       "# from the help text of GNU Wget 1.25.0 as built for AROS."]
opts, cur = [], None
for l in text.split("\n"):
    m = line.match(l)
    if m:
        cur = [m[1], m[2], None if m[3] or not m[4] else m[4], m[5] or ""]
        opts.append(cur)
    elif cur is not None and l.startswith("          ") and l.strip():
        cur[3] = (cur[3] + " " + l.strip()).strip()
    else:
        cur = None
for short, name, value, desc in opts:
    key = name[2:]
    if value is None:
        v = ""
    elif key in WORDS:
        v = WORDS[key]
    elif value in ("FILE", "LOGFILE"):
        v = "<file>"
    elif value in ("DIR", "PREFIX"):
        v = "<dir>"
    else:
        v = "<value>"
    out.append(" ".join(x for x in ("option", short, name, v) if x))
    desc = re.sub(r"\s+", " ", desc)
    if len(desc) > 60:
        desc = desc[:60].rsplit(" ", 1)[0] + "..."
    if desc:
        out.append("#: " + desc)
if len(opts) < 120:
    sys.exit("only %d options found: the help text changed its layout" % len(opts))
open(sys.argv[1], "w", encoding="ascii", newline="\n").write("\n".join(out) + "\n")
print("%s: %d options" % (sys.argv[1], len(opts)))
