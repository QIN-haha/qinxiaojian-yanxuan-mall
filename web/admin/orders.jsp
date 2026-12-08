<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page import="java.util.*, java.math.BigDecimal, com.pdl.vo.*, com.pdl.dao.*, com.pdl.util.*" %>
<%--
  作业3：订单管理
  列表：订单号 / 收货人 / 电话 / 金额 / 状态 / 下单时间 + 操作
  明细：?id= 显示该订单的 order_item 明细
  改状态：待发货 -> 已发货 -> 已完成（UPDATE orders.status）
--%>
<%
    Map adminUser = (Map) session.getAttribute("adminUser");
    if (adminUser == null) {
        response.sendRedirect("login.jsp?need=1");
        return;
    }
    String adminAccount = adminUser.get("username") == null ? "" : String.valueOf(adminUser.get("username"));
    String adminName = adminUser.get("realName") == null ? adminAccount : String.valueOf(adminUser.get("realName"));

    OrderDao orderDao = new OrderDao();

    /* ---------- 1. 修改订单状态 ---------- */
    String action = request.getParameter("action");
    if ("status".equals(action)) {
        int oid = Web.toInt(request.getParameter("id"), 0);
        String to = request.getParameter("to");
        String target = null;
        if ("wait".equals(to)) {
            target = "待发货";
        } else if ("shipped".equals(to)) {
            target = "已发货";
        } else if ("done".equals(to)) {
            target = "已完成";
        }
        boolean ok = oid > 0 && target != null && orderDao.updateStatus(oid, target);
        String back = oid > 0 ? "&id=" + oid : "";
        response.sendRedirect("orders.jsp?msg=" + (ok ? "status" : "err") + back);
        return;
    }

    String msg = request.getParameter("msg");
    String err = request.getParameter("err");

    /* ---------- 2. 列表（分页） ---------- */
    int pageNo = Web.toInt(request.getParameter("p"), 1);
    if (pageNo < 1) {
        pageNo = 1;
    }
    int pageSize = 10;
    int total = orderDao.count();
    int totalPages = total == 0 ? 1 : (total + pageSize - 1) / pageSize;
    if (pageNo > totalPages) {
        pageNo = totalPages;
    }
    List<Order> orders = orderDao.query((pageNo - 1) * pageSize, pageSize);
    Map<Integer, List<OrderItem>> itemMap = orderDao.itemsByOrders(orders);

    /* ---------- 3. 单个订单明细 ---------- */
    int viewId = Web.toInt(request.getParameter("id"), 0);
    Order viewOrder = viewId > 0 ? orderDao.findById(viewId) : null;

    /* ---------- 4. 状态统计 ---------- */
    List<Order> allOrders = orderDao.query(0, 500);
    int waitCount = 0;
    int shippedCount = 0;
    int doneCount = 0;
    BigDecimal orderAmount = BigDecimal.ZERO;
    for (Order o : allOrders) {
        String st = o.getStatus() == null ? "" : o.getStatus();
        if ("待发货".equals(st)) {
            waitCount++;
        } else if ("已发货".equals(st)) {
            shippedCount++;
        } else if ("已完成".equals(st)) {
            doneCount++;
        }
        if (o.getTotal() != null) {
            orderAmount = orderAmount.add(o.getTotal());
        }
    }

    /* ---------- 交给 EL / JSTL：scriptlet 只负责「查数据 + setAttribute」 ---------- */
    request.setAttribute("adminAccount", adminAccount);
    request.setAttribute("adminName", adminName);
    request.setAttribute("total", Integer.valueOf(total));
    request.setAttribute("totalPages", Integer.valueOf(totalPages));
    request.setAttribute("pageNo", Integer.valueOf(pageNo));
    request.setAttribute("orders", orders);
    request.setAttribute("itemMap", itemMap);
    request.setAttribute("viewOrder", viewOrder);
    request.setAttribute("waitCount", Integer.valueOf(waitCount));
    request.setAttribute("shippedCount", Integer.valueOf(shippedCount));
    request.setAttribute("doneCount", Integer.valueOf(doneCount));
    request.setAttribute("orderAmountText", Web.money(orderAmount));
    request.setAttribute("msg", msg);
    request.setAttribute("err", err);
%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>秦小建严选 · 订单管理</title>
  <link rel="stylesheet" href="${ctx}/css/main.css">
</head>
<body class="admin">

