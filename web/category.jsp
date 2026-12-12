<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page import="java.util.*, java.math.BigDecimal, com.pdl.vo.*, com.pdl.dao.*, com.pdl.util.*" %>
<%--
  秦小建严选 · 分类 / 搜索 / 排序 / 分页
  参数：cat（分类编码，白名单校验） kw（关键词） sort（默认|sales|price-asc|price-desc） page（页码）
  每页 12 件，底部 .pager 分页；无结果显示 .empty。
  scriptlet 只做「读参数 + 查数据 + request.setAttribute」，HTML 全部由 EL + JSTL 输出。
  链接里的参数一律用脚本里算好的安全值：catCode（空串=全部）、kwEnc（已 URL 编码）、sort（白名单）。
--%>
<%
    request.setCharacterEncoding("UTF-8");

    ProductDao productDao = new ProductDao();

    /* ---------- 1. 读参数并做白名单校验 ---------- */
    String cat = request.getParameter("cat");
    if (cat != null) {
        cat = cat.trim();
    }
    if (cat == null || cat.isEmpty() || !Web.CATEGORIES.containsKey(cat)) {
        cat = null;   // 分类不存在时按「全部商品」处理
    }

    String kw = request.getParameter("kw");
    if (kw == null) {
        kw = "";
    }
    kw = kw.trim();
    if (kw.length() > 40) {
        kw = kw.substring(0, 40);
    }

    String sort = request.getParameter("sort");
    if (sort == null) {
        sort = "";
    }
    sort = sort.trim();

    String orderBy;
    if ("sales".equals(sort)) {
        orderBy = "sales DESC, id ASC";
    } else if ("price-asc".equals(sort)) {
        orderBy = "price ASC, id ASC";
    } else if ("price-desc".equals(sort)) {
        orderBy = "price DESC, id ASC";
    } else {
        sort = "";
        orderBy = "id ASC";
    }

    /* ---------- 2. 分页 ---------- */
    int pageSize = 12;
    int total = productDao.count(cat, kw, 1);
    int totalPages = (total + pageSize - 1) / pageSize;
    if (totalPages < 1) {
        totalPages = 1;
    }
    int pageNo = Web.toInt(request.getParameter("page"), 1);
    if (pageNo < 1) {
        pageNo = 1;
    }
    if (pageNo > totalPages) {
        pageNo = totalPages;
    }

    List<Product> list = productDao.query(cat, kw, 1, orderBy, (pageNo - 1) * pageSize, pageSize);

    Map<String, Integer> catCount = productDao.countByCategory();
    int allCount = productDao.count(null, null, 1);

    String catName = Web.categoryName(cat);
    String collectionImage = "images/editorial/collection-market.webp";
    if ("plush".equals(cat)) {
        collectionImage = "images/editorial/cat-plush.webp";
    } else if ("fresh".equals(cat)) {
        collectionImage = "images/editorial/collection-field.webp";
    } else if ("home".equals(cat)) {
        collectionImage = "images/editorial/cat-home.webp";
    } else if ("beauty".equals(cat)) {
        collectionImage = "images/editorial/cat-beauty.webp";
    } else if ("snack".equals(cat)) {
        collectionImage = "images/editorial/cat-snack.webp";
    } else if ("specialty".equals(cat)) {
        collectionImage = "images/editorial/cat-specialty.webp";
    }
    String sortName;
    if ("sales".equals(sort)) {
        sortName = "按销量";
    } else if ("price-asc".equals(sort)) {
        sortName = "价格从低到高";
    } else if ("price-desc".equals(sort)) {
        sortName = "价格从高到低";
    } else {
        sortName = "默认排序";
    }

    /* ---------- 3. 拼链接用的安全值 ---------- */
    String catCode = (cat == null) ? "" : cat;     // 空串 = 全部商品
    String kwEnc;                                  // 用户输入进 URL 前先编码
    try {
        kwEnc = java.net.URLEncoder.encode(kw, "UTF-8");
    } catch (Exception e) {
        kwEnc = "";
    }

    /* ---------- 4. 全部放进作用域，交给 EL ---------- */
    request.setAttribute("page", cat == null ? "all" : cat);   // 头部导航高亮
    request.setAttribute("list", list);
    request.setAttribute("total", Integer.valueOf(total));
    request.setAttribute("totalPages", Integer.valueOf(totalPages));
    request.setAttribute("pageNo", Integer.valueOf(pageNo));
    request.setAttribute("allCount", Integer.valueOf(allCount));
    request.setAttribute("catCount", catCount);
    request.setAttribute("catNames", Web.CATEGORIES);
    request.setAttribute("catCode", catCode);
    request.setAttribute("catName", catName);
    request.setAttribute("collectionImage", collectionImage);
    request.setAttribute("kw", kw);
    request.setAttribute("kwEnc", kwEnc);
    request.setAttribute("sort", sort);
    request.setAttribute("sortName", sortName);
    request.setAttribute("photoIdList", ",7,8,9,10,11,12,13,14,15,16,24,");
