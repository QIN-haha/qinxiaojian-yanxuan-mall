<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ page import="java.util.*, java.math.BigDecimal, com.pdl.vo.*, com.pdl.dao.*, com.pdl.util.*" %>
<%--
  秦小建严选 · 商城首页
  版块顺序：Hero（三胖）→ 服务承诺条 → 分类快捷 → 热销 8 件 → 三胖介绍 → 顾客评价
  注意：先 request.setAttribute("page","home") 再 include 公共头，导航才会高亮「首页」。
  scriptlet 只查数据、放作用域；HTML 全部交给 EL + JSTL。
--%>
<%
    request.setAttribute("page", "home");

    ProductDao productDao = new ProductDao();

    List<Product> hots = productDao.hot(8);      // 热销 8 件（按销量倒序）
    List<Product> all = productDao.hot(200);     // 全部上架商品，仅用于统计
    int totalSales = 0;
    for (Product item : all) {
        totalSales += item.getSales();
    }
    String salesText = totalSales >= 10000
            ? new java.text.DecimalFormat("0.0").format(totalSales / 10000.0) + " 万"
            : String.valueOf(totalSales);

    Map<String, Integer> catCount = productDao.countByCategory();

    // 分类快捷：编码、emoji、一句话
    String[][] catMeta = {
            {"plush", "🧸", "抱一抱就笑"},
            {"specialty", "🏮", "河南人的乡愁"},
            {"fresh", "🍗", "当天现做现卖"},
            {"home", "🧴", "过日子的东西"},
            {"beauty", "💄", "对自己好一点"},
            {"snack", "🥤", "嘴馋时的救兵"}
    };

    request.setAttribute("hots", hots);
    request.setAttribute("productCount", Integer.valueOf(all.size()));
    request.setAttribute("salesText", salesText);
    request.setAttribute("catMeta", catMeta);
    request.setAttribute("catCount", catCount);
    request.setAttribute("catNames", Web.CATEGORIES);
%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>秦小建严选 · 把胖东来的实在搬到你手机上</title>
  <meta name="description" content="秦小建严选：玩偶周边、河南特产、生鲜熟食、家居日用、美妆个护、零食饮料。不满意就退货，免费修鞋，宠物寄存，下雨借伞。">
  <link rel="stylesheet" href="${ctx}/css/main.css">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp"/>

<%-- ============ Hero：三胖吉祥物 + 主标题 + 数据 ============ --%>
<section class="hero">
  <div class="container hero__inner">
    <div>
      <span class="hero__kicker">🏮 新乡 · 胖东来式服务 · 开业第 1024 天</span>
      <h1 class="hero__title">把胖东来的<em>实在</em>，<br>搬到你手机上。</h1>
      <p class="hero__sub">
        我们卖毛绒玩偶、卖胡辣汤料、卖刚出炉的大列巴，也卖「不满意就退货」这几个字的底气。
        新乡发货，冷链保温，防撞包装，一样都不省。
      </p>
      <div class="hero__actions">
        <a class="btn btn--primary" href="${ctx}/category.jsp">全部商品，随便逛</a>
        <a class="btn btn--ghost" href="${ctx}/category.jsp?sort=sales">看看今天谁卖得最好</a>
      </div>
      <div class="hero__stats">
        <div class="hero__stat"><strong>${productCount}</strong><span>件严选商品</span></div>
        <div class="hero__stat"><strong>${salesText}</strong><span>件被抱走</span></div>
        <div class="hero__stat"><strong>4.9</strong><span>平均好评</span></div>
        <div class="hero__stat"><strong>7 天</strong><span>不满意就退货</span></div>
      </div>
    </div>

    <div class="hero__art">
      <span class="hero__ring"></span>
      <div class="hero__mascots">
        <img src="${ctx}/images/mascots/dapang.svg" alt="大胖">
        <img src="${ctx}/images/mascots/xiaopang.svg" alt="小胖">
        <img src="${ctx}/images/mascots/sanpang.svg" alt="三胖">
      </div>
      <div class="hero__tag hero__tag--a"><i></i>今日现烤 · 大列巴</div>
      <div class="hero__tag hero__tag--b"><i></i>下雨借伞，押金不要</div>
    </div>
  </div>
</section>

<%-- ============ 服务承诺条 ============ --%>
<div class="container">
  <div class="promises">
    <div class="promise">
      <div class="promise__ico">🧾</div>
      <div><b>不满意就退货</b><span>拆了用了也能退，7 天无理由，一句话的事</span></div>
    </div>
    <div class="promise">
      <div class="promise__ico">👟</div>
      <div><b>免费修鞋</b><span>门店二楼老师傅，在这儿蹲了二十年</span></div>
    </div>
    <div class="promise">
      <div class="promise__ico">🐕</div>
      <div><b>宠物寄存</b><span>逛超市不用慌，有人帮你遛一圈</span></div>
    </div>
    <div class="promise">
      <div class="promise__ico">☂️</div>
      <div><b>下雨借伞</b><span>不押押金，路过还回来就行</span></div>
    </div>
  </div>
</div>

<%-- ============ 分类快捷 ============ --%>
<section class="section">
  <div class="container">
    <div class="section__head">
      <h2 class="section__title">今天想买点啥<small>SHOP BY CATEGORY</small></h2>
      <a class="section__more" href="${ctx}/category.jsp">全部商品 →</a>
    </div>
    <div class="cats">
      <c:forEach items="${catMeta}" var="m">
      <a class="cat" href="${ctx}/category.jsp?cat=${m[0]}">
        <div class="cat__emoji">${m[1]}</div>
        <b><c:out value="${empty catNames[m[0]] ? '全部商品' : catNames[m[0]]}"/></b>
        <span>${m[2]} · ${empty catCount[m[0]] ? 0 : catCount[m[0]]} 件</span>
      </a>
      </c:forEach>
    </div>
  </div>