<div class="admin-shell">
  <aside class="side">
    <a class="side__logo" href="${ctx}/admin/index.jsp">
      <span class="logo__mark">
        <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
          <circle cx="12" cy="9" r="5.2" fill="#fff"/>
          <circle cx="9.8" cy="8.4" r=".95" fill="#E0521A"/>
          <circle cx="14.2" cy="8.4" r=".95" fill="#E0521A"/>
          <path d="M10.6 10.9c.5.7 2.3.7 2.8 0" stroke="#E0521A" stroke-width=".9" stroke-linecap="round"/>
          <path d="M6.6 21c.3-3.1 2.6-5 5.4-5s5.1 1.9 5.4 5z" fill="#fff" opacity=".9"/>
        </svg>
      </span>
      <span><b>秦小建严选</b><span>QIN ADMIN</span></span>
    </a>

    <nav class="side__nav">
      <a href="${ctx}/admin/index.jsp"><span>📊</span>数据概览</a>
      <a href="${ctx}/admin/product_form.jsp"><span>➕</span>新增商品</a>
      <a href="${ctx}/admin/stock.jsp"><span>📦</span>库存出入库</a>
      <a href="${ctx}/admin/orders.jsp" class="on"><span>🧾</span>订单管理</a>
      <a href="${ctx}/index.jsp"><span>🏬</span>返回前台</a>
    </nav>

    <div class="side__foot">
      <div><c:out value="${adminName}"/> · <c:out value="${adminAccount}"/></div>
      <div>JavaWeb 作业3 / 作业4</div>
    </div>
  </aside>

  <main class="main">
    <div class="main__head">
      <div>
        <h1>订单管理</h1>
        <p>订单主表 orders + 明细表 order_item，状态流转：待发货 → 已发货 → 已完成</p>
      </div>
      <div class="main__user">
        <span class="pill pill--on">👤 <c:out value="${adminName}"/></span>
        <a class="btn btn--sm btn--ghost" href="${ctx}/admin/index.jsp">返回首页</a>
      </div>
    </div>

    <c:choose>
      <c:when test="${msg == 'status'}">
      <div class="alert alert--ok"><b>状态已更新</b>：订单状态已写回 MySQL 的 orders 表。</div>
      </c:when>
      <c:when test="${msg == 'err'}">
      <div class="alert alert--err"><b>更新失败</b>：订单不存在或状态不合法。</div>
      </c:when>
    </c:choose>
    <c:if test="${err == 'err'}">
      <div class="alert alert--err"><b>操作失败</b>：请返回订单列表重试。</div>
    </c:if>

    <!-- 状态统计 -->
    <div class="stat-grid fade-up">
      <div class="stat">
        <span>订单总数</span>
        <b>${total}</b>
        <i>累计金额 ¥${orderAmountText}</i>
      </div>
      <div class="stat">
        <span>待发货</span>
        <b>${waitCount}</b>
        <i>需要尽快处理</i>
      </div>
      <div class="stat stat--green">
        <span>已发货</span>
        <b>${shippedCount}</b>
        <i>在途运输中</i>
      </div>
      <div class="stat stat--green">
        <span>已完成</span>
        <b>${doneCount}</b>
        <i>交易完成</i>
      </div>
    </div>

    <!-- 订单明细（?id=） -->
    <c:if test="${not empty viewOrder}">
      <div class="panel fade-up d1">
        <div class="panel__head">
          <h2>订单明细 <span class="muted small"><c:out value="${viewOrder.orderNo}"/></span></h2>
          <div class="toolbar">
            <c:if test="${viewOrder.status == '待发货'}">
              <a class="btn btn--sm btn--primary" href="orders.jsp?action=status&amp;id=${viewOrder.id}&amp;to=shipped" data-confirm="确认把这笔订单标记为「已发货」？">标记已发货</a>
            </c:if>
            <c:if test="${viewOrder.status == '已发货'}">
              <a class="btn btn--sm btn--green" href="orders.jsp?action=status&amp;id=${viewOrder.id}&amp;to=done" data-confirm="确认把订单标记为「已完成」？">标记已完成</a>
            </c:if>
            <a class="btn btn--sm btn--ghost" href="${ctx}/admin/orders.jsp">← 返回列表</a>
          </div>
        </div>
        <div class="panel__body">
          <div class="form-grid">
            <div class="field">
              <label>收货人</label>
              <input type="text" value="<c:out value="${viewOrder.receiver}"/>" disabled>
            </div>
            <div class="field">
              <label>联系电话</label>
              <input type="text" value="<c:out value="${viewOrder.phone}"/>" disabled>
            </div>
            <div class="field field--full">
              <label>收货地址</label>
              <input type="text" value="<c:out value="${viewOrder.address}"/>" disabled>
            </div>
            <div class="field">
              <label>订单金额</label>
              <input type="text" value="¥${viewOrder.total}" disabled>
            </div>
            <div class="field">
              <label>下单时间</label>
              <input type="text" value="<c:out value="${viewOrder.createdAt}"/>" disabled>
            </div>
            <div class="field">
              <label>订单状态</label>
              <input type="text" value="<c:out value="${viewOrder.status}"/>" disabled>
            </div>
            <div class="field">
              <label>买家备注</label>
              <input type="text" value="<c:out value="${empty viewOrder.remark ? '（无）' : viewOrder.remark}"/>" disabled>
            </div>
          </div>

          <table class="table">
            <thead>
              <tr>
                <th>商品</th>
                <th>单价</th>
                <th>数量</th>
                <th>小计</th>
              </tr>
            </thead>
            <tbody>
              <c:forEach items="${viewOrder.items}" var="it">
              <tr>
                <td>
                  <div class="table__goods">
                    <img src="${ctx}/images/products/<c:out value="${empty it.image ? 'p01-dapang.svg' : it.image}"/>" alt="<c:out value="${it.productName}"/>" onerror="this.style.visibility='hidden'">
                    <div>
                      <b><c:out value="${it.productName}"/></b>
                      <span>商品 #${it.productId}</span>
                    </div>
                  </div>
                </td>
                <td class="num">¥${it.price}</td>
                <td class="num">×${it.qty}</td>
                <td class="num">¥${it.subtotal}</td>
              </tr>
              </c:forEach>
              <tr>
                <td colspan="3" style="text-align:right;font-weight:800">订单合计</td>
                <td class="num" style="font-weight:900;color:var(--orange-deep)">¥${viewOrder.total}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </c:if>

    <!-- 订单列表 -->
    <div class="panel fade-up ${not empty viewOrder ? 'd2' : 'd1'}">
      <div class="panel__head">
        <h2>全部订单 <span class="muted small">共 ${total} 单</span></h2>
        <div class="toolbar">
          <a class="btn btn--sm btn--ghost" href="${ctx}/admin/index.jsp">数据概览</a>
        </div>
      </div>
      <div class="panel__body panel__body--flush">
        <c:choose>
          <c:when test="${empty orders}">
          <div class="empty">
            <div class="empty__ico">🧾</div>
            <h3>还没有订单</h3>
            <p>去前台商城下一单，订单就会出现在这里。</p>
          </div>
          </c:when>
          <c:otherwise>
          <p class="table-hint">表格可左右滑动，查看完整字段</p>
          <table class="table">
            <thead>
              <tr>
                <th>订单号</th>
                <th>收货人</th>
                <th>电话</th>
                <th>金额</th>
                <th>状态</th>
                <th>下单时间</th>
                <th>操作</th>
              </tr>
            </thead>
            <tbody>
            <c:forEach items="${orders}" var="o">
            <c:set var="its" value="${itemMap[o.id]}"/>
            <c:set var="pieces" value="${0}"/>
            <c:forEach items="${its}" var="it"><c:set var="pieces" value="${pieces + it.qty}"/></c:forEach>
              <tr>
                <td>
                  <a href="orders.jsp?id=${o.id}"><b><c:out value="${o.orderNo}"/></b></a>
                  <span class="muted small" style="display:block">#${o.id} · ${fn:length(its)} 种 / ${pieces} 件</span>
                </td>
                <td><c:out value="${o.receiver}"/></td>
                <td class="num"><c:out value="${o.phone}"/></td>
                <td class="num">¥${o.total}</td>
                <td>
                  <c:choose>
                    <c:when test="${o.status == '待发货'}">
                    <span class="pill pill--low">⏳<c:out value="${o.status}"/></span>
                    </c:when>
                    <c:when test="${o.status == '已发货'}">
                    <span class="pill pill--on">🚚<c:out value="${o.status}"/></span>
                    </c:when>
                    <c:otherwise>
                    <span class="pill pill--off">✅<c:out value="${o.status}"/></span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td class="num"><c:out value="${o.createdAt}"/></td>
                <td>
                  <div class="ops">
                    <a class="btn btn--sm btn--ghost" href="orders.jsp?id=${o.id}">明细</a>
                    <c:if test="${o.status == '待发货'}">
                      <a class="btn btn--sm btn--primary" href="orders.jsp?action=status&amp;id=${o.id}&amp;to=shipped"
                         data-confirm="确认把这笔订单标记为「已发货」？">发货</a>
                    </c:if>
                    <c:if test="${o.status == '已发货'}">
                      <a class="btn btn--sm btn--green" href="orders.jsp?action=status&amp;id=${o.id}&amp;to=done"
                         data-confirm="确认把订单标记为「已完成」？">完成</a>
                    </c:if>
                  </div>
                </td>
              </tr>
            </c:forEach>
            </tbody>
          </table>

          <c:if test="${totalPages > 1}">
            <div class="pager">
              <c:choose>
                <c:when test="${pageNo > 1}">
                <a href="orders.jsp?p=${pageNo - 1}">上一页</a>
                </c:when>
                <c:otherwise>
                <span class="dis">上一页</span>
                </c:otherwise>
              </c:choose>
              <c:forEach begin="1" end="${totalPages}" var="i">
                <c:choose>
                  <c:when test="${i == pageNo}">
                  <span class="on">${i}</span>
                  </c:when>
                  <c:otherwise>
                  <a href="orders.jsp?p=${i}">${i}</a>
                  </c:otherwise>
                </c:choose>
              </c:forEach>
              <c:choose>
                <c:when test="${pageNo < totalPages}">
                <a href="orders.jsp?p=${pageNo + 1}">下一页</a>
                </c:when>
                <c:otherwise>
                <span class="dis">下一页</span>
                </c:otherwise>
              </c:choose>
            </div>
          </c:if>
          </c:otherwise>
        </c:choose>
      </div>
    </div>
  </main>
</div>

<script src="${ctx}/js/app.js"></script>
</body>
</html>