%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title><c:choose><c:when test="${not empty kw}">搜索「<c:out value="${kw}"/>」</c:when><c:otherwise><c:out value="${catName}"/></c:otherwise></c:choose> · 秦小建严选</title>
  <link rel="icon" type="image/svg+xml" href="${ctx}/images/favicon.svg">
  <link rel="stylesheet" href="${ctx}/css/main.css">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp"/>

<main class="container">
  <nav class="crumb">
    <a href="${ctx}/index.jsp">首页</a><span>/</span><c:if test="${not empty catCode}"><a href="${ctx}/category.jsp">全部商品</a><span>/</span></c:if><c:out value="${catName}"/>
  </nav>

  <section class="collection-head">
    <img src="${ctx}/${collectionImage}" alt="" fetchpriority="high">
    <span class="collection-head__veil" aria-hidden="true"></span>
    <div class="collection-head__copy">
      <span class="eyebrow">QIN SELECT / COLLECTION</span>
      <h1><c:choose><c:when test="${not empty kw}">搜索「<c:out value="${kw}"/>」</c:when><c:otherwise><c:out value="${catName}"/></c:otherwise></c:choose></h1>
      <p>
        共 ${total} 件商品 · ${sortName}
        <c:if test="${not empty kw}"> · 搜的是商品名和卖点，换个词也许更准</c:if>
      </p>
    </div>
    <span class="collection-head__stamp">产地直供<br>品质严选</span>
  </section>

  <%-- ---------- 分类筛选 + 排序 ---------- --%>
  <div class="filter">
    <a class="chip${empty catCode ? ' on' : ''}" href="${ctx}/category.jsp?cat=&kw=${kwEnc}&sort=${sort}">全部 <b>${allCount}</b></a>
    <c:forEach items="${catNames}" var="e">
    <a class="chip${e.key eq catCode ? ' on' : ''}" href="${ctx}/category.jsp?cat=${e.key}&kw=${kwEnc}&sort=${sort}"><c:out value="${e.value}"/> <b>${empty catCount[e.key] ? 0 : catCount[e.key]}</b></a>
    </c:forEach>
    <div class="filter__sort">
      <span>排序</span>
      <a class="chip${empty sort ? ' on' : ''}" href="${ctx}/category.jsp?cat=${catCode}&kw=${kwEnc}&sort=">默认</a>
      <a class="chip${sort eq 'sales' ? ' on' : ''}" href="${ctx}/category.jsp?cat=${catCode}&kw=${kwEnc}&sort=sales">销量</a>
      <a class="chip${sort eq 'price-asc' ? ' on' : ''}" href="${ctx}/category.jsp?cat=${catCode}&kw=${kwEnc}&sort=price-asc">价格 ↑</a>
      <a class="chip${sort eq 'price-desc' ? ' on' : ''}" href="${ctx}/category.jsp?cat=${catCode}&kw=${kwEnc}&sort=price-desc">价格 ↓</a>
    </div>
  </div>

  <%-- ---------- 商品网格 ---------- --%>
  <c:choose>
  <c:when test="${empty list}">
    <div class="empty">
      <div class="empty__ico">Q</div>
      <h3><c:choose><c:when test="${not empty kw}">没找到「<c:out value="${kw}"/>」相关的商品</c:when><c:otherwise>这个分类还没上货</c:otherwise></c:choose></h3>
      <p>换个关键词试试，比如「大胖」「胡辣汤」「毛尖」；要不叫小胖帮你找找？</p>
      <a class="btn btn--primary" href="${ctx}/category.jsp">看看全部商品</a>
    </div>
  </c:when>
  <c:otherwise>
    <div class="goods">
      <c:forEach items="${list}" var="p" varStatus="st">
      <c:set var="photoIdToken" value=",${p.id},"/>
      <c:choose>
        <c:when test="${fn:contains(photoIdList, photoIdToken)}">
          <c:set var="cardImage" value="images/products/photo/${fn:replace(p.image, '.svg', '.webp')}"/>
        </c:when>
        <c:otherwise>
          <c:set var="cardImage" value="images/products/${p.image}"/>
        </c:otherwise>
      </c:choose>
      <article class="card fade-up d${st.index % 4 + 1}">
        <div class="card__media">
          <a class="card__media-link" href="${ctx}/detail.jsp?id=${p.id}" aria-label="查看 <c:out value='${p.name}'/>">
            <img src="${ctx}/${cardImage}" data-fallback-src="${ctx}/images/products/<c:out value='${p.image}'/>" alt="<c:out value='${p.name}'/>" loading="lazy">
          </a>
          <c:if test="${not empty p.badge}">
            <span class="card__badge${p.badge eq '爆款' or p.badge eq '人气' or p.badge eq '限量' or p.badge eq '限时' ? ' card__badge--hot' : (p.badge eq '新品' ? ' card__badge--new' : '')}"><c:out value="${p.badge}"/></span>
          </c:if>
          <c:if test="${p.stock <= 0}"><div class="card__soldout">已售罄</div></c:if>
          <button class="card__cart" type="button" data-add-cart="${p.id}" aria-label="将 <c:out value='${p.name}'/> 加入购物车"<c:if test="${p.stock <= 0}"> disabled</c:if>>
            <span>＋</span> 加购
          </button>
        </div>
        <a class="card__body" href="${ctx}/detail.jsp?id=${p.id}">
          <div class="card__name"><c:out value="${p.name}"/></div>
          <div class="card__sub"><c:out value="${fn:length(p.subtitle) > 20 ? fn:substring(p.subtitle, 0, 20) : p.subtitle}"/><c:if test="${fn:length(p.subtitle) > 20}">…</c:if></div>
          <div class="card__meta">
            <span class="price"><small>¥</small>${p.price}<c:if test="${not empty p.originPrice and p.originPrice > p.price}"><span class="price--was">¥${p.originPrice}</span></c:if></span>
            <span class="sales">已售 ${p.sales}</span>
          </div>
        </a>
      </article>
      </c:forEach>
    </div>

    <%-- ---------- 分页 ---------- --%>
    <c:if test="${totalPages > 1}">
    <div class="pager">
      <c:choose>
        <c:when test="${pageNo > 1}">
        <a href="${ctx}/category.jsp?cat=${catCode}&kw=${kwEnc}&sort=${sort}&page=${pageNo - 1}">上一页</a>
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
        <a href="${ctx}/category.jsp?cat=${catCode}&kw=${kwEnc}&sort=${sort}&page=${i}">${i}</a>
          </c:otherwise>
        </c:choose>
      </c:forEach>
      <c:choose>
        <c:when test="${pageNo < totalPages}">
        <a href="${ctx}/category.jsp?cat=${catCode}&kw=${kwEnc}&sort=${sort}&page=${pageNo + 1}">下一页</a>
        </c:when>
        <c:otherwise>
        <span class="dis">下一页</span>
        </c:otherwise>
      </c:choose>
    </div>
    </c:if>
  </c:otherwise>
  </c:choose>
</main>

<jsp:include page="/WEB-INF/jsp/footer.jsp"/>
</body>
</html>
