<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.pdl.util.Web" %>
<%--
  ============================================================
  作业1 · 第 1 题：通过 URL 传值打印图形
  文件：web/lab/shapes.jsp
  参数：type = rt | eq | rect | para | dia | funnel
        rows = 3 ~ 15（默认 7）
  访问：/pdl/lab/shapes.jsp?type=dia&rows=7
  实现：六种图形全部由 Java 双层 for 循环拼出「空格 + 字符」，
        整段文本输出到 <pre class="shape-out"> 中显示；
        任何非法参数都只会给 .alert--warn 友好提示并自动修正，不会抛异常。
  ============================================================
--%>
<%!
    /* ==================== 图形生成：纯 Java 循环 ==================== */
    private static final char STAR = '*';

    /** 输出一行：前置 spaces 个空格 + chars 个字符 + 换行 */
    private static void row(StringBuilder sb, int spaces, int chars) {
        for (int i = 0; i < spaces; i++) {
            sb.append(' ');
        }
        for (int i = 0; i < chars; i++) {
            sb.append(STAR);
        }
        sb.append('\n');
    }

    /** 按「类型 + 行数」生成图形文本 */
    private static String buildShape(String type, int n) {
        StringBuilder sb = new StringBuilder();

        if ("eq".equals(type)) {
            // 等边三角形：第 i 行前置 n-i 个空格，打印 2i-1 个字符，保证左右对称
            for (int i = 1; i <= n; i++) {
                row(sb, n - i, 2 * i - 1);
            }
        } else if ("rect".equals(type)) {
            // 矩形：固定 n 行，每行 2n 个字符（行数、宽度都随 rows 变化）
            for (int i = 1; i <= n; i++) {
                row(sb, 0, 2 * n);
            }
        } else if ("para".equals(type)) {
            // 平行四边形：宽度固定为 n，前置空格从 n-1 递减到 0，整体向右下倾斜
            for (int i = 1; i <= n; i++) {
                row(sb, n - i, n);
            }
        } else if ("dia".equals(type)) {
            // 菱形：t = min(i, n-i+1) 表示「第 i 行到最近一条水平边的行距」
            // 奇数行 n 用 2t-1 个字符、偶数行 n 用 2t 个字符，上下、左右都对称
            for (int i = 1; i <= n; i++) {
                int t = Math.min(i, n - i + 1);
                int stars = (n % 2 == 0) ? 2 * t : 2 * t - 1;
                row(sb, (n - stars) / 2, stars);
            }
        } else if ("funnel".equals(type)) {
            // 漏斗形：上宽下窄，每行左右各缩进 1 格，字符数每行减 2，最后一行只剩 1 个
            for (int i = 1; i <= n; i++) {
                row(sb, i - 1, 2 * (n - i) + 1);
            }
        } else {
            // 直角三角形（默认）：第 i 行打印 i 个字符，左边对齐
            for (int i = 1; i <= n; i++) {
                row(sb, 0, i);
            }
        }
        return sb.toString();
    }

    /** 图形最宽的一行有多少个字符 */
    private static int maxWidth(String text) {
        int max = 0;
        String[] lines = text.split("\n");
        for (int i = 0; i < lines.length; i++) {
            if (lines[i].length() > max) {
                max = lines[i].length();
            }
        }
        return max;
    }
