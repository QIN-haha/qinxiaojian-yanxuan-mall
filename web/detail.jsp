<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page import="java.util.*, java.math.BigDecimal, com.pdl.vo.*, com.pdl.dao.*, com.pdl.util.*" %>
<%--
  秦小建严选 · 商品详情
  参数：id（商品 id）
  左侧大图 + 右侧信息/价格/库存/销量/数量步进/加购/立即购买；下方描述；底部同类推荐 4 件。
  数据在 scriptlet 里查好放进 request，HTML 全部由 EL + JSTL 输出。
--%>
<%
    request.setCharacterEncoding("UTF-8");

    ProductDao productDao = new ProductDao();

    int id = Web.toInt(request.getParameter("id"), 0);
    Product p = id > 0 ? productDao.findOnSaleById(id) : null;

    // 头部导航高亮：属于玩偶/特产/生鲜/…时高亮对应导航
    if (p != null) {
        request.setAttribute("page", p.getCategory());
    }

    // 同类推荐：同分类、按销量，排除自己，最多 4 件
    List<Product> related = new ArrayList<Product>();
    if (p != null) {
        List<Product> same = productDao.byCategory(p.getCategory(), 8);
        for (Product r : same) {
            if (r.getId() != p.getId() && related.size() < 4) {
                related.add(r);
            }
        }
    }

    request.setAttribute("p", p);                       // 详情 VO，页面用 ${p.xxx} 取
    request.setAttribute("related", related);           // 同类推荐，<c:forEach> 遍历
    request.setAttribute("catNames", Web.CATEGORIES);   // 分类编码 -> 中文名
    request.setAttribute("photoIdList", ",7,8,9,10,11,12,13,14,15,16,24,");
%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title><c:choose><c:when test="${empty p}">商品不见了</c:when><c:otherwise><c:out value="${p.name}"/></c:otherwise></c:choose> · 秦小建严选</title>
  <link rel="icon" type="image/svg+xml" href="${ctx}/images/favicon.svg">
  <link rel="stylesheet" href="${ctx}/css/main.css">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp"/>

<main class="container">
<c:choose>
<c:when test="${empty p}">
  <%-- ---------- 边界：id 不存在 / 没带 id ---------- --%>
  <nav class="crumb">
    <a href="${ctx}/index.jsp">首页</a><span>/</span><a href="${ctx}/category.jsp">全部商品</a><span>/</span>商品不见了
  </nav>
  <div class="empty">
    <div class="empty__ico">Q</div>
    <h3>这件宝贝不在货架上了</h3>
    <p>
      可能是链接抄错了一位，也可能它已经被谁抱回家了。<br>
      去逛逛别的吧，三胖不会让你空手走的。
    </p>
    <a class="btn btn--primary" href="${ctx}/category.jsp">看看全部商品</a>
    <a class="btn btn--ghost" href="${ctx}/index.jsp">回首页</a>
  </div>
</c:when>
<c:otherwise>
  <c:set var="catName" value="${empty catNames[p.category] ? '全部商品' : catNames[p.category]}"/>
  <c:set var="detailPhotoToken" value=",${p.id},"/>
  <c:choose>
    <c:when test="${fn:contains(photoIdList, detailPhotoToken)}">
      <c:set var="detailImage" value="images/products/photo/${fn:replace(p.image, '.svg', '.webp')}"/>
    </c:when>
    <c:otherwise>
      <c:set var="detailImage" value="images/products/${p.image}"/>
    </c:otherwise>
  </c:choose>
  <nav class="crumb">
    <a href="${ctx}/index.jsp">首页</a><span>/</span>
    <a href="${ctx}/category.jsp?cat=${p.category}"><c:out value="${catName}"/></a><span>/</span>
    <c:out value="${p.name}"/>
  </nav>

  <div class="detail">
    <%-- 左侧：大图 --%>
    <div class="detail__media">
      <img src="${ctx}/${detailImage}" data-fallback-src="${ctx}/images/products/<c:out value='${p.image}'/>" alt="<c:out value='${p.name}'/>">
      <span class="detail__photo-label">实拍选品 · 产地直供</span>
    </div>

    <%-- 右侧：信息 --%>
    <div class="detail__info">
      <span class="detail__badge"><c:out value="${catName}"/><c:if test="${not empty p.badge}"> · <c:out value="${p.badge}"/></c:if></span>
      <h1><c:out value="${p.name}"/></h1>
      <p class="detail__sub"><c:out value="${p.subtitle}"/></p>

      <div class="detail__price">
        <span class="price"><small>¥</small>${p.price}</span>
        <c:if test="${not empty p.originPrice and p.originPrice > p.price}">
          <span class="price--was">¥${p.originPrice}</span>
          <span class="sales">比原价省 ¥${p.originPrice - p.price}</span>
        </c:if>
      </div>

      <div class="detail__meta">
        <div><b>${p.sales}</b><span>已售件数</span></div>
        <div><b>${p.stock}</b><span>剩余库存</span></div>
        <div><b>7 天</b><span>不满意就退货</span></div>
      </div>

      <c:choose>
        <c:when test="${p.stock <= 0}">
        <div class="alert alert--warn">
          <span><b>这件已经卖光了。</b>三胖正在补货，要不先去看看同类？</span>
        </div>
        </c:when>
        <c:otherwise>
        <div class="alert alert--ok">
          <span>现货 <b>${p.stock}</b> 件 · 下单后 24 小时内发出 · 河南省内一般次日到</span>
        </div>
        </c:otherwise>
      </c:choose>

      <%-- 数量步进 + 立即购买 + 加入购物车 --%>
      <div class="buy-row">
        <form method="get" action="${ctx}/cart.jsp" class="buy-form">
          <input type="hidden" name="action" value="add">
          <input type="hidden" name="id" value="${p.id}">
          <input type="hidden" name="direct" value="1">
          <div class="qty" data-min="1" data-max="${p.stock > 0 ? p.stock : 1}">
            <button type="button" data-step="-1">−</button>
            <input name="qty" id="qtyInput" value="1" inputmode="numeric" autocomplete="off">
            <button type="button" data-step="1">+</button>
          </div>
          <button class="btn btn--primary" type="submit"<c:if test="${p.stock <= 0}"> disabled</c:if>>立即购买</button>
          <button class="btn btn--ghost" type="button" data-add-cart="${p.id}"<c:if test="${p.stock <= 0}"> disabled</c:if>>加入购物车</button>
        </form>
      </div>

      <div class="detail__desc">
        <h3>关于这件商品</h3>
        <p><c:out value="${p.description}"/></p>
        <h3>三胖的承诺</h3>
        <p>
          不满意就退货，拆了用了也能退；质量问题邮费我们出；收货 7 天内都能找我们。
          快递里可能多塞一张手写便签，别当垃圾扔了。
        </p>
      </div>
    </div>
  </div>
