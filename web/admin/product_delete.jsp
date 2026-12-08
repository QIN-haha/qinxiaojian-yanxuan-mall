<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.pdl.vo.Product, com.pdl.dao.ProductDao, com.pdl.util.Web" %>
<%--
  作业3：商品删除（出库）
  GET id -> DELETE FROM product（DAO 用事务，连 stock_log 流水一起清掉）
  二次确认在列表页的 <a data-confirm="..."> 上，由 app.js 的 confirm 处理
--%>
<%
    Map adminUser = (Map) session.getAttribute("adminUser");
    if (adminUser == null) {
        response.sendRedirect("login.jsp?need=1");
        return;
    }

    int id = Web.toInt(request.getParameter("id"), 0);
    if (id <= 0) {
        response.sendRedirect("index.jsp?err=delete");
        return;
    }

    ProductDao productDao = new ProductDao();
    Product p = productDao.findById(id);
    if (p == null) {
        response.sendRedirect("index.jsp?err=notfound");
        return;
    }

    boolean ok = productDao.delete(id);
    if (ok) {
        response.sendRedirect("index.jsp?msg=deleted");
    } else {
        response.sendRedirect("index.jsp?err=delete");
    }
%>