<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="java.util.*, java.math.BigDecimal, java.net.URLEncoder, com.pdl.vo.*, com.pdl.dao.*, com.pdl.util.*" %>
<%--
  作业4 核心：库存出入库
  表单提交 -> ProductDao.changeStock(id, delta, operator, remark)
  delta 正数 = 入库，负数 = 出库；DAO 内部用事务改 product.stock 并写 stock_log 流水
  操作人取当前登录管理员（session 里的 adminUser）
--%>
<%
    request.setCharacterEncoding("UTF-8");

    Map adminUser = (Map) session.getAttribute("adminUser");
    if (adminUser == null) {
        response.sendRedirect("login.jsp?need=1");
        return;
    }
    String adminAccount = adminUser.get("username") == null ? "admin" : String.valueOf(adminUser.get("username"));
    String adminName = adminUser.get("realName") == null ? adminAccount : String.valueOf(adminUser.get("realName"));

    ProductDao productDao = new ProductDao();

    /* ---------- 1. 处理出入库提交 ---------- */
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        int pid = Web.toInt(request.getParameter("productId"), 0);
        String type = request.getParameter("type");
        int qty = Web.toInt(request.getParameter("qty"), 0);
        String remark = request.getParameter("remark");
        remark = remark == null ? "" : remark.trim();

        if (pid <= 0) {
            response.sendRedirect("stock.jsp?err=product");
            return;
        }
        if (qty <= 0) {
            response.sendRedirect("stock.jsp?productId=" + pid + "&err=qty");
            return;
        }
        if (!"in".equals(type) && !"out".equals(type)) {
            type = "in";
        }
        if (remark.isEmpty()) {
            remark = "in".equals(type) ? "采购入库" : "销售出库";
        }

        int delta = "in".equals(type) ? qty : -qty;
        int after = productDao.changeStock(pid, delta, adminAccount, remark);

        if (after < 0) {
            // 出库数量超过现有库存，或商品不存在（DAO 返回 -1）
            response.sendRedirect("stock.jsp?productId=" + pid + "&err=stock");
            return;
        }

        Product changed = productDao.findById(pid);
        String pname = changed == null ? ("#" + pid) : changed.getName();
        String info = pname + " " + ("in".equals(type) ? "入库 " : "出库 ") + qty + " 件，当前库存 " + after + " 件";
        response.sendRedirect("stock.jsp?productId=" + pid + "&msg=stock&info=" + URLEncoder.encode(info, "UTF-8"));
        return;
    }

    /* ---------- 2. 页面数据 ---------- */
    String msg = request.getParameter("msg");
    String err = request.getParameter("err");

    int selId = Web.toInt(request.getParameter("productId"), 0);
    List<Product> allProducts = productDao.query(null, null, null, "id ASC", 0, 300);

    Product selected = selId > 0 ? productDao.findById(selId) : null;
    if (selected == null && !allProducts.isEmpty()) {
        selected = allProducts.get(0);
        selId = selected.getId();
    }

    List<Map<String, Object>> logs = productDao.stockLogs(30);

    int lowStock = 0;
    for (Product p : allProducts) {
        if (p.getStock() < 10) {
            lowStock++;
        }
    }

    /* ---------- 交给 EL / JSTL：scriptlet 只负责「查数据 + setAttribute」 ---------- */
    request.setAttribute("adminAccount", adminAccount);
    request.setAttribute("adminName", adminName);
    request.setAttribute("allProducts", allProducts);
    request.setAttribute("selected", selected);
    request.setAttribute("selId", Integer.valueOf(selId));
    request.setAttribute("logs", logs);
    request.setAttribute("lowStock", Integer.valueOf(lowStock));
    request.setAttribute("categories", Web.CATEGORIES);
    request.setAttribute("msg", msg);
    request.setAttribute("err", err);