</c:otherwise>
</c:choose>
</main>

<%-- ---------- 同类推荐 ---------- --%>
<c:if test="${not empty related}">
<section class="section" style="padding-top:0">
  <div class="container">
    <div class="section__head">
      <h2 class="section__title">同类的，你可能也喜欢<small>YOU MAY ALSO LIKE</small></h2>
      <a class="section__more" href="${ctx}/category.jsp?cat=${p.category}">看整个分类 →</a>
    </div>
    <div class="goods">
      <c:forEach items="${related}" var="r" varStatus="st">
      <c:set var="relatedPhotoToken" value=",${r.id},"/>
      <c:choose>
        <c:when test="${fn:contains(photoIdList, relatedPhotoToken)}">
          <c:set var="relatedImage" value="images/products/photo/${fn:replace(r.image, '.svg', '.webp')}"/>
        </c:when>
        <c:otherwise>
          <c:set var="relatedImage" value="images/products/${r.image}"/>
        </c:otherwise>
      </c:choose>
      <article class="card fade-up d${st.index % 4 + 1}">
        <div class="card__media">
          <a class="card__media-link" href="${ctx}/detail.jsp?id=${r.id}" aria-label="查看 <c:out value='${r.name}'/>">
            <img src="${ctx}/${relatedImage}" data-fallback-src="${ctx}/images/products/<c:out value='${r.image}'/>" alt="<c:out value='${r.name}'/>" loading="lazy">
          </a>
          <c:if test="${not empty r.badge}">
            <span class="card__badge${r.badge eq '爆款' or r.badge eq '人气' or r.badge eq '限量' or r.badge eq '限时' ? ' card__badge--hot' : (r.badge eq '新品' ? ' card__badge--new' : '')}"><c:out value="${r.badge}"/></span>
          </c:if>
          <c:if test="${r.stock <= 0}"><div class="card__soldout">已售罄</div></c:if>
          <button class="card__cart" type="button" data-add-cart="${r.id}" aria-label="将 <c:out value='${r.name}'/> 加入购物车"<c:if test="${r.stock <= 0}"> disabled</c:if>>
            <span>＋</span> 加购
          </button>
        </div>
        <a class="card__body" href="${ctx}/detail.jsp?id=${r.id}">
          <div class="card__name"><c:out value="${r.name}"/></div>
          <div class="card__sub"><c:out value="${fn:length(r.subtitle) > 20 ? fn:substring(r.subtitle, 0, 20) : r.subtitle}"/><c:if test="${fn:length(r.subtitle) > 20}">…</c:if></div>
          <div class="card__meta">
            <span class="price"><small>¥</small>${r.price}<c:if test="${not empty r.originPrice and r.originPrice > r.price}"><span class="price--was">¥${r.originPrice}</span></c:if></span>
            <span class="sales">已售 ${r.sales}</span>
          </div>
        </a>
      </article>
      </c:forEach>
    </div>
  </div>
</section>
</c:if>

<jsp:include page="/WEB-INF/jsp/footer.jsp"/>
</body>
</html>
