<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="java.util.*, java.math.BigDecimal, com.pdl.vo.*, com.pdl.dao.*, com.pdl.util.*" %>
<%--
  秦小建严选 · 购物车 / 结算下单
  GET  action=add   加购（fetch 请求只返回购物车总件数纯文本）
  GET  action=set   改数量（qty<=0 视为删除，超过库存自动压到库存上限）
  GET  action=remove 删除一件
  GET  action=clear 清空
  POST action=submit 提交订单：校验 → 取数据库价格 → OrderDao.create() 事务写单+扣库存 → 清空购物车 → order_ok.jsp
  页面输出全部走 EL：购物车行由 com.pdl.vo.CartItemVO 组装成 List<CartItemVO>，再用 <c:forEach> 遍历。
--%>
<%!
    /* 去首尾空格并截断，防止超长输入（下单参数清洗，和页面输出无关） */
    private String trimTo(String s, int max) {
        if (s == null) {
            return "";
        }
        s = s.trim();
        return s.length() > max ? s.substring(0, max) : s;
    }
%>
<%
    request.setCharacterEncoding("UTF-8");

    String ctx = request.getContextPath();
    ProductDao productDao = new ProductDao();
    OrderDao orderDao = new OrderDao();

    Cart cart = (Cart) session.getAttribute("cart");
    if (cart == null) {
        cart = new Cart();
        session.setAttribute("cart", cart);
    }

    String action = request.getParameter("action");
    if (action == null) {
        action = "list";
    }
    action = action.trim();

    String xhr = request.getHeader("X-Requested-With");
    boolean isFetch = xhr != null && "fetch".equalsIgnoreCase(xhr.trim());
    boolean isPost = "POST".equalsIgnoreCase(request.getMethod());

    /* 结算表单回填值（submit 失败时保留用户输入） */
    String receiver = "";
    String phone = "";
    String address = "";
    String remark = "";
    String err = null;

    /* ============ 1. 加购 ============ */
    if ("add".equals(action)) {
        int pid = Web.toInt(request.getParameter("id"), 0);
        int qty = Web.toInt(request.getParameter("qty"), 1);
        if (qty < 1) {
            qty = 1;
        }
        if (qty > 999) {
            qty = 999;
        }

        Product prod = pid > 0 ? productDao.findOnSaleById(pid) : null;
        if (prod == null) {
            if (isFetch) {
                response.setContentType("text/plain;charset=UTF-8");
                out.print("NOT_FOUND:" + cart.getQtyCount());
                out.flush();
                return;
            }
            response.sendRedirect(ctx + "/cart.jsp?msg=noprod");
            return;
        }
        if (prod.isSoldOut()) {
            if (isFetch) {
                response.setContentType("text/plain;charset=UTF-8");
                out.print("SOLD_OUT:" + cart.getQtyCount());
                out.flush();
                return;
            }
            response.sendRedirect(ctx + "/cart.jsp?msg=soldout");
            return;
        }

        Integer oldQty = cart.getItems().get(pid);
        int inCart = (oldQty == null) ? 0 : oldQty.intValue();
        int canAdd = prod.getStock() - inCart;
        if (canAdd <= 0) {
            // 已经加到库存上限
            if (isFetch) {
                response.setContentType("text/plain;charset=UTF-8");
                out.print("LIMIT:" + cart.getQtyCount());
                out.flush();
                return;
            }
            response.sendRedirect(ctx + "/cart.jsp?msg=limit");
            return;
        }
        boolean limited = qty > canAdd;
        if (limited) {
            qty = canAdd;
        }
        cart.add(pid, qty);

        if (isFetch) {
            // 异步加购返回状态和最新购物车件数，前端据此给出准确提示
            response.setContentType("text/plain;charset=UTF-8");
            out.print((limited ? "LIMIT:" : "OK:") + cart.getQtyCount());
            out.flush();
            return;
        }
        // 立即购买：加完直接跳到结算区
        if ("1".equals(request.getParameter("direct"))) {
            response.sendRedirect(ctx + "/cart.jsp?msg=added#checkout");
        } else {
            response.sendRedirect(ctx + "/cart.jsp?msg=added");
        }
        return;
    }

    /* ============ 2. 改数量 ============ */
    if ("set".equals(action)) {
        int pid = Web.toInt(request.getParameter("id"), 0);
        int qty = Web.toInt(request.getParameter("qty"), 1);
        Product prod = pid > 0 ? productDao.findOnSaleById(pid) : null;
        if (prod == null) {
            cart.remove(pid);
            response.sendRedirect(ctx + "/cart.jsp?msg=noprod");
            return;
        }
        if (qty <= 0) {
            cart.remove(pid);
            response.sendRedirect(ctx + "/cart.jsp?msg=removed");
            return;
        }
        if (prod.isSoldOut()) {
            cart.remove(pid);
            response.sendRedirect(ctx + "/cart.jsp?msg=soldout");
            return;
        }
        if (qty > prod.getStock()) {
            qty = prod.getStock();
            cart.set(pid, qty);
            response.sendRedirect(ctx + "/cart.jsp?msg=limit");
            return;
        }
        cart.set(pid, qty);
        response.sendRedirect(ctx + "/cart.jsp?msg=set");
        return;
    }

    /* ============ 3. 删除一件 ============ */
    if ("remove".equals(action)) {
        int pid = Web.toInt(request.getParameter("id"), 0);
        cart.remove(pid);
        response.sendRedirect(ctx + "/cart.jsp?msg=removed");
        return;
    }

    /* ============ 4. 清空 ============ */
    if ("clear".equals(action)) {
        cart.clear();
        response.sendRedirect(ctx + "/cart.jsp?msg=cleared");
        return;
    }

    /* ============ 5. 提交订单（POST） ============ */
    if ("submit".equals(action) && isPost) {
        receiver = trimTo(request.getParameter("receiver"), 30);
        phone = trimTo(request.getParameter("phone"), 20);
        address = trimTo(request.getParameter("address"), 120);
        remark = trimTo(request.getParameter("remark"), 100);

        if (cart.isEmpty()) {
            err = "购物车是空的，先去挑点东西吧。";
        } else if (receiver.isEmpty()) {
            err = "收货人还没填，三胖不知道包裹该寄给谁。";
        } else if (phone.isEmpty()) {
            err = "手机号没填，快递小哥联系不上你。";
        } else if (!phone.matches("\\d{6,20}")) {
            err = "手机号看着不太对，填数字就行。";
        } else if (address.isEmpty()) {
            err = "收货地址还没填，包裹不知道往哪送。";
        }

        if (err == null) {
            List<OrderItem> items = new ArrayList<OrderItem>();
            BigDecimal total = BigDecimal.ZERO;
            int totalQty = 0;

            for (Map.Entry<Integer, Integer> entry : cart.getItems().entrySet()) {
                int pid = entry.getKey().intValue();
                int qty = (entry.getValue() == null) ? 0 : entry.getValue().intValue();
                if (qty <= 0) {
                    continue;
                }
                Product p = productDao.findOnSaleById(pid);
                if (p == null) {
                    err = "购物车里有件商品已经下架了，请先把它删掉。";
                    break;
                }
                if (p.getStock() < qty) {
                    err = "「" + p.getName() + "」库存只剩 " + p.getStock() + " 件，请把数量改小一点。";
                    break;
                }
                OrderItem it = new OrderItem();
                it.setProductId(p.getId());
                it.setProductName(p.getName());
                it.setImage(p.getImage());
                it.setPrice(p.getPrice());          // 价格以数据库为准，不信客户端
                it.setQty(qty);
                items.add(it);
                total = total.add(it.getSubtotal());
                totalQty += qty;
            }

            if (err == null && items.isEmpty()) {
                err = "购物车是空的，先去挑点东西吧。";
            }

            if (err == null) {
                Order order = new Order();
                order.setOrderNo(Web.newOrderNo());
                order.setReceiver(receiver);
                order.setPhone(phone);
                order.setAddress(address);
                order.setTotal(total);
                order.setStatus("待发货");
                order.setRemark(remark.isEmpty() ? null : remark);

                int orderId = orderDao.create(order, items);   // 事务：写订单 + 明细 + 扣库存
                if (orderId > 0) {
                    cart.clear();
                    session.setAttribute("pdl_last_no", order.getOrderNo());
                    session.setAttribute("pdl_last_total", total);
                    session.setAttribute("pdl_last_receiver", receiver);
                    session.setAttribute("pdl_last_kind", String.valueOf(items.size()));
                    session.setAttribute("pdl_last_qty", String.valueOf(totalQty));
                    response.sendRedirect(ctx + "/order_ok.jsp?no=" + java.net.URLEncoder.encode(order.getOrderNo(), "UTF-8"));
                    return;
                }
                err = "下单没成功：库存可能刚好被抢完了。购物车给你留着，过一会儿再试试。";
            }
        }
    }

    /* ============ 6. 提示条（msg 只做白名单映射，不直接输出用户输入） ============ */
    String flash = null;
    String flashType = "ok";
    String msg = request.getParameter("msg");
    if ("added".equals(msg)) {
        flash = "已经放进购物车啦，不满意随时退。";
    } else if ("set".equals(msg)) {
        flash = "数量已经更新。";
    } else if ("removed".equals(msg)) {
        flash = "已经把这件从购物车里拿掉了。";
    } else if ("cleared".equals(msg)) {
        flash = "购物车清空完毕，随时可以重新挑。";
    } else if ("soldout".equals(msg)) {
        flash = "这件商品暂时售罄了，补货了再喊你。";
        flashType = "warn";
    } else if ("noprod".equals(msg)) {
        flash = "商品不存在或已下架，已经帮你从购物车移除。";
        flashType = "err";
    } else if ("limit".equals(msg)) {
        flash = "最多只能买到现有库存那么多，数量已经帮你调好了。";
        flashType = "warn";
    }

    /* ============ 7. 组装购物车行 VO（下架商品顺手清理） ============ */
    List<CartItemVO> lines = new ArrayList<CartItemVO>();
    BigDecimal cartTotal = BigDecimal.ZERO;
    for (Integer pid : new ArrayList<Integer>(cart.getItems().keySet())) {
        Product p = productDao.findOnSaleById(pid.intValue());
        if (p == null) {
            cart.remove(pid.intValue());
            continue;
        }
        Integer q = cart.getItems().get(p.getId());
        int qty = (q == null) ? 0 : q.intValue();
        if (qty <= 0) {
            continue;
        }
        CartItemVO line = new CartItemVO(p, qty);       // 行 VO：商品 + 数量 + 小计
        lines.add(line);
        cartTotal = cartTotal.add(line.getSubtotal());
    }

    /* ============ 8. 放进作用域，交给 EL ============ */
    request.setAttribute("lines", lines);               // List<CartItemVO>
    request.setAttribute("total", cartTotal);           // BigDecimal
    request.setAttribute("flash", flash);
    request.setAttribute("flashType", flashType);
    request.setAttribute("err", err);
    request.setAttribute("receiver", receiver);
    request.setAttribute("phone", phone);
    request.setAttribute("address", address);
    request.setAttribute("remark", remark);
