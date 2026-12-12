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

    // 分类快捷：编码、实景图、一句话
    String[][] catMeta = {
            {"plush", "images/editorial/cat-plush.webp", "抱一抱就笑"},
            {"specialty", "images/editorial/cat-specialty.webp", "河南人的乡愁"},
            {"fresh", "images/editorial/cat-fresh.webp", "当天现做现卖"},
            {"home", "images/editorial/cat-home.webp", "过日子的东西"},
            {"beauty", "images/editorial/cat-beauty.webp", "对自己好一点"},
            {"snack", "images/editorial/cat-snack.webp", "嘴馋时的救兵"}
    };

    request.setAttribute("hots", hots);
    request.setAttribute("productCount", Integer.valueOf(all.size()));
    request.setAttribute("salesText", salesText);
    request.setAttribute("catMeta", catMeta);
    request.setAttribute("catCount", catCount);
    request.setAttribute("catNames", Web.CATEGORIES);
    request.setAttribute("photoIdList", ",7,8,9,10,11,12,13,14,15,16,24,");
%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>秦小建严选 · 把胖东来的实在搬到你手机上</title>
  <meta name="description" content="秦小建严选：玩偶周边、河南特产、生鲜熟食、家居日用、美妆个护、零食饮料。不满意就退货，免费修鞋，宠物寄存，下雨借伞。">
  <link rel="icon" type="image/svg+xml" href="${ctx}/images/favicon.svg">
  <link rel="stylesheet" href="${ctx}/css/main.css">
  <link rel="stylesheet" href="${ctx}/css/about.css">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp"/>

<%-- ============ Hero：实景市集 + 三胖吉祥物 + 主标题 ============ --%>
<section class="hero">
  <img class="hero__bg" src="${ctx}/images/editorial/hero-market.webp" alt="严选市集里摆满当季果蔬" fetchpriority="high">
  <span class="hero__veil" aria-hidden="true"></span>
  <div class="container hero__inner">
    <div class="hero__copy">
      <span class="hero__kicker"><b>秦小建严选</b><i></i> 新乡 · 严选日常 · 产地直供</span>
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
      <div class="hero__poster">
        <span>今日实拍</span>
        <b>新乡 · 严选市集</b>
        <small>从产地到餐桌，先替你挑一遍</small>
      </div>
      <div class="hero__mascots">
        <img src="${ctx}/images/mascots/dapang.svg" alt="大胖">
        <img src="${ctx}/images/mascots/xiaopang.svg" alt="小胖">
        <img src="${ctx}/images/mascots/sanpang.svg" alt="三胖">
      </div>
      <div class="hero__tag hero__tag--a"><i></i>每日鲜到 · 当季优先</div>
      <div class="hero__tag hero__tag--b"><i></i>实拍选品 · 不满意就退</div>
    </div>
  </div>
</section>

<%-- ============ 服务承诺条 ============ --%>
<div class="container">
  <div class="promises">
    <div class="promise">
      <div class="promise__ico">01</div>
      <div><b>不满意就退货</b><span>拆了用了也能退，7 天无理由，一句话的事</span></div>
    </div>
    <div class="promise">
      <div class="promise__ico">02</div>
      <div><b>免费修鞋</b><span>门店二楼老师傅，在这儿蹲了二十年</span></div>
    </div>
    <div class="promise">
      <div class="promise__ico">03</div>
      <div><b>宠物寄存</b><span>逛超市不用慌，有人帮你遛一圈</span></div>
    </div>
    <div class="promise">
      <div class="promise__ico">04</div>
      <div><b>下雨借伞</b><span>不押押金，路过还回来就行</span></div>
    </div>
  </div>
</div>

