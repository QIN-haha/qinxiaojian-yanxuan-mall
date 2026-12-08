<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.math.BigDecimal, com.pdl.vo.Product, com.pdl.dao.ProductDao, com.pdl.util.Web" %>
<%--
  作业3：商品保存（增 / 改）
  id 为空 -> INSERT（新增，同时写一条入库流水）；id 有值 -> UPDATE（修改）
  本页不放行？AdminFilter 已保证只有登录用户能到，这里再取 session 做二次确认。
--%>
<%
    request.setCharacterEncoding("UTF-8");

    Map adminUser = (Map) session.getAttribute("adminUser");
    if (adminUser == null) {
        response.sendRedirect("login.jsp?need=1");
        return;
    }

    int id = Web.toInt(request.getParameter("id"), 0);
    String backErr = "product_form.jsp?err=save" + (id > 0 ? "&id=" + id : "");

    String name = request.getParameter("name");
    name = name == null ? "" : name.trim();
    if (name.isEmpty()) {
        response.sendRedirect(backErr);
        return;
    }

    Product p = new Product();
    p.setId(id);
    p.setName(name);

    String subtitle = request.getParameter("subtitle");
    p.setSubtitle(subtitle == null ? "" : subtitle.trim());

    String category = request.getParameter("category");
    p.setCategory(category == null || category.trim().isEmpty() ? "plush" : category.trim());

    BigDecimal price = Web.toDecimal(request.getParameter("price"), BigDecimal.ZERO);
    p.setPrice(price);
    p.setOriginPrice(Web.toDecimal(request.getParameter("originPrice"), null));

    String image = request.getParameter("image");
    image = image == null ? "" : image.trim();
    p.setImage(image);

    String badge = request.getParameter("badge");
    p.setBadge(badge == null ? "" : badge.trim());

    String description = request.getParameter("description");
    p.setDescription(description == null ? "" : description.trim());

    p.setStatus(Web.toInt(request.getParameter("status"), 1) == 1 ? 1 : 0);

    int stock = Web.toInt(request.getParameter("stock"), 0);
    if (stock < 0) {
        stock = 0;
    }
    p.setStock(stock);
    p.setSales(0);

    ProductDao productDao = new ProductDao();
    boolean ok;
    if (id > 0) {
        // 修改：UPDATE product SET ...
        ok = productDao.update(p);
    } else {
        // 新增：INSERT INTO product ...（DAO 内部会写「新建商品入库」流水）
        ok = productDao.insert(p) > 0;
    }

    if (ok) {
        response.sendRedirect("index.jsp?msg=saved");
    } else {
        response.sendRedirect(backErr);
    }
%>