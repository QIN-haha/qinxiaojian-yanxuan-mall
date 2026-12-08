#!/usr/bin/env bash
# 部署到本机 Tomcat（默认 context = /pdl）
# 用法：bash deploy.sh [contextName]
set -u
cd "$(dirname "$0")" || exit 1

CAT="${TOMCAT_HOME:-/d/apache-tomcat-9.0.121}"
APP="${1:-pdl}"
DEST="$CAT/webapps/$APP"

if [ ! -d "$CAT/webapps" ]; then
  echo "找不到 Tomcat：$CAT"
  exit 1
fi

bash build.sh || exit 1

# 删除旧目录：Tomcat 运行时可能删不掉（Windows 文件占用），
# 这时退化为“热同步”（cp -r web/. 目标/），绝不能 cp -r web 目标（会变成 目标/web 嵌套）
if rm -rf "$DEST" 2>/dev/null && [ ! -d "$DEST" ]; then
  cp -r web "$DEST"
  echo "已全量部署到 $DEST"
else
  mkdir -p "$DEST"
  cp -r web/. "$DEST"/
  echo "Tomcat 正在运行，已热同步到 $DEST（旧文件保留）"
fi
echo "访问：http://127.0.0.1:8080/$APP/"