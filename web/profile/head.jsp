<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%--
  ============================================================
  作业1 · 第 2 题（上）：公共头部 head.jsp
  文件：web/profile/head.jsp
  内容：学校校名「新乡工程学院」+ 手绘校徽（纯内联 SVG，不引用任何外部图片/字体）
        + 作业导航（个人主页 / 图形打印 / 商城首页 / 商家后台）
  用法：<jsp:include page="/profile/head.jsp"><jsp:param name="nav" value="profile"/></jsp:include>
        nav 取值 profile | lab，用来给当前导航项加 .on 高亮
  ============================================================
--%>
<%
    String ctx = request.getContextPath();
    String nav = request.getParameter("nav");
    if (nav == null) {
        nav = "";
    }
%>
<header class="site-head">
  <div class="container site-head__inner">

    <%-- 校徽：内联 SVG 手绘 —— 圆形双环 + 五角星 + 展开的书本，配色同全站（绿底 + 暖橙） --%>
    <div class="school-logo" title="新乡工程学院 · 校徽（手绘 SVG）">
      <svg viewBox="0 0 64 64" width="46" height="46" role="img" aria-label="新乡工程学院校徽">
        <circle cx="32" cy="32" r="29" fill="none" stroke="#ffffff" stroke-width="2.4" opacity=".95"/>
        <circle cx="32" cy="32" r="23.5" fill="none" stroke="#d7efe3" stroke-width="1" opacity=".7"/>
        <polygon points="32,11 33.4,15.1 37.7,15.2 34.3,17.7 35.5,21.8 32,19.4 28.5,21.8 29.7,17.7 26.3,15.2 30.6,15.1"
                 fill="#ffd9a8"/>
        <path d="M18 29.2c4.4-1.7 8.6-1.6 12.5.9v11.2c-3.9-2.5-8.1-2.6-12.5-1z" fill="#ffffff" opacity=".96"/>
        <path d="M46 29.2c-4.4-1.7-8.6-1.6-12.5.9v11.2c3.9-2.5 8.1-2.6 12.5-1z" fill="#ffffff" opacity=".96"/>
      </svg>
    </div>

    <div>
      <h1>新乡工程学院</h1>
      <p>Xinxiang Institute of Engineering</p>
    </div>

    <nav class="site-head__nav">
      <a class="<%= "profile".equals(nav) ? "on" : "" %>" href="<%=ctx%>/profile/index.jsp">个人主页</a>
      <a class="<%= "lab".equals(nav) ? "on" : "" %>" href="<%=ctx%>/lab/shapes.jsp">图形打印</a>
      <a href="<%=ctx%>/index.jsp">商城首页</a>
      <a href="<%=ctx%>/admin/login.jsp">商家后台</a>
    </nav>

  </div>
</header>