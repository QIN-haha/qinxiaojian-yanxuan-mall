<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
  作业3：商家后台登录页
  两栏布局：左侧品牌展示（深绿渐变 + 三胖吉祥物），右侧登录表单
  GET 参数：need=1 未登录拦截提示；err=1 账号密码错误；out=1 已退出
--%>
<%
    // 已登录的用户直接进后台，避免反复登录
    Object loginUser = session.getAttribute("adminUser");
    if (loginUser != null) {
        response.sendRedirect("index.jsp");
        return;
    }
    // scriptlet 只做「取参数 + 放进作用域」，页面输出全部交给 EL / JSTL
    request.setAttribute("need", request.getParameter("need"));
    request.setAttribute("err", request.getParameter("err"));
    request.setAttribute("outFlag", request.getParameter("out"));
    // 登录失败回到本页时，把刚才输入的用户名填回去
    String u = request.getParameter("u");
    u = u == null ? "" : u.trim();
    request.setAttribute("nameValue", u.isEmpty() ? "admin" : u);
%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>秦小建严选 · 商家后台登录</title>
  <link rel="stylesheet" href="${ctx}/css/main.css">
</head>
<body class="admin">

<div class="login-page">
  <!-- 左侧：品牌展示 -->
  <div class="login-art">
    <a class="side__logo" href="${ctx}/index.jsp">
      <span class="logo__mark">
        <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
          <circle cx="12" cy="9" r="5.2" fill="#fff"/>
          <circle cx="9.8" cy="8.4" r=".95" fill="#E0521A"/>
          <circle cx="14.2" cy="8.4" r=".95" fill="#E0521A"/>
          <path d="M10.6 10.9c.5.7 2.3.7 2.8 0" stroke="#E0521A" stroke-width=".9" stroke-linecap="round"/>
          <path d="M6.6 21c.3-3.1 2.6-5 5.4-5s5.1 1.9 5.4 5z" fill="#fff" opacity=".9"/>
        </svg>
      </span>
      <span>
        <b>秦小建严选</b>
        <span>QIN ADMIN · 商家后台</span>
      </span>
    </a>

    <div>
      <h2>把好商品，<br>摆到货架上。</h2>
      <p>商品入库、库存调拨、订单发货，一个后台全搞定。秦小建严选坚持「不满意就退货」，后台的每一笔库存变动都会留下流水记录。</p>
    </div>

    <div class="login-art__mascots">
      <img src="${ctx}/images/mascots/xiaopang.svg" alt="小胖" onerror="this.style.visibility='hidden'">
      <img src="${ctx}/images/mascots/dapang.svg" alt="大胖" onerror="this.style.visibility='hidden'">
      <img src="${ctx}/images/mascots/sanpang.svg" alt="三胖" onerror="this.style.visibility='hidden'">
    </div>
  </div>

  <!-- 右侧：登录表单 -->
  <div class="login-form-wrap">
    <div class="login-card">
      <h1>管理员登录</h1>
      <p>请使用管理员账号登录后台（用户名 + 密码，数据存 MySQL）</p>

      <c:if test="${err != null}">
        <div class="alert alert--err"><b>登录失败</b>：用户名或密码不正确，请重新输入。</div>
      </c:if>
      <c:if test="${need != null}">
        <div class="alert alert--warn"><b>请先登录</b>：后台页面需要管理员身份才能访问。</div>
      </c:if>
      <c:if test="${outFlag != null}">
        <div class="alert alert--ok"><b>已退出</b>：你已安全退出管理后台，欢迎下次再来。</div>
      </c:if>

      <form method="post" action="do_login.jsp" data-guard>
        <div class="field">
          <label for="username">用户名 <i>*</i></label>
          <input type="text" id="username" name="username" value="<c:out value="${nameValue}"/>" placeholder="请输入管理员用户名" autocomplete="username" required autofocus>
        </div>
        <div class="field">
          <label for="password">密码 <i>*</i></label>
          <input type="password" id="password" name="password" placeholder="请输入登录密码" autocomplete="current-password" required>
        </div>
        <button type="submit" class="btn btn--primary btn--block">登录后台</button>
      </form>

      <div class="login-hint">
        演示账号：<code>admin</code> / <code>123456</code><br>
        备用账号：<code>pdl</code> / <code>888888</code><br>
        账号密码保存在 MySQL 的 <code>admin</code> 表中，登录成功后写入 session。
      </div>

      <p class="tc small" style="margin:18px 0 0">
        <a class="muted" href="${ctx}/index.jsp">← 返回商城首页</a>
      </p>
    </div>
  </div>
</div>

</body>
</html>
