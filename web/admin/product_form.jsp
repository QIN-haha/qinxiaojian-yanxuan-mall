<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="java.util.*, java.math.BigDecimal, java.io.File, com.pdl.vo.*, com.pdl.dao.*, com.pdl.util.*" %>
<%--
  作业3：商品新增 / 编辑表单（共用）
  有 id 参数则从 product 表回填编辑，无 id 则新增；
  提交到 product_save.jsp 执行 INSERT / UPDATE。
--%>
<%
    Map adminUser = (Map) session.getAttribute("adminUser");
    if (adminUser == null) {
        response.sendRedirect("login.jsp?need=1");
        return;
    }
    String adminName = adminUser.get("realName") == null ? "" : String.valueOf(adminUser.get("realName"));

    int id = Web.toInt(request.getParameter("id"), 0);
    ProductDao productDao = new ProductDao();
    Product p = id > 0 ? productDao.findById(id) : null;
    if (id > 0 && p == null) {
        response.sendRedirect("index.jsp?err=notfound");
        return;
    }
    boolean isEdit = (p != null);

    String emsg = request.getParameter("err");

    // 可用图片文件名（部署目录里真实存在的，避免填错 404）
    String[] imgFiles = null;
    try {
        String dir = application.getRealPath("/images/products");
        if (dir != null) {
            File[] fs = new File(dir).listFiles();
            if (fs != null) {
                List<String> names = new ArrayList<String>();
                for (File f : fs) {
                    if (f.isFile()) {
                        names.add(f.getName());
                    }
                }
                Collections.sort(names);
                imgFiles = names.toArray(new String[0]);
            }
        }
    } catch (Exception e) {
        imgFiles = null;
    }

    String vName = isEdit ? p.getName() : "";
    String vSub = isEdit ? p.getSubtitle() : "";
    String vCat = isEdit ? p.getCategory() : "plush";
    String vPrice = isEdit ? Web.money(p.getPrice()) : "";
    String vOrigin = isEdit && p.getOriginPrice() != null ? Web.money(p.getOriginPrice()) : "";
    String vImage = isEdit ? p.getImage() : "";
    String vBadge = isEdit ? p.getBadge() : "";
    String vDesc = isEdit ? p.getDescription() : "";
    int vStatus = isEdit ? p.getStatus() : 1;

    /* ---------- 交给 EL / JSTL：scriptlet 只负责「查数据 + setAttribute」 ---------- */
    request.setAttribute("adminName", adminName);
    request.setAttribute("isEdit", Boolean.valueOf(isEdit));
    request.setAttribute("p", p);
    request.setAttribute("imgFiles", imgFiles);
    request.setAttribute("emsg", emsg);
    request.setAttribute("vName", vName);
    request.setAttribute("vSub", vSub);
    request.setAttribute("vCat", vCat);
    request.setAttribute("vPrice", vPrice);
    request.setAttribute("vOrigin", vOrigin);
    request.setAttribute("vImage", vImage);
    request.setAttribute("vBadge", vBadge);
    request.setAttribute("vDesc", vDesc);
    request.setAttribute("vStatus", Integer.valueOf(vStatus));
    request.setAttribute("categories", Web.CATEGORIES);
