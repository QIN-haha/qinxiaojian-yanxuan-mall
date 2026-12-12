<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 前台公共页脚（链接前缀走 EL：${pageContext.request.contextPath}） --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<footer class="ft">
  <div class="container">
    <div class="ft__grid">
      <div>
        <div class="ft__brand">秦小建严选</div>
        <span class="ft__seal">真材实料 · 看得见</span>
        <p>以「胖东来」的服务精神做电商：<br>
          不满意就退货 · 免费修鞋 · 宠物寄存<br>
          下雨借伞 · 送货上门 · 员工委屈奖</p>
        <p class="small">课程作业演示站 · 商品与订单均为模拟数据</p>
      </div>
      <div>
        <h4>购物指南</h4>
        <a href="${ctx}/index.jsp">首页</a>
        <a href="${ctx}/category.jsp">全部商品</a>
        <a href="${ctx}/cart.jsp">购物车</a>
        <a href="${ctx}/category.jsp?sort=sales">销量排行</a>
      </div>
      <div>
        <h4>关于我们</h4>
        <a href="${ctx}/about.jsp">个人介绍</a>
        <a href="${ctx}/profile/index.jsp">作业主页</a>
        <a href="${ctx}/lab/shapes.jsp">图形打印作业</a>
        <a href="${ctx}/admin/login.jsp">商家后台</a>
      </div>
      <div>
        <h4>服务承诺</h4>
        <p>新乡市红旗区华兰大道 369 号<br>
          客服电话：0373-8888666<br>
          营业时间：09:00 - 22:00</p>
      </div>
    </div>
    <div class="ft__bottom">
      <span>© 2026 秦小建严选 QIN SELECT · JavaWeb 课程作业</span>
      <span>新乡工程学院 · 计算机科学与技术</span>
    </div>
  </div>
</footer>
<script src="${ctx}/js/app.js"></script>
