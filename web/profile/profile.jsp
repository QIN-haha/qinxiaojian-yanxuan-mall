<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%--
  ============================================================
  作业1 · 第 3 题：个人主页 profile.jsp（唯一的「真页面」）
  文件：web/profile/profile.jsp
  说明：index.jsp / default.jsp / main.jsp 三个入口都用
        <jsp:forward page="profile.jsp"/> 转到这里（老师要求的 forward 演示）；
        本页再用 <jsp:include> 分别包含 head.jsp（校名 + 校徽）和 foot.jsp（地址 + 访客统计）。
  作者：秦建业 · 新乡工程学院 2024 级 计算机科学与技术
  ============================================================
--%>
<%
    String ctx = request.getContextPath();

    /* 判断用户是从哪个入口进来的：jsp:forward 会留下 javax.servlet.forward.servlet_path */
    String fwd = (String) request.getAttribute("javax.servlet.forward.servlet_path");
    boolean forwarded = false;
    String entryPage = "profile.jsp";
    if (fwd != null) {
        forwarded = true;
        if (fwd.endsWith("/index.jsp")) {
            entryPage = "index.jsp";
        } else if (fwd.endsWith("/default.jsp")) {
            entryPage = "default.jsp";
        } else if (fwd.endsWith("/main.jsp")) {
            entryPage = "main.jsp";
        }
    }
%>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>秦建业 · 个人主页 | 新乡工程学院</title>
  <link rel="stylesheet" href="<%=ctx%>/css/main.css">
  <style>
    /* 本页局部补充样式：不改动全局 main.css */
    .profile-ava { font-weight: 900; color: var(--orange-deep); }
    .panel-lead { margin: 0 0 4px; font-size: 14px; color: var(--ink-2); line-height: 1.9; }
    .entry-links { display: flex; flex-wrap: wrap; gap: 10px; margin: 18px 0 4px; }
    .section-note { margin: 10px 0 0; font-size: 13px; color: var(--muted); }
    .lab-card ul { margin: 10px 0 0; padding-left: 18px; font-size: 13px; color: var(--ink-2); }
    .lab-card li { margin: 5px 0; }
    .lab-card li::marker { color: var(--orange); }
    .lab-card .card-tags { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 12px; }
    .lab-card .card-link { display: inline-block; margin-top: 12px; font-size: 13px; font-weight: 700; color: var(--orange-deep); }
    .skill-tags {
      background: #fff; border: 1px solid var(--line); border-radius: var(--r-lg); padding: 18px 26px;
    }
    .skill-tags__group {
      display: flex; gap: 10px; flex-wrap: wrap; align-items: center;
      padding: 12px 0; border-bottom: 1px dashed var(--line);
    }
    .skill-tags__group:last-child { border-bottom: 0; }
    .skill-tags__label {
      min-width: 104px; font-size: 13px; font-weight: 700;
      color: var(--orange-deep); letter-spacing: 1px;
    }
    code {
      background: var(--cream-2); border: 1px solid var(--line); border-radius: 6px;
      padding: 1px 6px; font-size: 12.5px;
      font-family: ui-monospace, Consolas, "Courier New", monospace;
    }
    .quote-block {
      margin: 0 0 46px; background: #fff; border: 1px solid var(--line);
      border-left: 5px solid var(--orange); border-radius: var(--r);
      padding: 22px 26px; font-size: 14px; color: var(--ink-2);
    }
    .quote-block b { color: var(--ink); }
  </style>
</head>
<body class="lab">

<jsp:include page="head.jsp">
  <jsp:param name="nav" value="profile"/>
</jsp:include>