%>
<%
    final int MIN_ROWS = 3;
    final int MAX_ROWS = 15;

    // 六种图形的编码 -> 中文名（tab、下拉框、说明都从这里取，保证一致）
    String[][] shapes = {
        {"rt",     "直角三角形"},
        {"eq",     "等边三角形"},
        {"rect",   "矩形"},
        {"para",   "平行四边形"},
        {"dia",    "菱形"},
        {"funnel", "漏斗形"}
    };

    List<String> warns = new ArrayList<String>();

    /* ---------- ① 校验图形类型（type） ---------- */
    String type = request.getParameter("type");
    if (type == null || type.trim().length() == 0) {
        type = "rt";
    } else {
        type = type.trim();
    }
    String typeName = null;
    for (int i = 0; i < shapes.length; i++) {
        if (shapes[i][0].equals(type)) {
            typeName = shapes[i][1];
        }
    }
    if (typeName == null) {
        warns.add("图形类型「" + Web.h(type) + "」不存在，已回退为直角三角形。可选值：rt / eq / rect / para / dia / funnel。");
        type = "rt";
        typeName = "直角三角形";
    }

    /* ---------- ② 校验行数（rows）：必须是 3~15 的整数 ---------- */
    String rowsRaw = request.getParameter("rows");
    int rows = 7;
    if (rowsRaw != null && rowsRaw.trim().length() > 0) {
        try {
            rows = Integer.parseInt(rowsRaw.trim());
        } catch (NumberFormatException e) {
            warns.add("行数「" + Web.h(rowsRaw) + "」不是合法的整数，已按默认的 7 行显示。");
            rows = 7;
        }
    }
    if (rows < MIN_ROWS || rows > MAX_ROWS) {
        int fixed = Math.max(MIN_ROWS, Math.min(MAX_ROWS, rows));
        warns.add("行数 " + rows + " 超出 " + MIN_ROWS + "~" + MAX_ROWS + " 的范围，已自动调整为 " + fixed + " 行。");
        rows = fixed;
    }

    /* ---------- ③ 生成图形 ---------- */
    String shapeText = buildShape(type, rows);
    int shapeWidth = maxWidth(shapeText);

    String ctx = request.getContextPath();
%>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>作业1 · 图形打印 | 新乡工程学院</title>
  <link rel="stylesheet" href="<%=ctx%>/css/main.css">
  <style>
    /* 本页局部补充样式：只服务于图形打印页，不影响全站 */
    .shape-form .field { margin-bottom: 0; }
    .shape-meta { margin: 18px 0 0; font-size: 13.5px; color: var(--muted); }
    .shape-meta b { color: var(--ink-2); }
    .warn-list { margin: 8px 0 0; padding-left: 18px; }
    .warn-list li { margin: 3px 0; }
    .lab-card ul { margin: 10px 0 0; padding-left: 18px; font-size: 13px; color: var(--ink-2); }
    .lab-card li { margin: 5px 0; }
    .lab-card li::marker { color: var(--orange); }
    .rule-row { display: flex; gap: 10px; flex-wrap: wrap; margin-top: 22px; }
  </style>
</head>
<body class="lab">

<jsp:include page="/profile/head.jsp">
  <jsp:param name="nav" value="lab"/>
</jsp:include>