<%-- ============ 产地直供 / 品质承诺 ============ --%>
<section class="origin" id="origin">
  <div class="container origin__inner">
    <div class="origin__intro">
      <span class="eyebrow">ORIGIN &amp; QUALITY</span>
      <h2>产地直供，<br><em>好吃要有来处。</em></h2>
      <p>
        我们把选品会搬到田间地头：看水土、看当季、看采收，也看每一批货经不经得起回头客。
        能写清楚产地的东西，才配上秦小建严选的货架。
      </p>
      <div class="origin__pledges">
        <span><b>看得见</b>产地与批次</span>
        <span><b>等得到</b>当季好收成</span>
        <span><b>退得起</b>不满意就退货</span>
      </div>
    </div>
    <div class="origin__gallery">
      <figure class="origin__card origin__card--wide">
        <img src="${ctx}/images/editorial/origin-farm.webp" alt="夕阳下的农场与粮仓" loading="lazy">
        <figcaption><span>01 / 田间</span><b>先看土地，再谈价格</b><small>好收成从来不是临时挑出来的。</small></figcaption>
      </figure>
      <figure class="origin__card">
        <img src="${ctx}/images/editorial/origin-field.webp" alt="刚从田间采收的胡萝卜" loading="lazy">
        <figcaption><span>02 / 当季</span><b>应季上市，少绕远路</b></figcaption>
      </figure>
      <figure class="origin__card">
        <img src="${ctx}/images/editorial/origin-tea.webp" alt="清晨云雾中的茶园" loading="lazy">
        <figcaption><span>03 / 山场</span><b>原产地，自有风土</b></figcaption>
      </figure>
    </div>
  </div>
</section>

<%-- ============ 分类快捷 ============ --%>
<section class="section">
  <div class="container">
    <div class="section__head">
      <h2 class="section__title">今天想买点啥<small>SHOP BY CATEGORY</small></h2>
      <a class="section__more" href="${ctx}/category.jsp">全部商品 →</a>
    </div>
    <div class="cats">
      <c:forEach items="${catMeta}" var="m" varStatus="catSt">
      <a class="cat" href="${ctx}/category.jsp?cat=${m[0]}">
        <span class="cat__media"><img src="${ctx}/${m[1]}" alt="" loading="lazy"></span>
        <span class="cat__no">0${catSt.index + 1}</span>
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
        <div class="empty__ico">Q</div>
        <h3>货架还在补</h3>
        <p>三胖正在仓库里翻箱倒柜，稍后再来看看。</p>
        <a class="btn btn--primary" href="${ctx}/category.jsp">看看全部商品</a>
      </div>
    </c:when>
    <c:otherwise>
    <div class="goods">
      <c:forEach items="${hots}" var="p" varStatus="st">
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

<%-- ============ 关于站长 ============ --%>
<section class="home-owner" aria-labelledby="home-owner-title">
  <div class="container">
    <div class="home-owner__card">
      <figure class="home-owner__figure">
        <img src="${ctx}/images/profile/me.jpg"
             alt="秦建业的个人照片"
             loading="lazy"
             onerror="this.onerror=null;this.src='${ctx}/images/profile/me-placeholder.svg';">
      </figure>
      <div class="home-owner__copy">
        <span class="home-owner__eyebrow">ABOUT THE SITE OWNER · 关于站长</span>
        <h2 id="home-owner-title">秦建业在计科248班，把课堂知识做成了这家严选店</h2>
        <p>这个项目记录了我对 JavaWeb、JSP/Servlet、MySQL 和前端页面的学习，也把商品浏览、搜索、购物车与订单流程串成了一次完整练习。</p>
        <div class="home-owner__facts">
          <div><span>姓名</span><b>秦建业</b></div>
          <div><span>班级</span><b>计科248班</b></div>
          <div><span>学号</span><b>2024010810</b></div>
          <div><span>学校专业</span><b>新乡工程学院 · 计算机科学与技术</b></div>
        </div>
        <a class="home-owner__link" href="${ctx}/about.jsp">查看个人介绍 <span aria-hidden="true">→</span></a>
      </div>
    </div>
  </div>
</section>

<jsp:include page="/WEB-INF/jsp/footer.jsp"/>
</body>
</html>
