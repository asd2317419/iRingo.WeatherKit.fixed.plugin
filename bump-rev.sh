#!/usr/bin/env bash
# 把所有 script-path 的 ?rev=... 更新为当前时间戳，规避 Loon / CDN 缓存
set -euo pipefail
cd "$(dirname "$0")"

REV="rev$(date +%Y%m%d-%H%M%S)"
FILES=("iRingo.WeatherKit.fixed.plugin")

for f in "${FILES[@]}"; do
  [[ -f "$f" ]] || continue
  python3 - "$f" "$REV" <<'PY'
import re, sys, pathlib
path, rev = sys.argv[1], sys.argv[2]
p = pathlib.Path(path)
s = p.read_text(encoding="utf-8")
new, n = re.subn(r"(script-path=https://raw\.githubusercontent\.com/[^,\s]+)\?rev=[^,]+", r"\1?rev=" + rev, s)
new, n2 = re.subn(r"(script-path=https://raw\.githubusercontent\.com/[^,?\s]+)(?=,)", r"\1?rev=" + rev, new)
p.write_text(new, encoding="utf-8")
print(f"{path}: {n} updated, {n2} rev added -> {rev}")
PY
done

echo "---- 当前 script-path ----"
grep -o 'script-path=[^,]*' iRingo.WeatherKit.fixed.plugin