%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>秦小建严选 · ${isEdit ? '编辑商品' : '新增商品'}</title>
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
      <a href="${ctx}/admin/product_form.jsp" class="${isEdit ? '' : 'on'}"><span>➕</span>新增商品</a>
      <a href="${ctx}/admin/stock.jsp"><span>📦</span>库存出入库</a>
      <a href="${ctx}/admin/orders.jsp"><span>🧾</span>订单管理</a>
      <a href="${ctx}/index.jsp"><span>🏬</span>返回前台</a>
    </nav>

    <div class="side__foot">
      <div><c:out value="${adminName}"/></div>
      <div>JavaWeb 作业3 / 作业4</div>
    </div>
  </aside>

  <main class="main">
    <div class="main__head">
      <div>
        <h1>${isEdit ? '编辑商品' : '新增商品'}</h1>
        <p>${isEdit ? '修改后点「保存修改」，数据会 UPDATE 到 product 表' : '填写商品信息，保存后 INSERT 一条新商品（初始库存会记一条入库流水）'}</p>
      </div>
      <div class="main__user">
        <a class="btn btn--sm btn--ghost" href="${ctx}/admin/index.jsp">← 返回列表</a>
      </div>
    </div>

    <c:choose>
      <c:when test="${emsg == 'save'}">
        <div class="alert alert--err"><b>保存失败</b>：商品名称不能为空，价格必须是数字，请检查后重新提交。</div>
      </c:when>
      <c:when test="${emsg == 'notfound'}">
        <div class="alert alert--err"><b>商品不存在</b>：该商品可能已被删除。</div>
      </c:when>
    </c:choose>

    <div class="panel fade-up">
      <div class="panel__head">
        <h2><c:choose><c:when test="${isEdit}">编辑商品 #${p.id}</c:when><c:otherwise>商品信息</c:otherwise></c:choose></h2>
        <span class="muted small">${isEdit ? '库存请到「库存出入库」页面调整' : '带 * 的为必填项'}</span>
      </div>
      <div class="panel__body">
        <form class="form-grid" method="post" action="product_save.jsp" data-guard>
          <c:if test="${isEdit}">
            <input type="hidden" name="id" value="${p.id}">
          </c:if>

          <div class="field">
            <label for="name">商品名称 <i>*</i></label>
            <input type="text" id="name" name="name" value="<c:out value="${vName}"/>" placeholder="例如：大胖毛绒玩偶 39cm" maxlength="100" required>
          </div>

          <div class="field">
            <label for="subtitle">一句话卖点</label>
            <input type="text" id="subtitle" name="subtitle" value="<c:out value="${vSub}"/>" placeholder="例如：软糯亲肤，抱起来就不想撒手" maxlength="200">
          </div>

          <div class="field">
            <label for="category">分类 <i>*</i></label>
            <select id="category" name="category">
              <c:forEach items="${categories}" var="en">
                <option value="${en.key}" <c:if test="${en.key == vCat}">selected</c:if>>${en.value}</option>
              </c:forEach>
            </select>
          </div>

          <div class="field">
            <label for="image">商品图（文件名）</label>
            <c:choose>
              <c:when test="${not empty imgFiles}">
              <input type="text" id="image" name="image" list="imgList" value="<c:out value="${vImage}"/>" placeholder="选择或输入 images/products 下的文件名">
              <datalist id="imgList">
                <c:forEach items="${imgFiles}" var="f">
                  <option value="<c:out value="${f}"/>"></option>
                </c:forEach>
              </datalist>
              </c:when>
              <c:otherwise>
              <input type="text" id="image" name="image" value="<c:out value="${vImage}"/>" placeholder="例如：p01-dapang.svg">
              </c:otherwise>
            </c:choose>
            <small>图片放在 <code>web/images/products/</code> 下；留空则在列表里显示默认图。</small>
          </div>

          <div class="field">
            <label for="price">售价（元） <i>*</i></label>
            <input type="number" id="price" name="price" value="<c:out value="${vPrice}"/>" step="0.01" min="0" placeholder="99.00" required>
          </div>

          <div class="field">
            <label for="originPrice">原价（元）</label>
            <input type="number" id="originPrice" name="originPrice" value="<c:out value="${vOrigin}"/>" step="0.01" min="0" placeholder="139.00">
          </div>

          <c:choose>
            <c:when test="${not isEdit}">
            <div class="field">
              <label for="stock">初始库存（件） <i>*</i></label>
              <input type="number" id="stock" name="stock" value="0" step="1" min="0" required>
              <small>新增时写入一条「新建商品入库」的库存流水。</small>
            </div>
            </c:when>
            <c:otherwise>
            <div class="field">
              <label>当前库存</label>
              <input type="text" value="${p.stock} 件（已售 ${p.sales} 件）" disabled>
              <small>库存只能通过出入库操作变更，请到 <a href="stock.jsp?productId=${p.id}">库存出入库</a> 调整。</small>
            </div>
            </c:otherwise>
          </c:choose>

          <div class="field">
            <label for="badge">角标</label>
            <input type="text" id="badge" name="badge" value="<c:out value="${vBadge}"/>" placeholder="例如：爆款 / 新品 / 限量，可留空" maxlength="20">
          </div>

          <div class="field">
            <label for="status">上架状态 <i>*</i></label>
            <select id="status" name="status">
              <option value="1" <c:if test="${vStatus == 1}">selected</c:if>>上架在售</option>
              <option value="0" <c:if test="${vStatus == 0}">selected</c:if>>下架（不在前台展示）</option>
            </select>
          </div>

          <div class="field field--full">
            <label for="description">商品描述</label>
            <textarea id="description" name="description" placeholder="写清楚规格、材质、适用场景，前台详情页会展示这一段。"><c:out value="${vDesc}"/></textarea>
          </div>

          <div class="field field--full" style="flex-direction:row;gap:10px;flex-wrap:wrap">
            <button type="submit" class="btn btn--primary">${isEdit ? '保存修改' : '保存并入库'}</button>
            <a class="btn btn--ghost" href="${ctx}/admin/index.jsp">取消</a>
            <c:if test="${isEdit}">
              <a class="btn btn--danger" style="margin-left:auto" href="product_delete.jsp?id=${p.id}"
                 data-confirm="确定删除「<c:out value="${p.name}"/>」吗？删除后无法恢复。">删除这个商品</a>
            </c:if>
          </div>
        </form>
      </div>
    </div>
  </main>
</div>

<script src="${ctx}/js/app.js"></script>
</body>
</html>