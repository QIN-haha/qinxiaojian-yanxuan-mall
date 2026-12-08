<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page import="java.util.*, java.math.BigDecimal, java.net.URLEncoder, com.pdl.vo.*, com.pdl.dao.*, com.pdl.util.*" %>
<%--
  作业3：后台首页 —— 数据概览 + 商品增删改查列表
  数据全部来自 MySQL（ProductDao / OrderDao），对应「查」与「删」的入口
--%>
<%
    Map adminUser = (Map) session.getAttribute("adminUser");
    if (adminUser == null) {
        response.sendRedirect("login.jsp?need=1");
        return;
    }
    String adminAccount = adminUser.get("username") == null ? "" : String.valueOf(adminUser.get("username"));
    String adminName = adminUser.get("realName") == null ? adminAccount : String.valueOf(adminUser.get("realName"));

    /* ---------- 列表查询条件 ---------- */
    String kw = request.getParameter("kw");
    kw = kw == null ? "" : kw.trim();
    String cat = request.getParameter("cat");
    cat = cat == null ? "" : cat.trim();
    int pageNo = Web.toInt(request.getParameter("p"), 1);
    if (pageNo < 1) {
        pageNo = 1;
    }
    int pageSize = 10;

    ProductDao productDao = new ProductDao();
    OrderDao orderDao = new OrderDao();

    String catArg = cat.isEmpty() ? null : cat;
    String kwArg = kw.isEmpty() ? null : kw;

    int total = productDao.count(catArg, kwArg, null);
    int totalPages = total == 0 ? 1 : (total + pageSize - 1) / pageSize;
    if (pageNo > totalPages) {
        pageNo = totalPages;
    }
    int offset = (pageNo - 1) * pageSize;
    List<Product> products = productDao.query(catArg, kwArg, null, "id DESC", offset, pageSize);

    /* ---------- 统计卡片 ---------- */
    int productTotal = productDao.count(null, null, null);
    int onSale = productDao.count(null, null, 1);
    Map<String, Object> stats = orderDao.stats();
    int stockTotal = stats.get("stockTotal") == null ? 0 : ((Integer) stats.get("stockTotal")).intValue();
    int orderCount = stats.get("orderCount") == null ? 0 : ((Integer) stats.get("orderCount")).intValue();
    BigDecimal amount = stats.get("amount") == null ? BigDecimal.ZERO : (BigDecimal) stats.get("amount");
    int todayCount = orderDao.todayCount();
    BigDecimal todayAmount = orderDao.todayAmount();

    String msg = request.getParameter("msg");
    String emsg = request.getParameter("err");

    /* ---------- 交给 EL / JSTL：scriptlet 只负责「查数据 + setAttribute」 ---------- */
    request.setAttribute("adminAccount", adminAccount);
    request.setAttribute("adminName", adminName);
    request.setAttribute("kw", kw);
    request.setAttribute("cat", cat);
    request.setAttribute("kwEnc", URLEncoder.encode(kw, "UTF-8"));
    request.setAttribute("catEnc", URLEncoder.encode(cat, "UTF-8"));
    request.setAttribute("pageNo", Integer.valueOf(pageNo));
    request.setAttribute("totalPages", Integer.valueOf(totalPages));
    request.setAttribute("total", Integer.valueOf(total));
    request.setAttribute("products", products);
    request.setAttribute("productTotal", Integer.valueOf(productTotal));
    request.setAttribute("onSale", Integer.valueOf(onSale));
    request.setAttribute("stockTotal", Integer.valueOf(stockTotal));
    request.setAttribute("orderCount", Integer.valueOf(orderCount));
    request.setAttribute("todayCount", Integer.valueOf(todayCount));
    request.setAttribute("amountText", Web.money(amount));
    request.setAttribute("todayAmountText", Web.money(todayAmount));
    request.setAttribute("categories", Web.CATEGORIES);
    request.setAttribute("msg", msg);
    request.setAttribute("emsg", emsg);
%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>秦小建严选 · 后台首页</title>
  <link rel="stylesheet" href="${ctx}/css/main.css">
</head>
<body class="admin">