</section>

<%-- ============ 热销 8 件 ============ --%>
<section class="section" style="padding-top:0">
  <div class="container">
    <div class="section__head">
      <h2 class="section__title">大家正在抢<small>BEST SELLERS</small></h2>
      <a class="section__more" href="${ctx}/category.jsp?sort=sales">完整销量榜 →</a>
    </div>

    <c:choose>
    <c:when test="${empty hots}">
      <div class="empty">
        <div class="empty__ico">🧺</div>
        <h3>货架还在补</h3>
        <p>三胖正在仓库里翻箱倒柜，稍后再来看看。</p>
        <a class="btn btn--primary" href="${ctx}/category.jsp">看看全部商品</a>
      </div>
    </c:when>
    <c:otherwise>
    <div class="goods">
      <c:forEach items="${hots}" var="p" varStatus="st">
      <a class="card fade-up d${st.index % 4 + 1}" href="${ctx}/detail.jsp?id=${p.id}">
        <div class="card__media">
          <c:if test="${not empty p.badge}">
            <span class="card__badge${p.badge eq '爆款' or p.badge eq '人气' or p.badge eq '限量' or p.badge eq '限时' ? ' card__badge--hot' : (p.badge eq '新品' ? ' card__badge--new' : '')}"><c:out value="${p.badge}"/></span>
          </c:if>
          <img src="${ctx}/images/products/<c:out value='${p.image}'/>" alt="<c:out value='${p.name}'/>" loading="lazy">
          <c:if test="${p.stock <= 0}"><div class="card__soldout">已售罄</div></c:if>
        </div>
        <div class="card__body">
          <div class="card__name"><c:out value="${p.name}"/></div>
          <div class="card__sub"><c:out value="${fn:length(p.subtitle) > 20 ? fn:substring(p.subtitle, 0, 20) : p.subtitle}"/><c:if test="${fn:length(p.subtitle) > 20}">…</c:if></div>
          <div class="card__meta">
            <span class="price"><small>¥</small>${p.price}<c:if test="${not empty p.originPrice and p.originPrice > p.price}"><span class="price--was">¥${p.originPrice}</span></c:if></span>
            <span class="sales">已售 ${p.sales}</span>
          </div>
        </div>
      </a>
      </c:forEach>
    </div>
    </c:otherwise>
    </c:choose>
  </div>
</section>

<%-- ============ 三胖介绍 ============ --%>
<section class="section" style="padding-top:0">
  <div class="container">
    <div class="section__head">
      <h2 class="section__title">认识一下三胖<small>MEET THE BROTHERS</small></h2>
      <a class="section__more" href="${ctx}/profile/index.jsp">关于我们 →</a>
    </div>
    <div class="bros">
      <div class="bro">
        <img class="bro__pic" src="${ctx}/images/mascots/dapang.svg" alt="大胖">
        <div>
          <i>DAPANG</i>
          <b>大胖</b>
          <p>店里的大哥，站门口迎宾。负责「不满意就退货」，退货比谁都快，从不问理由。</p>
        </div>
      </div>
      <div class="bro">
        <img class="bro__pic" src="${ctx}/images/mascots/xiaopang.svg" alt="小胖">
        <div>
          <i>XIAOPANG</i>
          <b>小胖</b>
          <p>跑腿的二弟，三公里半小时送到。下雨天会多带一把伞，借你不用还。</p>
        </div>
      </div>
      <div class="bro">
        <img class="bro__pic" src="${ctx}/images/mascots/sanpang.svg" alt="三胖">
        <div>
          <i>SANPANG</i>
          <b>三胖</b>
          <p>嘴甜的小弟，常驻试吃区。先尝后买，尝完不买也不生气，只要你今天高兴。</p>
        </div>
      </div>
    </div>
  </div>
</section>

<%-- ============ 顾客评价 ============ --%>
<section class="section" style="padding-top:0">
  <div class="container">
    <div class="section__head">
      <h2 class="section__title">他们怎么说<small>REAL WORDS</small></h2>
      <span class="muted small">来自 10.7 万位顾客里的三句</span>
    </div>
    <div class="quotes">
      <div class="quote">
        <span class="stars">★★★★★</span>
        <p>「买了一箱胡辣汤料寄到北京，我妈说比她煮了三十年的还香。现在我们家每周都要来一碗。」</p>
        <div class="quote__who">
          <span class="quote__ava">李</span>
          <span>李女士 · 新乡 · 买了逍遥镇胡辣汤料</span>
        </div>
      </div>
      <div class="quote">
        <span class="stars">★★★★★</span>
        <p>「帆布包断货，客服专门打电话道歉，还塞了张小胖挂件的券。就冲这个态度，下次我还来。」</p>
        <div class="quote__who">
          <span class="quote__ava">王</span>
          <span>王同学 · 郑州 · 买了小胖毛绒挂件</span>
        </div>
      </div>
      <div class="quote">
        <span class="stars">★★★★★</span>
        <p>「上周下大雨路过门店，真的借到一把伞，不要押金。这种店要是还不火，那真没天理了。」</p>
        <div class="quote__who">
          <span class="quote__ava">刘</span>
          <span>刘先生 · 新乡 · 门店常客</span>
        </div>
      </div>
    </div>
  </div>
</section>

<jsp:include page="/WEB-INF/jsp/footer.jsp"/>
</body>
</html>