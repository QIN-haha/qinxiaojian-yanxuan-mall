#!/usr/bin/env bash
# 检查 JSP 是否还有 scriptlet 输出，以及 EL/JSTL 的使用覆盖
set -u
cd "$(dirname "$0")/.." || exit 1

echo "=== 1. 各 JSP 的 <%= 残留数 ==="
total=0
for f in $(find web -name "*.jsp" | sort); do
  n=$(grep -c '<%=' "$f" 2>/dev/null)
  n=${n:-0}
  if [ "$n" -gt 0 ]; then
    printf '  %-42s %s\n' "$f" "$n"
    total=$((total + n))
  fi
done
echo "  ------------------------------------------"
echo "  合计: $total 处"

echo
echo "=== 2. EL / JSTL 覆盖情况 ==="
el=$(grep -rl '\${' web --include=*.jsp 2>/dev/null | wc -l)
each=$(grep -rl 'c:forEach' web --include=*.jsp 2>/dev/null | wc -l)
tag=$(grep -rl 'jstl/core' web --include=*.jsp 2>/dev/null | wc -l)
alljsp=$(find web -name "*.jsp" | wc -l)
echo "  JSP 总数            : $alljsp"
echo "  用了 \${} 的文件     : $el"
echo "  用了 <c:forEach> 的  : $each"
echo "  声明了 JSTL taglib 的: $tag"

echo
echo "=== 3. 关键页面抽查 ==="
for f in web/index.jsp web/category.jsp web/detail.jsp web/cart.jsp web/admin/index.jsp web/admin/stock.jsp; do
  [ -f "$f" ] || continue
  n=$(grep -c '<%=' "$f" 2>/dev/null); n=${n:-0}
  e=$(grep -c '\${' "$f" 2>/dev/null); e=${e:-0}
  printf '  %-26s scriptlet输出:%-3s EL:%-3s\n' "$(basename "$f")" "$n" "$e"
done

echo
echo "=== 4. JSTL jar ==="
ls -lh web/WEB-INF/lib/jstl-1.2.jar 2>/dev/null || echo "  [缺失] WEB-INF/lib/jstl-1.2.jar"