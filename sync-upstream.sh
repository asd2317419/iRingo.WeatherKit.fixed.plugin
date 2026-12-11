#!/usr/bin/env bash
# 从上游 gist 同步最新脚本，并把 script-path 重新指向本仓库
set -euo pipefail
cd "$(dirname "$0")"

GIST_ID="76ca26e563dfcfc821e48b61f952ca0f"
UPSTREAM_RAW_PREFIX="https://gist.githubusercontent.com/guoziqiang233-byte/${GIST_ID}/raw/"
SELF_PREFIX="https://raw.githubusercontent.com/asd2317419/iRingo.WeatherKit.fixed.plugin/main/"

echo ">> 获取上游文件列表..."
curl -sL "https://api.github.com/gists/${GIST_ID}" -o /tmp/gist_meta.json
FILES=$(python3 -c "import json;print(' '.join(json.load(open('/tmp/gist_meta.json'))['files']))")
echo "   上游文件: ${FILES}"

for f in ${FILES}; do
  echo ">> 下载 ${f}"
  curl -fsSL "https://gist.githubusercontent.com/guoziqiang233-byte/${GIST_ID}/raw/${f}" -o "${f}.new"
  mv "${f}.new" "${f}"
done

echo ">> 重写 script-path 指向本仓库"
python3 - <<PY
import pathlib, re
p = pathlib.Path("iRingo.WeatherKit.fixed.plugin")
s = p.read_text(encoding="utf-8")
s2 = re.sub(r"https://gist\.githubusercontent\.com/guoziqiang233-byte/${GIST_ID}/raw/", "${SELF_PREFIX}", s)
p.write_text(s2, encoding="utf-8")
print("   plugin 中残留 gist 链接:", s2.count("gist.githubusercontent.com"))
# 顺手把 #!author 追加一行来源说明（若还没有）
PY

echo
echo "---- git diff 摘要（请人工 review）----"
git --no-pager diff --stat
echo
echo "确认无误后执行："
echo "  git add -A && git commit -m 'sync: upstream \$(date +%F)' && git push"
