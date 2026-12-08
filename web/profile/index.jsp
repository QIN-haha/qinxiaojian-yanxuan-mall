<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%--
  ============================================================
  作业1 · 第 3 题入口之一：index.jsp（也是 /profile/ 目录的 welcome-file）
  文件：web/profile/index.jsp
  本页刻意不写任何页面内容，只用 jsp:forward 动作转发到同一个 profile.jsp；
  default.jsp 与 main.jsp 同样处理 —— 三个入口，最终都是同一个个人主页。
  用法：/pdl/profile/index.jsp 或 /pdl/profile/
  ============================================================
--%>
<jsp:forward page="profile.jsp"/>