%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>秦小建严选 · 库存出入库</title>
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
      <a href="${ctx}/admin/stock.jsp" class="on"><span>📦</span>库存出入库</a>
      <a href="${ctx}/admin/orders.jsp"><span>🧾</span>订单管理</a>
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
        <h1>库存出入库</h1>
        <p>作业4：入库 / 出库会真实修改 product.stock，并写进 stock_log 流水表（事务保证一致）</p>
      </div>
      <div class="main__user">
        <span class="pill pill--on">👤 <c:out value="${adminName}"/></span>
        <a class="btn btn--sm btn--ghost" href="${ctx}/admin/index.jsp">商品列表</a>
      </div>
    </div>

    <c:if test="${msg == 'stock'}">
      <div class="alert alert--ok"><b>操作成功</b>：<c:out value="${param.info}"/>，已记录库存流水。</div>
    </c:if>
    <c:choose>
      <c:when test="${err == 'qty'}">
      <div class="alert alert--err"><b>数量不正确</b>：出入库数量必须大于 0。</div>
      </c:when>
      <c:when test="${err == 'stock'}">
      <div class="alert alert--err"><b>出库失败</b>：出库数量不能超过当前库存（或商品已不存在）。</div>
      </c:when>
      <c:when test="${err == 'product'}">
      <div class="alert alert--err"><b>请选择商品</b>：出入库必须先指定商品。</div>
      </c:when>
    </c:choose>

    <c:if test="${lowStock > 0}">
      <div class="alert alert--warn"><b>库存提醒</b>：有 <b>${lowStock}</b> 件商品库存低于 10 件，记得及时补货。</div>
    </c:if>

    <!-- 当前商品概览 -->
    <c:if test="${not empty selected}">
      <div class="stat-grid fade-up">
        <div class="stat">
          <span>当前库存</span>
          <b>${selected.stock}</b>
          <i>件 · <c:out value="${selected.name}"/></i>
        </div>
        <div class="stat stat--green">
          <span>累计销量</span>
          <b>${selected.sales}</b>
          <i>件</i>
        </div>
        <div class="stat">
          <span>售价</span>
          <b>¥${selected.price}</b>
          <i><c:out value="${empty categories[selected.category] ? '全部商品' : categories[selected.category]}"/></i>
        </div>
        <div class="stat stat--green">
          <span>库存状态</span>
          <b style="font-size:24px"><c:choose><c:when test="${selected.stock <= 0}">缺货</c:when><c:when test="${selected.stock < 10}">偏低</c:when><c:otherwise>充足</c:otherwise></c:choose></b>
          <i>#${selected.id} · 销量 ${selected.sales}</i>
        </div>
      </div>
    </c:if>

    <!-- 出入库操作 -->
    <div class="panel fade-up d1">
      <div class="panel__head">
        <h2>入库 / 出库操作</h2>
        <span class="muted small">入库 = 增加库存，出库 = 减少库存</span>
      </div>
      <div class="panel__body">
        <form class="stock-form" method="post" action="stock.jsp" data-guard>
          <div class="field">
            <label for="productId">选择商品 <i>*</i></label>
            <select id="productId" name="productId" required>
              <option value="">请选择商品…</option>
              <c:forEach items="${allProducts}" var="p">
                <option value="${p.id}" <c:if test="${p.id == selId}">selected</c:if>><c:out value="${p.name}"/>（库存 ${p.stock}）</option>
              </c:forEach>
            </select>
          </div>
          <div class="field">
            <label for="type">出入库类型 <i>*</i></label>
            <select id="type" name="type">
              <option value="in">入库（补货，库存 +）</option>
              <option value="out">出库（报废 / 调拨，库存 −）</option>
            </select>
          </div>
          <div class="field">
            <label for="qty">数量 <i>*</i></label>
            <input type="number" id="qty" name="qty" value="10" min="1" step="1" required>
          </div>
          <button type="submit" class="btn btn--primary">确认操作</button>
          <div class="field" style="grid-column:1 / -1">
            <label for="remark">备注</label>
            <input type="text" id="remark" name="remark" maxlength="200" placeholder="例如：双十一补货 / 破损报废 / 门店调拨">
          </div>
        </form>
      </div>
    </div>

    <!-- 库存流水 -->
    <div class="panel fade-up d2">
      <div class="panel__head">
        <h2>库存流水 <span class="muted small">最近 30 条 · stock_log</span></h2>
        <div class="toolbar">
          <span class="pill pill--in">入库</span>
          <span class="pill pill--out">出库</span>
        </div>
      </div>
      <div class="panel__body panel__body--flush">
        <c:choose>
          <c:when test="${empty logs}">
          <div class="empty">
            <div class="empty__ico">📦</div>
            <h3>还没有库存流水</h3>
            <p>在上面做一次入库或出库，这里就会出现记录。</p>
          </div>
          </c:when>
          <c:otherwise>
          <p class="table-hint">表格可左右滑动，查看完整字段</p>
          <table class="table">
            <thead>
              <tr>
                <th>时间</th>
                <th>商品</th>
                <th>类型</th>
                <th>数量</th>
                <th>变动前</th>
                <th>变动后</th>
                <th>操作人</th>
                <th>备注</th>
              </tr>
            </thead>
            <tbody>
            <c:forEach items="${logs}" var="log">
              <tr>
                <td class="num"><c:out value="${log.createdAt}"/></td>
                <td><b><c:out value="${log.productName}"/></b></td>
                <td>
                  <c:choose>
                    <c:when test="${log.type == 'in'}">
                    <span class="pill pill--in">入库</span>
                    </c:when>
                    <c:otherwise>
                    <span class="pill pill--out">出库</span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td class="num" style="font-weight:800;color:${log.type == 'in' ? '#1f5f46' : '#d94c3d'}">${log.type == 'in' ? '+' : '−'}${log.changeQty}</td>
                <td class="num muted">${log.beforeQty}</td>
                <td class="num"><b>${log.afterQty}</b></td>
                <td><c:out value="${log.operator}"/></td>
                <td class="muted"><c:out value="${log.remark}"/></td>
              </tr>
            </c:forEach>
            </tbody>
          </table>
          </c:otherwise>
        </c:choose>
      </div>
    </div>
  </main>
</div>

<script src="${ctx}/js/app.js"></script>
</body>
</html>
