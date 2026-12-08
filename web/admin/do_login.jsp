<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.net.URLEncoder, com.pdl.dao.AdminDao" %>
<%--
  作业3：登录处理页
  接收 login.jsp 提交的 username / password，调用 AdminDao.check() 查 MySQL 的 admin 表；
  成功：把管理员信息放进 session（属性名 adminUser），跳转商品管理首页；
  失败：回到登录页并带 err=1（AdminFilter 已配置 /admin/* 拦截，本页在放行名单里）。
--%>
<%
    request.setCharacterEncoding("UTF-8");
    String username = request.getParameter("username");
    String password = request.getParameter("password");

    Map<String, Object> admin = new AdminDao().check(username, password);

    if (admin != null) {
        // 登录成功：写入 session，后续页面和 AdminFilter 都靠它判断
        session.setAttribute("adminUser", admin);
        response.sendRedirect("index.jsp");
    } else {
        // 登录失败：带回用户名，页面提示错误
        String u = username == null ? "" : username.trim();
        response.sendRedirect("login.jsp?err=1&u=" + URLEncoder.encode(u, "UTF-8"));
    }
%>