#!/usr/bin/env bash
# 打包提交用 zip（用 JDK 自带的 jar 工具，不依赖 zip 命令）
set -u
cd "$(dirname "$0")/.." || exit 1

OUT="../秦小建严选-JavaWeb作业.zip"
rm -f "$OUT"

# 只打包提交需要的目录/文件，排除截图、临时帧、Tomcat 部署副本
jar -cfM "$OUT" \
  README.md SPEC.md \
  build.sh deploy.sh \
  sql src web tools 演示视频

echo "打包完成：$OUT"
ls -lh "$OUT"