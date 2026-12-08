<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.text.SimpleDateFormat, java.util.Date, com.pdl.util.Web" %>
<%--
  ============================================================
  作业1 · 第 2 题（下）：公共尾部 foot.jsp
  文件：web/profile/foot.jsp
  内容：学校地址 + 「欢迎来自 xxx 的朋友」+「IP 地址：xxx」+「你是第 N 位访客」
  统计：总访问量存在 application 作用域（全站共享），同一个 session 只计一次；
        并发下用 synchronized(application) 保证计数不丢。
  用法：<jsp:include page="/profile/foot.jsp"/>
  ============================================================
--%>
<%
    /* ---------- ① 取访客 IP：优先代理头，取不到再用 remoteAddr ---------- */
    String ip = request.getHeader("X-Forwarded-For");
    if (ip != null && ip.indexOf(',') >= 0) {
        ip = ip.substring(0, ip.indexOf(','));   // 多级代理时取最左边第一个
    }
    if (ip == null || ip.trim().length() == 0) {
        ip = request.getHeader("X-Real-IP");
    }
    if (ip == null || ip.trim().length() == 0) {
        ip = request.getRemoteAddr();
    }
    ip = (ip == null || ip.trim().length() == 0) ? "未知" : ip.trim();

    /* ---------- ② 取来源：有 Referer 就显示来源主机，没有则算直接访问 ---------- */
    String from = "本站 / 直接访问";
    String referer = request.getHeader("Referer");
    if (referer != null && referer.trim().length() > 0) {
        try {
            java.net.URL u = new java.net.URL(referer.trim());
            String host = u.getHost();
            from = (host == null || host.length() == 0) ? "外部链接" : host;
        } catch (Exception e) {
            from = "外部链接";
        }
    }

    /* ---------- ③ 访客计数：application 累计，session 去重 ---------- */
    String firstTime;
    int visitCount;
    synchronized (application) {
        Object stored = application.getAttribute("pdl_visit_count");
        visitCount = (stored == null) ? 0 : ((Integer) stored).intValue();

        if (session.getAttribute("pdl_visited") == null) {
            // 本次会话第一次访问：总数 +1，并记下首次访问时间
            visitCount = visitCount + 1;
            application.setAttribute("pdl_visit_count", Integer.valueOf(visitCount));
            session.setAttribute("pdl_visited", Boolean.TRUE);
            firstTime = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date());
            session.setAttribute("pdl_first_visit", firstTime);
        } else {
            Object t = session.getAttribute("pdl_first_visit");
            firstTime = (t == null) ? "本次会话" : t.toString();
        }
        if (visitCount < 1) {
            visitCount = 1;
            application.setAttribute("pdl_visit_count", Integer.valueOf(1));
        }
    }

    String nowTime = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date());
%>
<style>
  /* foot.jsp 局部补充样式：避免改动全局 main.css */
  .site-foot .foot-left > div { margin: 3px 0; }
  .site-foot .foot-right { text-align: right; }
  .site-foot .visit-badges { display: flex; gap: 8px; flex-wrap: wrap; justify-content: flex-end; }
  .site-foot .visit-note { margin-top: 8px; font-size: 11.5px; line-height: 1.6; opacity: .62; }
  @media (max-width: 720px) {
    .site-foot .foot-right { text-align: left; }
    .site-foot .visit-badges { justify-content: flex-start; }
  }
</style>

<footer class="site-foot">
  <div class="container site-foot__inner">

    <div class="foot-left">
      <div><b>新乡工程学院</b> · 计算机科学与技术 2024 级 · JavaWeb 课程作业「秦小建严选」</div>
      <div>学校地址：河南省新乡市 · 新乡工程学院　邮编：453000</div>
      <div>© 2026 秦建业 · 本页为课程作业演示，非商业用途</div>
    </div>

    <div class="foot-right">
      <div class="visit-badges">
        <span class="visit-badge">👋 欢迎来自 <em><%=Web.h(from)%></em> 的朋友</span>
        <span class="visit-badge">IP 地址：<em><%=Web.h(ip)%></em></span>
        <span class="visit-badge">你是第 <em><%=visitCount%></em> 位访客</span>
      </div>
      <div class="visit-note">
        本次会话首次访问：<%=Web.h(firstTime)%> · 当前时间：<%=nowTime%><br>
        访问量存于 application 作用域（全站共享），同一 session 重复刷新不重复计数
      </div>
    </div>

  </div>
</footer>