<div class="admin-shell">
  <!-- ============ 侧栏 ============ -->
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
      <a href="${ctx}/admin/index.jsp" class="on"><span>📊</span>数据概览</a>
      <a href="${ctx}/admin/product_form.jsp"><span>➕</span>新增商品</a>
      <a href="${ctx}/admin/stock.jsp"><span>📦</span>库存出入库</a>
      <a href="${ctx}/admin/orders.jsp"><span>🧾</span>订单管理</a>
      <a href="${ctx}/index.jsp"><span>🏬</span>返回前台</a>
    </nav>

    <div class="side__foot">
      <div><c:out value="${adminName}"/> · <c:out value="${adminAccount}"/></div>
      <div>JavaWeb 作业3 / 作业4</div>
    </div>
  </aside>

  <!-- ============ 主内容 ============ -->
  <main class="main">
    <div class="main__head">
      <div>
        <h1>后台首页</h1>
        <p>商品概览 · 数据全部实时读取 MySQL 的 product / orders / stock_log 表</p>
      </div>
      <div class="main__user">
        <span class="pill pill--on">👤 <c:out value="${adminName}"/></span>
        <span class="muted">@<c:out value="${adminAccount}"/></span>
        <a class="btn btn--sm btn--ghost" href="${ctx}/admin/logout.jsp">退出登录</a>
      </div>
    </div>

    <c:choose>
      <c:when test="${msg == 'saved'}">
        <div class="alert alert--ok"><b>保存成功</b>：商品信息已写入 MySQL 的 product 表。</div>
      </c:when>
      <c:when test="${msg == 'deleted'}">
        <div class="alert alert--ok"><b>删除成功</b>：商品已出库并从数据库删除，相关的库存流水一并清理。</div>
      </c:when>
      <c:when test="${msg == 'stock'}">
        <div class="alert alert--ok"><b>库存操作成功</b>：<c:out value="${param.info}"/> 已写入 stock_log 库存流水表。</div>
      </c:when>
      <c:when test="${msg == 'status'}">
        <div class="alert alert--ok"><b>订单状态已更新</b>：数据已写回 orders 表。</div>
      </c:when>
    </c:choose>
    <c:choose>
      <c:when test="${emsg == 'notfound'}">
        <div class="alert alert--err"><b>商品不存在</b>：可能已经被其他管理员删除了。</div>
      </c:when>
      <c:when test="${emsg == 'save'}">
        <div class="alert alert--err"><b>保存失败</b>：请检查必填项后重试。</div>
      </c:when>
      <c:when test="${emsg == 'delete'}">
        <div class="alert alert--err"><b>删除失败</b>：商品可能已经不存在。</div>
      </c:when>
    </c:choose>

    <!-- 统计卡片 -->
    <div class="stat-grid fade-up">
      <div class="stat">
        <span>商品总数</span>
        <b>${productTotal}</b>
        <i>在售 ${onSale} 件</i>
      </div>
      <div class="stat stat--green">
        <span>库存总量</span>
        <b>${stockTotal}</b>
        <i>件商品在库</i>
      </div>
      <div class="stat">
        <span>订单总数</span>
        <b>${orderCount}</b>
        <i>今日 +${todayCount} 单</i>
      </div>
      <div class="stat stat--green">
        <span>销售总额</span>
        <b>¥${amountText}</b>
        <i>今日 ¥${todayAmountText}</i>
      </div>
    </div>

    <!-- 分类筛选 -->
    <div class="filter fade-up d1">
      <a class="chip ${empty cat ? 'on' : ''}" href="index.jsp<c:if test="${not empty kw}">?kw=<c:out value="${kwEnc}"/></c:if>">全部商品</a>
      <c:forEach items="${categories}" var="en">
      <a class="chip ${en.key == cat ? 'on' : ''}" href="index.jsp?cat=${en.key}<c:if test="${not empty kw}">&amp;kw=<c:out value="${kwEnc}"/></c:if>">${en.value}</a>
      </c:forEach>
    </div>

    <!-- 商品列表 -->
    <div class="panel fade-up d2">
      <div class="panel__head">
        <h2>商品列表 <span class="muted small">共 ${total} 件</span></h2>
        <div class="toolbar">
          <form class="search" method="get" action="index.jsp">
            <input type="text" name="kw" value="<c:out value="${kw}"/>" placeholder="搜索商品名称 / 卖点">
            <c:if test="${not empty cat}">
              <input type="hidden" name="cat" value="<c:out value="${cat}"/>">
            </c:if>
            <button type="submit" title="搜索">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round">
                <circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/>
              </svg>
            </button>
          </form>
          <a class="btn btn--primary btn--sm" href="product_form.jsp">＋ 新增商品</a>
        </div>
      </div>

      <div class="panel__body panel__body--flush">
        <c:choose>
          <c:when test="${empty products}">
          <div class="empty">
            <div class="empty__ico">📦</div>
            <h3>没有找到商品</h3>
            <p>换个关键词试试，或者直接新增一个商品入库。</p>
            <a class="btn btn--primary" href="product_form.jsp">＋ 新增商品</a>
          </div>
          </c:when>
          <c:otherwise>
          <p class="table-hint">表格可左右滑动，查看完整字段</p>
          <table class="table">
            <thead>
              <tr>
                <th>商品</th>
                <th>分类</th>
                <th>售价</th>
                <th>库存</th>
                <th>销量</th>
                <th>状态</th>
                <th>操作</th>
              </tr>
            </thead>
            <tbody>
            <c:forEach items="${products}" var="p">
              <tr>
                <td>
                  <div class="table__goods">
                    <c:choose>
                      <c:when test="${not empty p.image}">
                      <img src="${ctx}/images/products/<c:out value="${p.image}"/>" alt="<c:out value="${p.name}"/>" onerror="this.style.visibility='hidden'">
                      </c:when>
                      <c:otherwise>
                      <span class="muted small" style="width:42px;text-align:center">无图</span>
                      </c:otherwise>
                    </c:choose>
                    <div>
                      <b><c:out value="${p.name}"/></b>
                      <span>#${p.id} · <c:out value="${fn:substring(p.subtitle, 0, 16)}"/><c:if test="${fn:length(p.subtitle) > 16}">…</c:if></span>
                    </div>
                  </div>
                </td>
                <td><c:out value="${empty categories[p.category] ? '全部商品' : categories[p.category]}"/></td>
                <td class="num">
                  ¥${p.price}
                  <c:if test="${not empty p.originPrice and not empty p.price and p.originPrice > p.price}">
                    <span class="muted small" style="text-decoration:line-through;margin-left:6px">¥${p.originPrice}</span>
                  </c:if>
                </td>
                <td class="num">
                  ${p.stock}
                  <c:choose>
                    <c:when test="${p.stock <= 0}">
                    <span class="pill pill--low">缺货</span>
                    </c:when>
                    <c:when test="${p.stock < 10}">
                    <span class="pill pill--low">偏低</span>
                    </c:when>
                  </c:choose>
                </td>
                <td class="num">${p.sales}</td>
                <td>
                  <c:choose>
                    <c:when test="${p.status == 1}">
                    <span class="pill pill--on">上架中</span>
                    </c:when>
                    <c:otherwise>
                    <span class="pill pill--off">已下架</span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <div class="ops">
                    <a class="btn btn--sm btn--ghost" href="product_form.jsp?id=${p.id}">编辑</a>
                    <a class="btn btn--sm btn--ghost" href="stock.jsp?productId=${p.id}">库存</a>
                    <a class="btn btn--sm btn--danger" href="product_delete.jsp?id=${p.id}"
                       data-confirm="确定删除「<c:out value="${p.name}"/>」吗？删除后商品和它的库存流水都会被清除。">删除</a>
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
                <a href="index.jsp?p=${pageNo - 1}<c:if test="${not empty kw}">&amp;kw=<c:out value="${kwEnc}"/></c:if><c:if test="${not empty cat}">&amp;cat=<c:out value="${catEnc}"/></c:if>">上一页</a>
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
                  <a href="index.jsp?p=${i}<c:if test="${not empty kw}">&amp;kw=<c:out value="${kwEnc}"/></c:if><c:if test="${not empty cat}">&amp;cat=<c:out value="${catEnc}"/></c:if>">${i}</a>
                  </c:otherwise>
                </c:choose>
              </c:forEach>
              <c:choose>
                <c:when test="${pageNo < totalPages}">
                <a href="index.jsp?p=${pageNo + 1}<c:if test="${not empty kw}">&amp;kw=<c:out value="${kwEnc}"/></c:if><c:if test="${not empty cat}">&amp;cat=<c:out value="${catEnc}"/></c:if>">下一页</a>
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