<main class="container">

  <%-- ① 个人名片 --%>
  <section class="profile-hero fade-up">
    <div class="profile-ava">秦</div>
    <div>
      <h2>秦建业</h2>
      <span class="role">新乡工程学院 · 2024 级 · 计算机科学与技术专业</span>
      <p>班级心理委员 · 教务科学生助理 · 喜欢用代码把想法变成真的能点开的页面。</p>
      <p>正在学 JavaWeb：JSP + JavaBean + JDBC。这个「秦小建严选」电商站，就是我把一学期的课堂知识串起来的一次练习。</p>
      <div class="tags">
        <span class="tag">Python</span>
        <span class="tag">Java</span>
        <span class="tag">MySQL</span>
        <span class="tag">HTML / CSS / JS</span>
        <span class="tag">JSP · JavaWeb</span>
        <span class="tag">班级心理委员</span>
        <span class="tag">教务科学生助理</span>
        <span class="tag">长跑爱好者</span>
      </div>
    </div>
  </section>

  <%-- ② 作业1 重点：三个入口 forward 到同一页 --%>
  <section class="shape-panel fade-up d1">
    <div class="section__head">
      <h2 class="section__title">作业1 · forward 演示<small>INDEX / DEFAULT / MAIN → PROFILE</small></h2>
    </div>
    <p class="panel-lead">
      按要求做了 <b>default.jsp</b>、<b>index.jsp</b>、<b>main.jsp</b> 三个页面，但三份文件里都不写内容，
      只放一句 <code>&lt;jsp:forward page="profile.jsp"/&gt;</code>，让它们全部指向同一个本页；
      而本页的校名校徽与页脚地址、访客统计，则通过 <code>&lt;jsp:include&gt;</code> 分别包含 head.jsp 和 foot.jsp。
    </p>
    <p class="panel-lead">
      当前进入方式：<b><%=entryPage%></b><%= forwarded ? "（由入口页用 jsp:forward 转发而来）" : "（直接打开本页，没有经过 forward）" %>
    </p>
    <div class="entry-links">
      <a class="btn <%= (!forwarded || "index.jsp".equals(entryPage)) ? "btn--primary" : "btn--ghost" %>"
         href="<%=ctx%>/profile/index.jsp">index.jsp</a>
      <a class="btn <%= "default.jsp".equals(entryPage) ? "btn--primary" : "btn--ghost" %>"
         href="<%=ctx%>/profile/default.jsp">default.jsp</a>
      <a class="btn <%= "main.jsp".equals(entryPage) ? "btn--primary" : "btn--ghost" %>"
         href="<%=ctx%>/profile/main.jsp">main.jsp</a>
      <a class="btn btn--ghost" href="<%=ctx%>/profile/">/profile/ 目录（welcome-file）</a>
      <a class="btn btn--green" href="<%=ctx%>/lab/shapes.jsp">→ 图形打印实验室</a>
    </div>
  </section>

  <%-- ③ 关于我 --%>
  <section class="section section--tight">
    <div class="section__head">
      <h2 class="section__title">关于我<small>ABOUT ME</small></h2>
    </div>

    <div class="lab-grid fade-up d2">
      <div class="lab-card">
        <h4>🎓 教育背景</h4>
        <p>新乡工程学院 · 计算机科学与技术专业 · 2024 级本科在读。</p>
        <ul>
          <li>主修：C 语言、Java 程序设计、数据结构、数据库原理、计算机网络、Web 开发</li>
          <li>学习习惯：课上记笔记，课下把示例代码敲一遍，再自己加一个小功能</li>
          <li>方向偏好：后端开发与数据处理，对「页面能跑起来」这件事特别有成就感</li>
        </ul>
      </div>
      <div class="lab-card">
        <h4>🧑‍🤝‍🧑 学生工作</h4>
        <p>班级心理委员 + 教务科学生助理，两份工作让我学会了「先听懂，再动手」。</p>
        <ul>
          <li>心理委员：组织班级情绪打卡、心理主题班会，关注同学状态并及时反馈</li>
          <li>教务科助理：整理成绩单与教学材料归档，协助考试安排与通知发布</li>
          <li>收获：沟通、排期、把琐碎的事情做成一张清楚的表格</li>
        </ul>
      </div>
      <div class="lab-card">
        <h4>🌱 兴趣与日常</h4>
        <p>除了写代码，也喜欢用别的方式放松一下。</p>
        <ul>
          <li>长跑与羽毛球：周末绕着操场跑 5 公里，跑完再去看代码会有新思路</li>
          <li>记录：用笔记软件做学习计划，把大任务拆成一天能完成的小目标</li>
          <li>折腾：装环境、排报错、把别人的项目跑通，也是很好的学习方式</li>
        </ul>
      </div>
    </div>
  </section>

  <%-- ④ 技能 --%>
  <section class="section section--tight">
    <div class="section__head">
      <h2 class="section__title">技能栈<small>SKILLS</small></h2>
    </div>

    <div class="lab-grid fade-up d3">
      <div class="lab-card">
        <h4>💻 编程语言</h4>
        <ul>
          <li><b>Python</b>：爬虫、数据分析、写小脚本自动化重复工作</li>
          <li><b>Java</b>：面向对象基础、集合、JSP / Servlet / JDBC</li>
          <li><b>SQL</b>：MySQL 增删改查、多表关联、事务入门</li>
          <li><b>HTML / CSS / JavaScript</b>：能写静态页面、表单与简单交互</li>
        </ul>
        <div class="card-tags">
          <span class="tag">Python</span><span class="tag">Java</span><span class="tag">SQL</span>
        </div>
      </div>
      <div class="lab-card">
        <h4>🛠️ 开发环境与工具</h4>
        <ul>
          <li>IDE：IntelliJ IDEA、VS Code、PyCharm</li>
          <li>服务器：Tomcat 9 + JDK 1.8，手动部署 war / 目录</li>
          <li>数据库：MySQL 8.0 + Navicat，会看慢查询日志</li>
          <li>其他：Git 版本管理、命令行基本操作、Markdown 写文档</li>
        </ul>
        <div class="card-tags">
          <span class="tag">Tomcat</span><span class="tag">MySQL 8</span><span class="tag">Git</span>
        </div>
      </div>
      <div class="lab-card">
        <h4>📚 正在学习</h4>
        <ul>
          <li>Spring Boot 入门：想把现在的 JSP 项目改成更规范的分层结构</li>
          <li>数据结构与算法：每天一道简单题，先把数组和链表练熟</li>
          <li>Linux 常用命令与项目部署</li>
          <li>前端响应式布局：让页面在手机上也能看</li>
        </ul>
        <div class="card-tags">
          <span class="tag">Spring Boot</span><span class="tag">算法</span><span class="tag">Linux</span>
        </div>
      </div>
    </div>
  </section>

  <%-- ④-2 技能标签：一栏分组标签，方便一眼扫过 --%>
  <section class="section section--tight">
    <div class="section__head">
      <h2 class="section__title">技能标签<small>SKILL TAGS</small></h2>
    </div>

    <div class="skill-tags fade-up d3">
      <div class="skill-tags__group">
        <span class="skill-tags__label">编程语言</span>
        <span class="tag">Java</span><span class="tag">Python</span><span class="tag">SQL</span>
        <span class="tag">JavaScript</span><span class="tag">C 语言</span><span class="tag">HTML / CSS</span>
      </div>
      <div class="skill-tags__group">
        <span class="skill-tags__label">Web 开发</span>
        <span class="tag">JSP</span><span class="tag">Servlet</span><span class="tag">JavaBean</span>
        <span class="tag">JDBC</span><span class="tag">Tomcat</span><span class="tag">HTTP 基础</span>
      </div>
      <div class="skill-tags__group">
        <span class="skill-tags__label">数据库与工具</span>
        <span class="tag">MySQL 8</span><span class="tag">Navicat</span><span class="tag">Git</span>
        <span class="tag">IDEA</span><span class="tag">VS Code</span><span class="tag">Markdown</span>
      </div>
      <div class="skill-tags__group">
        <span class="skill-tags__label">软技能</span>
        <span class="tag">班级心理委员</span><span class="tag">教务科学生助理</span>
        <span class="tag">沟通与组织</span><span class="tag">文档整理</span><span class="tag">自学能力</span>
      </div>
    </div>
  </section>

  <%-- ⑤ 项目与作品 --%>
  <section class="section section--tight">
    <div class="section__head">
      <h2 class="section__title">项目与作品<small>PROJECTS</small></h2>
    </div>

    <div class="lab-grid fade-up d4">
      <div class="lab-card">
        <h4>秦小建严选 · 胖东来式电商站</h4>
        <p>JavaWeb 课程综合作品：JSP + JavaBean + JDBC + MySQL，包含商品列表、分类搜索、商品详情、购物车增减、下单扣库存与商家后台。</p>
        <p class="card-link">本人负责：作业1 个人主页与图形打印实验室</p>
        <div class="card-tags"><span class="tag">JSP</span><span class="tag">JDBC</span></div>
      </div>
      <div class="lab-card">
        <h4>图形打印实验室（作业1）</h4>
        <p>URL 传值 + Java 双层循环，按 rows 实时打印直角三角形、等边三角形、矩形、平行四边形、菱形、漏斗形，非法参数有友好提示。</p>
        <a class="card-link" href="<%=ctx%>/lab/shapes.jsp">打开图形打印页 →</a>
        <div class="card-tags"><span class="tag">URL 传值</span><span class="tag">循环</span></div>
      </div>
      <div class="lab-card">
        <h4>校园二手书交换平台</h4>
        <p>课程小项目：Python Flask + SQLite，同学可以发布闲置教材、按书名 / 课程号搜索，线下约见交换，记录交换状态。</p>
        <div class="card-tags"><span class="tag">Flask</span><span class="tag">SQLite</span></div>
      </div>
      <div class="lab-card">
        <h4>班级成绩分析脚本</h4>
        <p>把教务系统导出的成绩表用 pandas 清洗，自动生成班级排名、分数段分布和每人成绩单，用 openpyxl 导出成 Excel，省掉手工统计的时间。</p>
        <div class="card-tags"><span class="tag">pandas</span><span class="tag">openpyxl</span></div>
      </div>
      <div class="lab-card">
        <h4>心理晴雨表周报</h4>
        <p>作为班级心理委员，把每周情绪打卡整理成可视化周报：出勤率、情绪分布、需要重点关注的同学，用图表让数据一眼看懂。</p>
        <div class="card-tags"><span class="tag">数据整理</span><span class="tag">可视化</span></div>
      </div>
      <div class="lab-card">
        <h4>个人主页（本页）</h4>
        <p>作业1 第 3 题：index.jsp / default.jsp / main.jsp 三个入口全部用 jsp:forward 指向 profile.jsp，头尾用 jsp:include 复用，风格与商城统一。</p>
        <div class="card-tags"><span class="tag">forward</span><span class="tag">include</span></div>
      </div>
    </div>
  </section>

  <%-- ⑥ 寄语 --%>
  <div class="quote-block fade-up">
    <b>「先把一行代码跑通，再去抄十行代码。」</b><br>
    这是我学 JavaWeb 最深的体会：报错不可怕，怕的是不知道它为什么报错。
    欢迎老师和同学从上面的任意入口参观这个作业站，也欢迎指出问题 —— 每一条反馈都会变成下一次改代码的理由。
  </div>

</main>

<jsp:include page="foot.jsp"/>

</body>
</html>
