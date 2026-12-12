<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
  前台公共头部：顶栏公告 + 导航 + 搜索 + 购物车
  用法：页面里先 request.setAttribute("page", "home"); 再 <jsp:include page="/WEB-INF/jsp/header.jsp"/>
  输出全部交给 EL：导航高亮 ${page}、搜索词 <c:out value="${param.kw}"/>、购物车角标 ${sessionScope.cart.qtyCount}
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<link rel="icon" type="image/svg+xml" href="${ctx}/images/favicon.svg">
<div class="topbar" data-product-placeholder="${ctx}/images/products/product-placeholder.svg">
  <div class="container topbar__inner">
    <div class="topbar__note">
      <span class="topbar__mark">Q</span>
      <span><b>不满意就退货</b>　免费修鞋 · 宠物寄存 · 下雨借伞 · 送货上门</span>
    </div>
    <div class="topbar__links">
      <a href="${ctx}/about.jsp" class="${page eq 'about' ? 'is-on' : ''}">个人介绍</a>
      <a href="${ctx}/profile/index.jsp">作业主页</a>
      <a href="${ctx}/lab/shapes.jsp">作业演示</a>
      <a href="${ctx}/admin/login.jsp">商家后台</a>
    </div>
  </div>
</div>

<header class="hd">
  <div class="container hd__inner">
    <a class="logo" href="${ctx}/index.jsp">
      <span class="logo__mark">
        <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
          <circle cx="12" cy="9" r="5.2" fill="#fff"/>
          <circle cx="9.8" cy="8.4" r=".95" fill="#E0521A"/>
          <circle cx="14.2" cy="8.4" r=".95" fill="#E0521A"/>
          <path d="M10.6 10.9c.5.7 2.3.7 2.8 0" stroke="#E0521A" stroke-width=".9" stroke-linecap="round"/>
          <path d="M6.6 21c.3-3.1 2.6-5 5.4-5s5.1 1.9 5.4 5z" fill="#fff" opacity=".9"/>
        </svg>
      </span>
      <span class="logo__text">
        <strong>秦小建严选</strong>
        <span>QIN SELECT</span>
      </span>
    </a>

    <nav class="nav">
      <a href="${ctx}/index.jsp" class="${page eq 'home' ? 'on' : ''}">首页</a>
      <a href="${ctx}/index.jsp#origin">产地故事</a>
      <a href="${ctx}/category.jsp?cat=plush" class="${page eq 'plush' ? 'on' : ''}">玩偶周边</a>
      <a href="${ctx}/category.jsp?cat=specialty" class="${page eq 'specialty' ? 'on' : ''}">河南特产</a>
      <a href="${ctx}/category.jsp?cat=fresh" class="${page eq 'fresh' ? 'on' : ''}">生鲜熟食</a>
      <a href="${ctx}/category.jsp" class="${page eq 'all' ? 'on' : ''}">全部商品</a>
      <a href="${ctx}/about.jsp" class="${page eq 'about' ? 'on' : ''}">个人介绍</a>
    </nav>

    <div class="hd__search">
      <form class="search" action="${ctx}/category.jsp" method="get">
        <input type="text" name="kw" placeholder="搜索商品，比如「大胖」「胡辣汤」" value="<c:out value='${param.kw}'/>">
        <button type="submit" title="搜索">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round">
            <circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/>
          </svg>
        </button>
      </form>
    </div>

    <a class="cart-btn" href="${ctx}/cart.jsp">
      <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <circle cx="9" cy="20" r="1.4"/><circle cx="18" cy="20" r="1.4"/>
        <path d="M2 3h3l2.6 12.2h11.2L21 7H6"/>
      </svg>
      购物车
      <span class="cart-btn__badge">${empty sessionScope.cart ? 0 : sessionScope.cart.qtyCount}</span>
    </a>
  </div>
</header>
