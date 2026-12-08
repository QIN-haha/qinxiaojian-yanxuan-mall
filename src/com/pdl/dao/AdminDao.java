package com.pdl.dao;

import com.pdl.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;

/** 后台管理员登录校验 */
public class AdminDao {

    /**
     * 校验账号密码。
     *
     * @return 通过返回管理员信息（id/username/realName），否则 null
     */
    public Map<String, Object> check(String username, String password) {
        if (username == null || password == null) {
            return null;
        }
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT id, username, real_name FROM admin WHERE username = ? AND password = ?");
            ps.setString(1, username.trim());
            ps.setString(2, password);
            rs = ps.executeQuery();
            if (rs.next()) {
                Map<String, Object> m = new LinkedHashMap<String, Object>();
                m.put("id", rs.getInt("id"));
                m.put("username", rs.getString("username"));
                m.put("realName", rs.getString("real_name"));
                return m;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, ps, conn);
        }
        return null;
    }
}