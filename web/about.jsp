<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="page" value="about" scope="request"/>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="description" content="秦建业的个人介绍，新乡工程学院计算机科学与技术专业，计科248班，学号2024010810。">
  <title>个人介绍 · 秦建业 | 秦小建严选</title>
  <link rel="icon" type="image/svg+xml" href="${ctx}/images/favicon.svg">
  <link rel="stylesheet" href="${ctx}/css/main.css">
  <link rel="stylesheet" href="${ctx}/css/about.css">
</head>
<body class="about-page">

<jsp:include page="/WEB-INF/jsp/header.jsp"/>

<main>
  <section class="about-hero">
    <div class="container about-hero__inner">
      <div class="about-hero__copy">
        <p class="about-kicker"><span>STUDENT PROFILE</span> 新乡工程学院</p>
        <h1>
          <span>欢迎来到</span>
          <strong>计科248班 2024010810 秦建业</strong>
          <span>的个人主页</span>
        </h1>
        <p class="about-hero__lead">
          你好，我是<b>秦建业</b>，新乡工程学院计算机科学与技术专业学生。
          我在课堂与项目里学习 JavaWeb，也喜欢把每一次练习做成可以真正打开、点击和使用的页面。
        </p>

        <div class="about-facts" aria-label="个人信息">
          <div class="about-fact"><span>姓名</span><b>秦建业</b></div>
          <div class="about-fact"><span>学校与专业</span><b>新乡工程学院 · 计算机科学与技术</b></div>
          <div class="about-fact"><span>班级</span><b>计科248班</b></div>
          <div class="about-fact"><span>学号</span><b>2024010810</b></div>
        </div>

        <div class="about-actions">
          <a class="btn btn--primary" href="#learning">看看我的学习方向</a>
          <a class="btn btn--ghost" href="${ctx}/index.jsp">返回严选首页</a>
        </div>
      </div>

      <div class="about-portrait">
        <figure class="about-portrait__figure">
          <img src="${ctx}/images/profile/me.jpg"
               alt="秦建业的个人照片"
               onerror="this.onerror=null;this.src='${ctx}/images/profile/me-placeholder.svg';">
          <figcaption class="about-portrait__caption">
            <b>秦建业 · 计科248班</b>
            <span>JAVA WEB LEARNER</span>
          </figcaption>
        </figure>
      </div>
    </div>
  </section>

  <section class="about-section about-section--intro">
    <div class="container">
      <div class="about-intro">
        <div class="about-intro__label">HELLO, I'M QIN JIANYE</div>
        <div class="about-intro__body">
          <h2>把课堂知识做成能用的页面，是我喜欢的学习方式。</h2>
          <p>
            我是秦建业，现就读于新乡工程学院计算机科学与技术专业，在计科248班学习，学号 2024010810。
            目前的学习主线是 JavaWeb，从 JSP 与 Servlet 的请求响应，到 MySQL 的数据存取，再到 HTML、CSS 与 JavaScript 的页面表达。
          </p>
          <p>
            比起只停留在笔记里，我更愿意把知识点放进完整项目里验证。遇到报错时先读信息、定位问题，再回头补概念，
            这个过程让我逐渐理解一个网页从浏览器请求到服务端响应，再到最终呈现的完整路径。
          </p>
        </div>
      </div>
    </div>
  </section>

  <section class="about-section" id="learning">
    <div class="container">
      <div class="about-heading">
        <div>
          <span class="about-heading__eyebrow">LEARNING FOCUS</span>
          <h2>我正在学习的方向</h2>
        </div>
        <p>围绕一个完整的 JavaWeb 应用，把页面、服务端和数据库逐步连起来。</p>
      </div>

      <div class="about-learning">
        <article class="about-learning__card">
          <span class="about-learning__no">01</span>
          <h3>JavaWeb</h3>
          <p>理解浏览器请求、Servlet 响应、会话状态与分层组织，把零散知识串成完整业务链路。</p>
          <div class="about-learning__tags"><span>HTTP</span><span>Servlet</span><span>Session</span></div>
        </article>
        <article class="about-learning__card">
          <span class="about-learning__no">02</span>
          <h3>JSP / Servlet</h3>
          <p>练习页面复用、参数传递、作用域与请求转发，让服务端数据和前端页面稳定协作。</p>
          <div class="about-learning__tags"><span>JSP</span><span>include</span><span>forward</span></div>
        </article>
        <article class="about-learning__card">
          <span class="about-learning__no">03</span>
          <h3>MySQL</h3>
          <p>学习表结构设计与增删改查，通过 JDBC 把商品、订单等数据接入 Java 应用。</p>
          <div class="about-learning__tags"><span>SQL</span><span>JDBC</span><span>数据建模</span></div>
        </article>
        <article class="about-learning__card">
          <span class="about-learning__no">04</span>
          <h3>前端页面</h3>
          <p>用语义化 HTML、CSS 和 JavaScript 完成清晰布局、交互反馈与移动端适配。</p>
          <div class="about-learning__tags"><span>HTML</span><span>CSS</span><span>JavaScript</span></div>
        </article>
      </div>
    </div>
  </section>

  <section class="about-section about-section--project">
    <div class="container">
      <article class="about-project">
        <div class="about-project__copy">
          <span class="about-project__eyebrow">COURSE PROJECT</span>
          <h2>秦小建严选，一项从页面到数据的练习</h2>
          <p>
            这个 JavaWeb 电商平台把商品展示、分类搜索、商品详情、购物车和订单提交串成一套可操作的流程，
            并配有商家后台入口。项目里的商品与订单均为课程演示数据，我通过它练习 JSP 页面复用、Servlet 与 JavaBean 的协作、
            JDBC 数据访问以及严选品牌感的响应式视觉设计。
          </p>
          <div class="about-project__tags">
            <span>JSP</span><span>Servlet</span><span>JavaBean</span><span>MySQL</span><span>响应式 CSS</span>
          </div>
        </div>

        <div class="about-project__path" aria-label="严选项目流程">
          <span>PROJECT FLOW / 项目链路</span>
          <div class="about-project__step">
            <b>01</b>
            <div><strong>浏览与选择</strong><small>首页、分类、搜索和商品详情</small></div>
          </div>
          <div class="about-project__step">
            <b>02</b>
            <div><strong>加入购物车</strong><small>数量调整、金额计算与状态反馈</small></div>
          </div>
          <div class="about-project__step">
            <b>03</b>
            <div><strong>提交与后台</strong><small>订单流程与商家端管理入口</small></div>
          </div>
        </div>
      </article>
    </div>
  </section>

  <section class="about-closing">
    <div class="container">
      <div class="about-closing__inner">
        <p><b>计科248班 · 2024010810 · 秦建业</b><br>新乡工程学院 · 计算机科学与技术专业</p>
        <a class="btn btn--ghost" href="${ctx}/profile/index.jsp">前往作业主页 →</a>
      </div>
    </div>
  </section>
</main>

<jsp:include page="/WEB-INF/jsp/footer.jsp"/>

</body>
</html>
