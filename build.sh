#!/usr/bin/env bash
# 编译 Java 源码到 web/WEB-INF/classes
# 用法：bash build.sh
set -u
cd "$(dirname "$0")" || exit 1

TOMCAT="${TOMCAT_HOME:-/d/apache-tomcat-9.0.121}"
SERVLET="$TOMCAT/lib/servlet-api.jar"
MYSQL="web/WEB-INF/lib/mysql-connector-j-8.0.33.jar"
OUT="web/WEB-INF/classes"

if [ ! -f "$SERVLET" ]; then
  echo "找不到 servlet-api.jar，请确认 Tomcat 路径：$TOMCAT"
  exit 1
fi
if [ ! -f "$MYSQL" ]; then
  echo "找不到 MySQL 驱动：$MYSQL"
  exit 1
fi

rm -rf "$OUT/com"
mkdir -p "$OUT"

SRC=$(find src -name "*.java")
echo "编译 $(echo "$SRC" | wc -l) 个 Java 文件…"
javac -encoding UTF-8 -source 1.8 -target 1.8 \
      -cp "$SERVLET;$MYSQL" \
      -d "$OUT" $SRC 2>&1 | grep -v "bootstrap class path\|warnings\?$"

if [ -d "$OUT/com/pdl" ]; then
  echo "编译完成 -> $OUT/com/pdl"
  find "$OUT/com" -name "*.class" | wc -l | xargs echo "class 文件数："
else
  echo "编译失败（没有生成 class）"
  exit 1
fi