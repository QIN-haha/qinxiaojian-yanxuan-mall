<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="java.util.*, java.math.BigDecimal, com.pdl.vo.*, com.pdl.dao.*, com.pdl.util.*" %>
<%--
  秦小建严选 · 下单成功
  参数：no（订单号）
  金额/收货人从 session 里 cart.jsp 下单时留下的快照读取（OrderDao 没有按订单号查询的接口）。
  参数缺失 or 订单号对不上时给友好提示，不报错。
  scriptlet 只负责取 session 快照 + 放作用域，输出一律走 EL。
--%>
<%
    String no = request.getParameter("no");
    no = (no == null) ? "" : no.trim();
    if (no.length() > 40) {
        no = no.substring(0, 40);   // 防止超长参数把页面撑坏
    }

    String lastNo = (String) session.getAttribute("pdl_last_no");
    Object totalObj = session.getAttribute("pdl_last_total");
    BigDecimal lastTotal = (totalObj instanceof BigDecimal) ? (BigDecimal) totalObj : null;
    String lastReceiver = (String) session.getAttribute("pdl_last_receiver");
    String lastKind = (String) session.getAttribute("pdl_last_kind");
    String lastQty = (String) session.getAttribute("pdl_last_qty");

    boolean matched = !no.isEmpty() && lastNo != null && lastNo.equals(no);

    request.setAttribute("no", no);
    request.setAttribute("matched", Boolean.valueOf(matched));
    request.setAttribute("lastTotal", (matched && lastTotal != null) ? Web.money(lastTotal) : null);
    request.setAttribute("lastReceiver", lastReceiver);
    request.setAttribute("lastKind", lastKind);
    request.setAttribute("lastQty", lastQty);
%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>下单成功 · 秦小建严选</title>
  <link rel="icon" type="image/svg+xml" href="${ctx}/images/favicon.svg">
  <link rel="stylesheet" href="${ctx}/css/main.css">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp"/>

<main class="container">
  <nav class="crumb">
    <a href="${ctx}/index.jsp">首页</a><span>/</span>
    <a href="${ctx}/cart.jsp">购物车</a><span>/</span>下单成功
  </nav>

  <c:choose>
  <c:when test="${empty no}">
    <%-- ---------- 边界：没有订单号（直接打开本页） ---------- --%>
    <div class="empty">
      <div class="empty__ico">🧾</div>
      <h3>没有找到这张订单</h3>
      <p>
        链接好像不完整，订单号没带过来。<br>
        如果你刚下过单，订单号就在提交订单之后的那个页面上；也可以拿着订单号找客服核对。
      </p>
      <a class="btn btn--primary" href="${ctx}/index.jsp">回首页</a>
      <a class="btn btn--ghost" href="${ctx}/cart.jsp">看看购物车</a>
    </div>
  </c:when>
  <c:otherwise>
    <%-- ---------- 正常：下单成功 ---------- --%>
    <div class="panel" style="max-width:760px;margin:12px auto 40px">
      <div class="panel__body" style="padding:46px 30px 40px;text-align:center">
        <div style="font-size:62px;line-height:1">🎉</div>
        <h1 style="font-size:28px;font-weight:900;letter-spacing:-.5px;margin:16px 0 8px">下单成功，三胖正在打包</h1>
        <p class="muted" style="margin:0 auto 26px;max-width:500px">
          我们收到你的订单了。24 小时内发出，河南省内一般次日到；
          快递小哥会给你打电话，别把手机关静音。
        </p>

        <div style="max-width:460px;margin:0 auto;text-align:left">
          <div class="summary__row">
            <span>订单号</span>
            <b style="font-family:ui-monospace,Consolas,monospace;letter-spacing:.5px"><c:out value="${no}"/></b>
          </div>
          <c:if test="${not empty lastTotal}">
          <div class="summary__row">
            <span>应付金额</span>
            <b style="color:#e0521a;font-size:18px">¥${lastTotal}</b>
          </div>
          </c:if>
          <c:if test="${matched and not empty lastQty}">
          <div class="summary__row">
            <span>商品</span>
            <span><c:out value="${lastQty}"/> 件<c:if test="${not empty lastKind}">（<c:out value="${lastKind}"/> 种）</c:if></span>
          </div>
          </c:if>
          <c:if test="${matched and not empty lastReceiver}">
          <div class="summary__row">
            <span>收货人</span>
            <span><c:out value="${lastReceiver}"/></span>
          </div>
          </c:if>
          <div class="summary__row">
            <span>支付方式</span>
            <span>货到付款（当面验货再签收）</span>
          </div>
          <div class="summary__row">
            <span>预计送达</span>
            <span>24 小时内发出</span>
          </div>
        </div>

        <c:if test="${not matched}">
          <div class="alert alert--warn" style="text-align:left;max-width:460px;margin:18px auto 0">
            <span>这笔订单的详细信息没在这台设备上找到。订单号以提交后的页面为准，也可以拿着它找客服核对。</span>
          </div>
        </c:if>

        <div class="hero__actions" style="justify-content:center;margin-top:28px">
          <a class="btn btn--primary" href="${ctx}/category.jsp">继续逛逛</a>
          <a class="btn btn--ghost" href="${ctx}/index.jsp">回首页</a>
          <a class="btn btn--ghost" href="${ctx}/cart.jsp">看看购物车</a>
        </div>

        <p class="small muted" style="margin:26px 0 0">
          不满意就退货：收到货 7 天内，拆了用了也能退。客服电话 0373-8888666。
        </p>
      </div>
    </div>
  </c:otherwise>
  </c:choose>
</main>

<jsp:include page="/WEB-INF/jsp/footer.jsp"/>
</body>
</html>
