package com.pdl.dao;

import com.pdl.vo.Product;
import com.pdl.util.DBUtil;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/** 商品数据访问：增 / 删 / 改 / 查 + 库存出入库 */
public class ProductDao {

    /* ------------------------- 行映射 ------------------------- */
    private Product map(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setId(rs.getInt("id"));
        p.setName(rs.getString("name"));
        p.setSubtitle(rs.getString("subtitle"));
        p.setCategory(rs.getString("category"));
        p.setPrice(rs.getBigDecimal("price"));
        p.setOriginPrice(rs.getBigDecimal("origin_price"));
        p.setStock(rs.getInt("stock"));
        p.setSales(rs.getInt("sales"));
        p.setImage(rs.getString("image"));
        p.setBadge(rs.getString("badge"));
        p.setDescription(rs.getString("description"));
        p.setStatus(rs.getInt("status"));
        p.setCreatedAt(rs.getString("created_at"));
        return p;
    }

    /* ------------------------- 查询 ------------------------- */

    /**
     * 条件查询。
     *
     * @param category 分类编码，null/空 表示全部
     * @param keyword  关键词，匹配名称或卖点
     * @param status   1 只查上架，null 表示全部（后台用）
     */
    public List<Product> query(String category, String keyword, Integer status, String orderBy, int offset, int limit) {
        StringBuilder sql = new StringBuilder("SELECT * FROM product WHERE 1=1");
        List<Object> args = new ArrayList<Object>();

        if (category != null && !category.trim().isEmpty()) {
            sql.append(" AND category = ?");
            args.add(category.trim());
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (name LIKE ? OR subtitle LIKE ?)");
            String like = "%" + keyword.trim() + "%";
            args.add(like);
            args.add(like);
        }
        if (status != null) {
            sql.append(" AND status = ?");
            args.add(status);
        }

        if (orderBy == null || orderBy.isEmpty()) {
            orderBy = "id ASC";
        }
        sql.append(" ORDER BY ").append(orderBy).append(" LIMIT ?, ?");
        args.add(offset);
        args.add(limit);

        List<Product> list = new ArrayList<Product>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql.toString());
            for (int i = 0; i < args.size(); i++) {
                ps.setObject(i + 1, args.get(i));
            }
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

