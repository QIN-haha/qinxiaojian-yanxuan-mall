package com.pdl.dao;

import com.pdl.vo.Order;
import com.pdl.vo.OrderItem;
import com.pdl.util.DBUtil;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 订单数据访问：下单（事务扣库存）、订单查询、状态修改 */
public class OrderDao {

    /**
     * 创建订单：写主表 + 明细 + 扣库存 + 加销量，全部在一个事务里。
     *
     * @return 订单 id，失败返回 -1
     */
    public int create(Order order, List<OrderItem> items) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            ps = conn.prepareStatement(
                    "INSERT INTO orders(order_no, receiver, phone, address, total, status, remark) VALUES(?,?,?,?,?,?,?)",
                    Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, order.getOrderNo());
            ps.setString(2, order.getReceiver());
            ps.setString(3, order.getPhone());
            ps.setString(4, order.getAddress());
            ps.setBigDecimal(5, order.getTotal());
            ps.setString(6, order.getStatus() == null ? "待发货" : order.getStatus());
            ps.setString(7, order.getRemark());
            ps.executeUpdate();
            rs = ps.getGeneratedKeys();
            if (!rs.next()) {
                conn.rollback();
                return -1;
            }
            int orderId = rs.getInt(1);
            rs.close();
            ps.close();

            for (OrderItem it : items) {
                ps = conn.prepareStatement(
                        "INSERT INTO order_item(order_id, product_id, product_name, image, price, qty) VALUES(?,?,?,?,?,?)");
                ps.setInt(1, orderId);
                ps.setInt(2, it.getProductId());
                ps.setString(3, it.getProductName());
                ps.setString(4, it.getImage());
                ps.setBigDecimal(5, it.getPrice());
                ps.setInt(6, it.getQty());
                ps.executeUpdate();
                ps.close();

                // 扣库存（库存不足则整单回滚）
                ps = conn.prepareStatement(
                        "UPDATE product SET stock = stock - ?, sales = sales + ? WHERE id = ? AND status = 1 AND stock >= ?");
                ps.setInt(1, it.getQty());
                ps.setInt(2, it.getQty());
                ps.setInt(3, it.getProductId());
                ps.setInt(4, it.getQty());
                int n = ps.executeUpdate();
                ps.close();
                if (n == 0) {
                    conn.rollback();
                    return -1;
                }
            }

            conn.commit();
            return orderId;
        } catch (SQLException e) {
            try {
                if (conn != null) {
                    conn.rollback();
                }
            } catch (SQLException ignored) {
            }
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return -1;
    }

    public List<Order> query(int offset, int limit) {
        List<Order> list = new ArrayList<Order>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT * FROM orders ORDER BY id DESC LIMIT ?, ?");
            ps.setInt(1, offset);
            ps.setInt(2, limit);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(map(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return list;
    }

    public int count() {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT COUNT(*) FROM orders");
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return 0;
    }

    public Order findById(int id) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT * FROM orders WHERE id = ?");
            ps.setInt(1, id);
            rs = ps.executeQuery();
            if (rs.next()) {
                Order o = map(rs);
                o.setItems(itemsOf(conn, id));
                return o;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return null;
    }

    private List<OrderItem> itemsOf(Connection conn, int orderId) throws SQLException {
        List<OrderItem> items = new ArrayList<OrderItem>();
        PreparedStatement ps = conn.prepareStatement("SELECT * FROM order_item WHERE order_id = ? ORDER BY id");
        ps.setInt(1, orderId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            OrderItem it = new OrderItem();
            it.setId(rs.getInt("id"));
            it.setOrderId(orderId);
            it.setProductId(rs.getInt("product_id"));
            it.setProductName(rs.getString("product_name"));
            it.setImage(rs.getString("image"));
            it.setPrice(rs.getBigDecimal("price"));
            it.setQty(rs.getInt("qty"));
            items.add(it);
        }
        DBUtil.close(rs, ps);
        return items;
    }

    /** 给订单列表批量装明细（避免页面里 N+1 查询） */
    public Map<Integer, List<OrderItem>> itemsByOrders(List<Order> orders) {
        Map<Integer, List<OrderItem>> map = new LinkedHashMap<Integer, List<OrderItem>>();
        if (orders.isEmpty()) {
            return map;
        }
        StringBuilder sb = new StringBuilder();
        for (Order o : orders) {
            if (sb.length() > 0) {
                sb.append(',');
            }
            sb.append(o.getId());
        }
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT * FROM order_item WHERE order_id IN (" + sb + ") ORDER BY id");
            rs = ps.executeQuery();
            while (rs.next()) {
                OrderItem it = new OrderItem();
                it.setId(rs.getInt("id"));
                it.setOrderId(rs.getInt("order_id"));
                it.setProductId(rs.getInt("product_id"));
                it.setProductName(rs.getString("product_name"));
                it.setImage(rs.getString("image"));
                it.setPrice(rs.getBigDecimal("price"));
                it.setQty(rs.getInt("qty"));
                List<OrderItem> bucket = map.get(it.getOrderId());
                if (bucket == null) {
                    bucket = new ArrayList<OrderItem>();
                    map.put(it.getOrderId(), bucket);
                }
                bucket.add(it);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return map;
    }

    public boolean updateStatus(int id, String status) {
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("UPDATE orders SET status = ? WHERE id = ?");
            ps.setString(1, status);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(ps, conn);
        }
        return false;
    }

    private Order map(ResultSet rs) throws SQLException {
        Order o = new Order();
        o.setId(rs.getInt("id"));
        o.setOrderNo(rs.getString("order_no"));
        o.setReceiver(rs.getString("receiver"));
        o.setPhone(rs.getString("phone"));
        o.setAddress(rs.getString("address"));
        o.setTotal(rs.getBigDecimal("total"));
        o.setStatus(rs.getString("status"));
        o.setRemark(rs.getString("remark"));
        o.setCreatedAt(rs.getString("created_at"));
        return o;
    }

    /** 后台首页统计 */
    public Map<String, Object> stats() {
        Map<String, Object> m = new LinkedHashMap<String, Object>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT COUNT(*) c, IFNULL(SUM(total),0) s FROM orders");
            rs = ps.executeQuery();
            if (rs.next()) {
                m.put("orderCount", rs.getInt("c"));
                m.put("amount", rs.getBigDecimal("s"));
            }
            rs.close();
            ps.close();
            ps = conn.prepareStatement("SELECT IFNULL(SUM(stock),0) FROM product");
            rs = ps.executeQuery();
            if (rs.next()) {
                m.put("stockTotal", rs.getInt(1));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return m;
    }

    /** 今日订单数 */
    public int todayCount() {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT COUNT(*) FROM orders WHERE DATE(created_at) = CURDATE()");
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return 0;
    }

    public BigDecimal todayAmount() {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT IFNULL(SUM(total),0) FROM orders WHERE DATE(created_at) = CURDATE()");
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getBigDecimal(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return BigDecimal.ZERO;
    }
}