<main class="container">

  <div class="page-head fade-up">
    <h1>图形打印实验室</h1>
    <p>作业1 · 第 1 题 —— 用 URL 传值（type + rows）控制图形的类型与大小，服务端用 Java 循环逐行输出空格与字符。</p>
  </div>

  <section class="shape-panel fade-up d1">

    <%-- 六个 tab：点击直接把新的 type / rows 拼到 URL 上（GET 传值） --%>
    <div class="shape-tabs">
      <% for (int i = 0; i < shapes.length; i++) { %>
      <a class="chip <%= shapes[i][0].equals(type) ? "on" : "" %>"
         href="<%=ctx%>/lab/shapes.jsp?type=<%=shapes[i][0]%>&amp;rows=<%=rows%>"><%=shapes[i][1]%></a>
      <% } %>
    </div>

    <%-- 表单：select 选类型 + number 填行数，GET 提交后同样进 URL --%>
    <form class="shape-form" action="<%=ctx%>/lab/shapes.jsp" method="get">
      <div class="field">
        <label for="type">图形类型</label>
        <select id="type" name="type">
          <% for (int i = 0; i < shapes.length; i++) { %>
          <option value="<%=shapes[i][0]%>" <%= shapes[i][0].equals(type) ? "selected" : "" %>><%=shapes[i][1]%>（<%=shapes[i][0]%>）</option>
          <% } %>
        </select>
      </div>
      <div class="field">
        <label for="rows">行数（3 ~ 15）</label>
        <input id="rows" type="number" name="rows" min="3" max="15" step="1" value="<%=rows%>">
      </div>
      <button class="btn btn--primary" type="submit">生成图形</button>
      <a class="btn btn--ghost" href="<%=ctx%>/lab/shapes.jsp">恢复默认</a>
    </form>

    <% if (!warns.isEmpty()) { %>
    <div class="alert alert--warn">
      <span>⚠</span>
      <div>
        <b>参数提示（已自动修正，页面照常显示）：</b>
        <ul class="warn-list">
          <% for (int i = 0; i < warns.size(); i++) { %>
          <li><%=warns.get(i)%></li>
          <% } %>
        </ul>
      </div>
    </div>
    <% } %>

    <%-- 当前参数说明行 --%>
    <p class="shape-meta">
      当前参数：<b>type=<%=type%></b>（<%=typeName%>）· <b>rows=<%=rows%></b> ·
      图形共 <b><%=rows%></b> 行，最宽 <b><%=shapeWidth%></b> 列 ·
      请求方式：GET，参数拼在地址栏（URL 传值）
    </p>

    <%-- 核心输出：Java 循环拼好的整段文本，放进 <pre> 保留空格与换行 --%>
    <pre class="shape-out"><%=shapeText%><span class="k"># <%=typeName%> · type=<%=type%> · rows=<%=rows%> · 共 <%=rows%> 行 / 最宽 <%=shapeWidth%> 列</span></pre>

    <div class="rule-row">
      <a class="btn btn--green" href="<%=ctx%>/lab/shapes.jsp?type=dia&amp;rows=7">菱形 7 行示例</a>
      <a class="btn btn--ghost" href="<%=ctx%>/lab/shapes.jsp?type=eq&amp;rows=9">等边三角形 9 行示例</a>
      <a class="btn btn--ghost" href="<%=ctx%>/lab/shapes.jsp?type=funnel&amp;rows=6">漏斗形 6 行示例</a>
      <a class="btn btn--ghost" href="<%=ctx%>/lab/shapes.jsp?type=abc&amp;rows=0">故意传错参数试试（不会报错）</a>
    </div>

  </section>

  <section class="section section--tight">
    <div class="section__head">
      <h2 class="section__title">作业要点<small>HOW IT WORKS</small></h2>
    </div>

    <div class="lab-grid fade-up d2">
      <div class="lab-card">
        <h4>① URL 传值</h4>
        <p>页面所有参数都走 GET：<code>?type=dia&amp;rows=7</code>。tab 链接和表单提交都只是改地址栏参数，刷新、收藏、分享都能还原同一张图形。</p>
      </div>
      <div class="lab-card">
        <h4>② 参数校验</h4>
        <p>类型只认 6 个白名单编码；行数必须是 3~15 的整数。非法值统一用 <code>Web.h()</code> 转义后用 <code>.alert--warn</code> 提示，并自动修正成可用值。</p>
      </div>
      <div class="lab-card">
        <h4>③ 循环 + 空格</h4>
        <p>每个图形都是「前置空格数 + 字符数」的二维规律：等边三角形 <code>n-i</code> 空格、<code>2i-1</code> 字符；菱形取 <code>min(i, n-i+1)</code> 保证上下对称。</p>
      </div>
      <div class="lab-card">
        <h4>④ 六种图形</h4>
        <ul>
          <li>直角三角形 rt：第 i 行 i 个字符</li>
          <li>等边三角形 eq：居中的奇数个字符</li>
          <li>矩形 rect：n 行 × 2n 列</li>
          <li>平行四边形 para：固定宽度，逐行左移</li>
          <li>菱形 dia：上下、左右都对称</li>
          <li>漏斗形 funnel：上宽下窄、左右对称，末行 1 个</li>
        </ul>
      </div>
      <div class="lab-card">
        <h4>⑤ 行数上限</h4>
        <p>行数越大图形越宽：15 行时等边三角形与漏斗形最宽 29 列，输出区 <code>.shape-out</code> 自带横向滚动，不会把页面撑破。</p>
      </div>
      <div class="lab-card">
        <h4>⑥ 输出位置</h4>
        <p>所有图形文本整体塞进 <code>&lt;pre class="shape-out"&gt;</code>，靠 <code>white-space: pre</code> 保留空格与换行，所以图形不会被 HTML 折叠掉。</p>
      </div>
    </div>
  </section>

</main>

<jsp:include page="/profile/foot.jsp"/>

</body>
</html>