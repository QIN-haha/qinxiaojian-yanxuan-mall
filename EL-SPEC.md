# EL + JSTL 改造规范（第五次上机任务）

老师要求原话：

> 1）在以前的个人电商网站上添加：购物车功能。
> 2）mySQL 数据库连接用 DAO+VO，其中 VO 需用 EL 语言 `${}` 实现。

## 现状

| 要求 | 现状 |
|---|---|
| 购物车功能 | 已完成（`com.pdl.util.Cart` + `web/cart.jsp`） |
| DAO | 已完成（`com.pdl.dao.ProductDao / OrderDao / AdminDao`） |
| VO | 已完成（`com.pdl.vo.Product / Order / OrderItem / CartItemVO`，原 `entity` 包已改名 `vo`） |
| **EL `${}`** | **未完成**，页面目前全是 scriptlet + `<%= %>`，本次要改 |

## 已就绪的东西（不要重复做）

- `web/WEB-INF/lib/jstl-1.2.jar` 已放好
- `com.pdl.vo.CartItemVO` 已写好：字段 `product` / `qty`，属性方法 `getProduct()` / `getQty()` / `getSubtotal()`
- 部署脚本：`bash deploy.sh`；冒烟测试：`bash tools/check.sh`
- Tomcat 已在 8080 运行，MySQL 已运行，库里 25 件商品

## 改造规则（逐条照做）

### 1. 页面顶部加 JSTL 声明

```jsp
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="java.util.*, java.math.BigDecimal, com.pdl.vo.*, com.pdl.dao.*, com.pdl.util.*" %>
```

### 2. scriptlet 只负责「查数据 + 放进作用域」

```jsp
<%
    ProductDao productDao = new ProductDao();
    List<Product> hots = productDao.hot(8);
    request.setAttribute("hots", hots);          // 交给 EL 用
    request.setAttribute("page", "home");
%>
```

### 3. HTML 里禁止 `<%= %>`，全部改用 EL

| 原来的写法 | 改成 |
|---|---|
| `<%=ctx%>/css/main.css` | `${ctx}/css/main.css`（先 `<c:set var="ctx" value="${pageContext.request.contextPath}"/>`） |
| `<%=Web.h(p.getName())%>` | `<c:out value="${p.name}"/>` |
| `<%=p.getPrice()%>` | `${p.price}` |
| `<%=Web.money(p.getPrice())%>` | `${p.price}`（BigDecimal 本身就是 99.00 格式） |
| `<%=p.isSoldOut()%>` / if 判断 | `<c:if test="${p.stock <= 0}">` |
| `<% for (Product p : list) { %> ... <% } %>` | `<c:forEach items="${list}" var="p"> ... </c:forEach>` |
| `<% if (x != null) { %> ... <% } else { %> ... <% } %>` | `<c:choose><c:when test="${not empty x}">...</c:when><c:otherwise>...</c:otherwise></c:choose>` |
| `<%=s == null ? "" : Web.h(s)%>` | `<c:out value="${param.s}"/>` |

### 4. 常用 EL 写法

```jsp
<%-- 空判断 --%>
<c:if test="${empty list}">没有数据</c:if>
<c:if test="${not empty product}">...</c:if>

<%-- 循环 + 序号 --%>
<c:forEach items="${list}" var="p" varStatus="st">
  <span>${st.index + 1}</span>
  <c:out value="${p.name}"/>
</c:forEach>

<%-- 条件分支 --%>
<c:choose>
  <c:when test="${p.stock <= 0}"><span class="pill pill--off">已售罄</span></c:when>
  <c:when test="${p.stock < 10}"><span class="pill pill--low">仅剩 ${p.stock} 件</span></c:when>
  <c:otherwise><span class="pill pill--on">现货</span></c:otherwise>
</c:choose>

<%-- 三元 --%>
${p.stock > 0 ? '有货' : '缺货'}

<%-- 图片 --%>
<img src="${ctx}/images/products/${p.image}" alt="<c:out value='${p.name}'/>">

<%-- 属性里拼接 --%>
<a href="${ctx}/category.jsp?cat=${p.category}">
```

### 5. 购物车页面（cart.jsp）用 CartItemVO

```jsp
<%
    Cart cart = (Cart) session.getAttribute("cart");
    List<CartItemVO> lines = new ArrayList<CartItemVO>();
    BigDecimal total = BigDecimal.ZERO;
    if (cart != null) {
        for (Map.Entry<Integer, Integer> e : cart.getItems().entrySet()) {
            Product p = productDao.findById(e.getKey());
            if (p != null) {
                CartItemVO line = new CartItemVO(p, e.getValue());
                lines.add(line);
                total = total.add(line.getSubtotal());
            }
        }
    }
    request.setAttribute("lines", lines);
    request.setAttribute("total", total);
%>
...
<c:forEach items="${lines}" var="item">
  <img src="${ctx}/images/products/${item.product.image}">
  <c:out value="${item.product.name}"/>
  <span class="price">¥${item.subtotal}</span>
  <input name="qty" value="${item.qty}">
</c:forEach>
<span class="summary__total">¥${total}</span>
```

### 6. 转义

`${}` 输出**不会**自动转义 HTML，所以用户可控的文本（商品名、收货人、备注、搜索词）一律用 `<c:out value="..."/>`，
它默认 `escapeXml="true"`，能替代原来的 `Web.h()`。写死的文案直接用 `${}` 没关系。

### 7. 保持外观不变

只换「输出方式」，不要动 HTML 结构、class 名、布局。改完页面必须和改之前长得一模一样。

## 验收标准

1. `bash deploy.sh` 部署成功
2. `bash tools/check.sh` 全部 24 项通过
3. 每个改过的文件：`grep -c '<%=' 文件` 结果为 0（`<%@` 和 `<%--` 不算）
4. 页面视觉与改造前一致，无乱码、无空白、无 `javax.el` 报错
5. 页面源码里能看到 `${...}` 和 `<c:forEach>` 痕迹（老师检查点）

## 常见坑

- **忘记 setAttribute**：EL 取不到值会显示空白，排查先看 scriptlet 有没有 `request.setAttribute`
- **属性名大小写**：`${p.name}` 对应 `getName()`，不是 `Name`
- **`${p.price}` 输出 99.00**：BigDecimal 正常；如果要保留两位小数就用 `${p.price}` 别用 fmt
- **JSTL 报错 `无法在web.xml或使用此应用程序部署的jar文件中解析绝对uri`**：确认 `WEB-INF/lib/jstl-1.2.jar` 存在且 Tomcat 已重启
- 改完 JSP 不需要编译 Java，`bash deploy.sh` 会顺带编译；只改 JSP 也可以直接刷新（Tomcat 会重编译）