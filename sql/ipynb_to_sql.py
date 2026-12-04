import json, re, sys, pathlib

def convert(nb_path, out_path):
    nb = json.load(open(nb_path, encoding="utf-8"))
    parts, skipped = [], []
    for i, c in enumerate(nb["cells"]):
        src = "".join(c["source"]).rstrip()
        if c["cell_type"] == "markdown":
            parts.append("\n".join(("-- " + l).rstrip() for l in src.splitlines()))
        elif c["cell_type"] == "code":
            first = src.splitlines()[0] if src else ""
            if first.startswith("%%sql"):                 # whole cell is SQL
                parts.append("\n".join(src.splitlines()[1:]).strip())
            elif first.startswith("%sql ") and not first.startswith("%sql sqlite"):  # one-line SQL
                parts.append(src[len("%sql "):].strip())
            else:                                          # python / magics / setup
                skipped.append(i)
    pathlib.Path(out_path).write_text("\n\n".join(p for p in parts if p) + "\n", encoding="utf-8")
    return skipped

for f in sys.argv[1:]:
    out = pathlib.Path("sql") / (pathlib.Path(f).stem + ".sql")
    print(f, "->", out, "| skipped non-SQL code cells:", convert(f, out))