    public int count(String category, String keyword, Integer status) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM product WHERE 1=1");
        List<Object> args = new ArrayList<Object>();
        if (category != null && !category.trim().isEmpty()) {
            sql.append(" AND category = ?");
            args.add(category.trim());
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (name LIKE ? OR subtitle LIKE ?)");
            String like = "%" + keyword.trim() + "%";
            args.add(like);
            args.add(like);
        }
        if (status != null) {
            sql.append(" AND status = ?");
            args.add(status);
        }
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql.toString());
            for (int i = 0; i < args.size(); i++) {
                ps.setObject(i + 1, args.get(i));
            }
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

    public Product findById(int id) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT * FROM product WHERE id = ?");
            ps.setInt(1, id);
            rs = ps.executeQuery();
            if (rs.next()) {
                return map(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return null;
    }

    /** 顾客端按 id 查询，只返回上架商品 */
    public Product findOnSaleById(int id) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT * FROM product WHERE id = ? AND status = 1");
            ps.setInt(1, id);
            rs = ps.executeQuery();
            if (rs.next()) {
                return map(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return null;
    }

    public List<Product> hot(int limit) {
        return query(null, null, 1, "sales DESC, id ASC", 0, limit);
    }

    public List<Product> byCategory(String category, int limit) {
        return query(category, null, 1, "sales DESC, id ASC", 0, limit);
    }

    /* ------------------------- 增删改（后台） ------------------------- */

    public int insert(Product p) {
        String sql = "INSERT INTO product(name, subtitle, category, price, origin_price, stock, sales, image, badge, description, status) "
                + "VALUES(?,?,?,?,?,?,?,?,?,?,?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, p.getName());
            ps.setString(2, p.getSubtitle());
            ps.setString(3, p.getCategory());
            ps.setBigDecimal(4, p.getPrice());
            ps.setBigDecimal(5, p.getOriginPrice());
            ps.setInt(6, p.getStock());
            ps.setInt(7, p.getSales());
            ps.setString(8, p.getImage());
            ps.setString(9, p.getBadge());
            ps.setString(10, p.getDescription());
            ps.setInt(11, p.getStatus());
            ps.executeUpdate();
            rs = ps.getGeneratedKeys();
            if (rs.next()) {
                int id = rs.getInt(1);
                // 入库流水
                logStock(conn, id, p.getName(), p.getStock(), 0, p.getStock(), "admin", "新建商品入库");
                return id;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return -1;
    }

    public boolean update(Product p) {
        String sql = "UPDATE product SET name=?, subtitle=?, category=?, price=?, origin_price=?, image=?, badge=?, description=?, status=? WHERE id=?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, p.getName());
            ps.setString(2, p.getSubtitle());
            ps.setString(3, p.getCategory());
            ps.setBigDecimal(4, p.getPrice());
            ps.setBigDecimal(5, p.getOriginPrice());
            ps.setString(6, p.getImage());
            ps.setString(7, p.getBadge());
            ps.setString(8, p.getDescription());
            ps.setInt(9, p.getStatus());
            ps.setInt(10, p.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(ps, conn);
        }
        return false;
    }

    /** 删除（出库）：连同库存流水一起删掉，订单明细保留商品名快照 */
    public boolean delete(int id) {
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            ps = conn.prepareStatement("DELETE FROM stock_log WHERE product_id = ?");
            ps.setInt(1, id);
            ps.executeUpdate();
            ps.close();
            ps = conn.prepareStatement("DELETE FROM product WHERE id = ?");
            ps.setInt(1, id);
            int n = ps.executeUpdate();
            conn.commit();
            return n > 0;
        } catch (SQLException e) {
            try {
                if (conn != null) {
                    conn.rollback();
                }
            } catch (SQLException ignored) {
            }
            e.printStackTrace();
        } finally {
            DBUtil.close(ps, conn);
        }
        return false;
    }

    /* ------------------------- 库存出入库（作业4 核心） ------------------------- */

    /**
     * 调整库存：正数入库、负数出库。带事务 + 流水记录。
     *
     * @return 调整后的库存，失败返回 -1
     */
    public int changeStock(int productId, int delta, String operator, String remark) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);

            ps = conn.prepareStatement("SELECT stock, name FROM product WHERE id = ? FOR UPDATE");
            ps.setInt(1, productId);
            rs = ps.executeQuery();
            if (!rs.next()) {
                conn.rollback();
                return -1;
            }
            int before = rs.getInt("stock");
            String name = rs.getString("name");
            int after = before + delta;
            if (after < 0) {
                conn.rollback();
                return -1;
            }
            rs.close();
            ps.close();

            ps = conn.prepareStatement("UPDATE product SET stock = ? WHERE id = ?");
            ps.setInt(1, after);
            ps.setInt(2, productId);
            ps.executeUpdate();
            ps.close();

            logStock(conn, productId, name, delta, before, after, operator, remark);
            conn.commit();
            return after;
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

    private void logStock(Connection conn, int productId, String name, int change, int before, int after,
                          String operator, String remark) throws SQLException {
        PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO stock_log(product_id, product_name, type, change_qty, before_qty, after_qty, operator, remark) VALUES(?,?,?,?,?,?,?,?)");
        ps.setInt(1, productId);
        ps.setString(2, name);
        ps.setString(3, change >= 0 ? "in" : "out");
        ps.setInt(4, Math.abs(change));
        ps.setInt(5, before);
        ps.setInt(6, after);
        ps.setString(7, operator);
        ps.setString(8, remark);
        ps.executeUpdate();
        ps.close();
    }

    /** 最近库存流水 */
    public List<java.util.Map<String, Object>> stockLogs(int limit) {
        List<java.util.Map<String, Object>> list = new ArrayList<java.util.Map<String, Object>>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT * FROM stock_log ORDER BY id DESC LIMIT ?");
            ps.setInt(1, limit);
            rs = ps.executeQuery();
            while (rs.next()) {
                java.util.Map<String, Object> m = new java.util.LinkedHashMap<String, Object>();
                m.put("id", rs.getInt("id"));
                m.put("productId", rs.getInt("product_id"));
                m.put("productName", rs.getString("product_name"));
                m.put("type", rs.getString("type"));
                m.put("changeQty", rs.getInt("change_qty"));
                m.put("beforeQty", rs.getInt("before_qty"));
                m.put("afterQty", rs.getInt("after_qty"));
                m.put("operator", rs.getString("operator"));
                m.put("remark", rs.getString("remark"));
                m.put("createdAt", rs.getString("created_at"));
                list.add(m);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return list;
    }

    /** 各分类商品数（首页导航用） */
    public java.util.Map<String, Integer> countByCategory() {
        java.util.Map<String, Integer> map = new java.util.LinkedHashMap<String, Integer>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT category, COUNT(*) c FROM product WHERE status = 1 GROUP BY category");
            rs = ps.executeQuery();
            while (rs.next()) {
                map.put(rs.getString("category"), rs.getInt("c"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return map;
    }

    public BigDecimal totalSalesAmount() {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT IFNULL(SUM(total), 0) FROM orders");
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
