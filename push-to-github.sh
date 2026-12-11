#!/usr/bin/env bash
# 一键创建远程仓库并推送（需要 GitHub Personal Access Token，含 repo 权限）
#
# 用法：
#   GH_TOKEN=ghp_xxxxx ./push-to-github.sh
#   ./push-to-github.sh ghp_xxxxx
#
# 说明：默认建私有仓库；要公开就加 PUBLIC=1 前缀。
set -euo pipefail
cd "$(dirname "$0")"

GH_USER="asd2317419"
GH_REPO="iRingo.WeatherKit.fixed.plugin"
TOKEN="${1:-${GH_TOKEN:-}}"
PRIVATE="true"
[[ "${PUBLIC:-0}" == "1" ]] && PRIVATE="false"

if [[ -z "$TOKEN" ]]; then
  echo "缺少 token。用法: GH_TOKEN=xxx ./push-to-github.sh 或 ./push-to-github.sh xxx"
  exit 1
fi

echo ">> 校验 token"
LOGIN=$(curl -fsSL -H "Authorization: Bearer ${TOKEN}" -H "Accept: application/vnd.github+json" \
  https://api.github.com/user | python3 -c "import json,sys;print(json.load(sys.stdin).get('login',''))")
if [[ -z "$LOGIN" ]]; then echo "token 无效"; exit 1; fi
echo "   登录身份: ${LOGIN}"
if [[ "$LOGIN" != "$GH_USER" ]]; then
  echo "   警告：登录身份不是 ${GH_USER}，请确认 token 属于正确账号"
fi

echo ">> 创建仓库 ${GH_USER}/${GH_REPO}（已存在则跳过）"
curl -sS -o /tmp/create_repo.json -w '%{http_code}' \
  -X POST -H "Authorization: Bearer ${TOKEN}" -H "Accept: application/vnd.github+json" \
  https://api.github.com/user/repos \
  -d "{\"name\":\"${GH_REPO}\",\"private\":${PRIVATE},\"description\":\"Loon 天气插件 iRingo WeatherKit 自托管版（脚本路径指向本仓库）\"}" > /tmp/create_code.txt
CODE=$(cat /tmp/create_code.txt)
if [[ "$CODE" == "201" ]]; then
  echo "   创建成功"
else
  echo "   返回码 ${CODE}（422 通常是仓库已存在，继续推送）"
  head -c 400 /tmp/create_repo.json; echo
fi

echo ">> 推送 main"
# 临时 remote，避免 token 写进 .git/config
git push "https://${TOKEN}@github.com/${GH_USER}/${GH_REPO}.git" HEAD:refs/heads/main --force

echo
echo "完成。裸 raw 地址："
echo "  https://raw.githubusercontent.com/${GH_USER}/${GH_REPO}/main/iRingo.WeatherKit.fixed.plugin"
echo "Loon 订阅地址同上。"
