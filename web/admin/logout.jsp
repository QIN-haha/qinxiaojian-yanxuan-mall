<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%--
  作业3：退出登录
  销毁 session（清掉 adminUser），回到登录页并提示已退出。
--%>
<%
    try {
        session.invalidate();
    } catch (Exception e) {
        // session 已经失效时忽略
    }
    response.sendRedirect("login.jsp?out=1");
%>