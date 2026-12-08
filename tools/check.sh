#!/usr/bin/env bash
# 全站冒烟测试：逐个请求页面，检查 HTTP 状态 + 有没有 JSP 异常
set -u
BASE="${1:-http://127.0.0.1:8080/pdl}"
CK="/tmp/pdl-cookie.txt"
rm -f "$CK"
PASS=0; FAIL=0

check() {
  local name="$1" url="$2" extra="${3:-}"
  local body status
  body=$(curl -s -m 20 -w "\n__STATUS__%{http_code}" $extra "$url")
  status=$(printf '%s' "$body" | grep -o '__STATUS__[0-9]*' | tail -1 | sed 's/__STATUS__//')
  local err=""
  printf '%s' "$body" | grep -qi "org.apache.jasper\|java.lang.\|SQLException\|javax.servlet.ServletException" && err=" [JSP异常]"
  if [ "$status" = "200" ] && [ -z "$err" ]; then
    echo "  ✓ $name  ($status)"
    PASS=$((PASS+1))
  else
    echo "  ✗ $name  (HTTP $status$err)  $url"
    FAIL=$((FAIL+1))
  fi
}

echo "== 前台 =="
check "首页"            "$BASE/index.jsp"
check "分类列表"        "$BASE/category.jsp?cat=plush"
check "搜索"            "$BASE/category.jsp?kw=%E8%83%96"
check "排序"            "$BASE/category.jsp?sort=sales"
check "商品详情"        "$BASE/detail.jsp?id=7"
check "购物车"          "$BASE/cart.jsp"
check "加入购物车"      "$BASE/cart.jsp?action=add&id=7&qty=1" "-L"
check "订单成功页"      "$BASE/order_ok.jsp?no=TEST123"

echo "== 作业1 =="
check "图形-直角三角"   "$BASE/lab/shapes.jsp?type=rt&rows=6"
check "图形-等边三角"   "$BASE/lab/shapes.jsp?type=eq&rows=6"
check "图形-矩形"       "$BASE/lab/shapes.jsp?type=rect&rows=5"
check "图形-平行四边形" "$BASE/lab/shapes.jsp?type=para&rows=5"
check "图形-菱形"       "$BASE/lab/shapes.jsp?type=dia&rows=7"
check "图形-漏斗形"     "$BASE/lab/shapes.jsp?type=funnel&rows=6"
check "个人主页 index"  "$BASE/profile/index.jsp"
check "个人主页 default" "$BASE/profile/default.jsp"
check "个人主页 main"   "$BASE/profile/main.jsp"

echo "== 后台（未登录应 302）=="
CODE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE/admin/index.jsp")
if [ "$CODE" = "302" ]; then echo "  ✓ 未登录拦截 (302)"; PASS=$((PASS+1)); else echo "  ✗ 未登录拦截 (HTTP $CODE)"; FAIL=$((FAIL+1)); fi

check "登录页" "$BASE/admin/login.jsp"

echo "== 后台（登录后）=="
curl -s -c "$CK" -o /dev/null -d "username=admin&password=123456" "$BASE/admin/do_login.jsp"
check "后台首页"   "$BASE/admin/index.jsp" "-b $CK"
check "商品表单"   "$BASE/admin/product_form.jsp" "-b $CK"
check "编辑商品"   "$BASE/admin/product_form.jsp?id=1" "-b $CK"
check "库存管理"   "$BASE/admin/stock.jsp" "-b $CK"
check "订单管理"   "$BASE/admin/orders.jsp" "-b $CK"

echo
echo "结果：通过 $PASS 项，失败 $FAIL 项"
[ "$FAIL" -eq 0 ]