%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>购物车 · 秦小建严选</title>
  <link rel="icon" type="image/svg+xml" href="${ctx}/images/favicon.svg">
  <link rel="stylesheet" href="${ctx}/css/main.css">
</head>
<body>
<jsp:include page="/WEB-INF/jsp/header.jsp"/>

<main class="container">
  <nav class="crumb">
    <a href="${ctx}/index.jsp">首页</a><span>/</span>购物车
  </nav>

  <div class="page-head">
    <h1>购物车</h1>
    <p>
      <c:choose><c:when test="${empty lines}">还没挑东西，别急，慢慢看</c:when><c:otherwise>
      共 <b>${sessionScope.cart.kindCount}</b> 种、<b>${sessionScope.cart.qtyCount}</b> 件 · 不满意就退货，生鲜不新鲜直接退</c:otherwise></c:choose>
    </p>
  </div>

  <c:if test="${not empty flash}">
    <div class="alert alert--${flashType}"><span><c:out value="${flash}"/></span></div>
  </c:if>

  <%-- 下单校验 / 库存不足等错误，放在页面顶部，购物车空的时候也能看见 --%>
  <c:if test="${not empty err}">
    <div class="alert alert--err"><span><b>还没法下单：</b><c:out value="${err}"/></span></div>
  </c:if>

  <c:choose>
  <c:when test="${empty lines}">
    <%-- ---------- 边界：空购物车 ---------- --%>
    <div class="empty">
      <div class="empty__ico">🛒</div>
      <h3>购物车还是空的</h3>
      <p>
        去挑点东西吧：大胖玩偶、逍遥镇胡辣汤料、刚出炉的大列巴，都挺值得。<br>
        实在不知道买啥，看看销量榜，大家都买的一般不会错。
      </p>
      <a class="btn btn--primary" href="${ctx}/category.jsp">去逛逛</a>
      <a class="btn btn--ghost" href="${ctx}/category.jsp?sort=sales">看销量榜</a>
    </div>
  </c:when>
  <c:otherwise>

  <div class="cart-wrap">
    <%-- ---------- 左：商品列表 ---------- --%>
    <div class="cart-list">
      <c:forEach items="${lines}" var="item">
      <div class="cart-row">
        <a class="cart-row__img" href="${ctx}/detail.jsp?id=${item.product.id}">
          <img src="${ctx}/images/products/<c:out value='${item.product.image}'/>" alt="<c:out value='${item.product.name}'/>">
        </a>
        <div>
          <a class="cart-row__name" href="${ctx}/detail.jsp?id=${item.product.id}"><c:out value="${item.product.name}"/></a>
          <div class="cart-row__sub">
            单价 ¥${item.product.price} · 已售 ${item.product.sales}<c:if test="${item.product.stock <= 0}"> · <b style="color:#d94c3d">已售罄</b></c:if><c:if test="${item.product.stock > 0 and item.qty > item.product.stock}"> · <b style="color:#d94c3d">库存只剩 ${item.product.stock} 件</b></c:if>
          </div>
        </div>
        <div class="cart-row__price">¥${item.subtotal}</div>
        <form class="cart-row__qty" method="get" action="${ctx}/cart.jsp">
          <input type="hidden" name="action" value="set">
          <input type="hidden" name="id" value="${item.product.id}">
          <div class="qty" data-min="1" data-max="${item.product.stock > 0 ? item.product.stock : 1}" title="改完数量会自动更新">
            <button type="button" data-step="-1">−</button>
            <input name="qty" value="${item.qty}" inputmode="numeric" autocomplete="off" style="width:34px" onchange="this.form.submit()">
            <button type="button" data-step="1">+</button>
          </div>
        </form>
        <a class="cart-row__del" href="${ctx}/cart.jsp?action=remove&id=${item.product.id}" data-confirm="确定从购物车移除「<c:out value='${item.product.name}'/>」？">删除</a>
      </div>
      </c:forEach>

      <div class="cart-bar">
        <span>共 <b>${sessionScope.cart.qtyCount}</b> 件 · 满 99 免运费</span>
        <span style="display:flex;gap:8px;align-items:center">
          <a class="btn btn--sm btn--ghost" href="${ctx}/category.jsp">继续挑</a>
          <a class="btn btn--sm btn--danger" href="${ctx}/cart.jsp?action=clear" data-confirm="确定清空购物车吗？这一下就全没了。">清空购物车</a>
        </span>
      </div>
    </div>

    <%-- ---------- 右：合计 ---------- --%>
    <aside class="summary">
      <h3>结算信息</h3>
      <div class="summary__row"><span>商品种类</span><span>${sessionScope.cart.kindCount} 种</span></div>
      <div class="summary__row"><span>商品件数</span><span>${sessionScope.cart.qtyCount} 件</span></div>
      <div class="summary__row"><span>配送费</span><span>${total >= 99 ? '¥0.00（已免运费）' : '¥0.00（自提也免费）'}</span></div>
      <div class="summary__row"><span>优惠</span><span>-¥0.00</span></div>
      <div class="summary__total"><span>合计</span><b>¥${total}</b></div>
      <a class="btn btn--primary btn--block" href="#checkout">去结算</a>
      <p class="small muted" style="margin:12px 0 0">
        货到付款也行，当面验货再签收。<br>
        不满意就退货，拆了用了也能退。
      </p>
    </aside>
  </div>

  <%-- ---------- 收货信息 + 提交订单 ---------- --%>
  <section class="panel" id="checkout">
    <div class="panel__head">
      <h2>收货信息</h2>
      <span class="small muted">游客也能下单，不用注册</span>
    </div>
    <div class="panel__body">
      <form method="post" action="${ctx}/cart.jsp" data-guard>
        <input type="hidden" name="action" value="submit">
        <div class="form-grid">
          <div class="field">
            <label>收货人 <i>*</i></label>
            <input type="text" name="receiver" value="<c:out value='${receiver}'/>" maxlength="30" placeholder="怎么称呼你" required>
          </div>
          <div class="field">
            <label>手机号 <i>*</i></label>
            <input type="text" name="phone" value="<c:out value='${phone}'/>" maxlength="20" placeholder="快递小哥要打给你" required>
          </div>
          <div class="field field--full">
            <label>收货地址 <i>*</i></label>
            <input type="text" name="address" value="<c:out value='${address}'/>" maxlength="120" placeholder="省 / 市 / 区 / 街道门牌，越详细越好" required>
          </div>
          <div class="field field--full">
            <label>备注</label>
            <textarea name="remark" maxlength="100" placeholder="比如：放门口快递柜；晚上七点后在家；对花生过敏"><c:out value="${remark}"/></textarea>
          </div>
        </div>
        <button class="btn btn--primary" type="submit">提交订单 · 合计 ¥${total}</button>
      </form>

      <p class="small muted" style="margin:14px 0 0">
        下单后三胖会 24 小时内发出，河南省内一般次日送达。生鲜熟食走冷链，收到请尽快吃掉。
      </p>
    </div>
  </section>
  </c:otherwise>
  </c:choose>
</main>

<jsp:include page="/WEB-INF/jsp/footer.jsp"/>
</body>
</html>
