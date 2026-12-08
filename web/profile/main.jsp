<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%--
  ============================================================
  作业1 · 第 3 题入口之一：main.jsp
  文件：web/profile/main.jsp
  本页刻意不写任何页面内容，只用 jsp:forward 动作转发到同一个 profile.jsp；
  index.jsp 与 default.jsp 同样处理 —— 三个入口，最终都是同一个个人主页。
  用法：/pdl/profile/main.jsp
  ============================================================
--%>
<jsp:forward page="profile.jsp"/>