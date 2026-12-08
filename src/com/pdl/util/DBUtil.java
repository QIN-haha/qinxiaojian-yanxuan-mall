package com.pdl.util;

import java.io.InputStream;
import java.io.InputStreamReader;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Properties;

/**
 * JDBC 工具类。
 *
 * 连接参数优先级：JVM 参数(-Dpdl.db.url=...) > WEB-INF/classes/db.properties > 内置默认值。
 * 换机器/换密码时只改 db.properties，不用重新编译。
 */
public final class DBUtil {

    private static String url;
    private static String user;
    private static String password;
    private static String driver;
    private static String initError = "";

    static {
        Properties prop = new Properties();
        try (InputStream in = DBUtil.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                prop.load(new InputStreamReader(in, "UTF-8"));
            }
        } catch (Exception e) {
            initError = e.getMessage();
        }

        url = System.getProperty("pdl.db.url", prop.getProperty("url",
                "jdbc:mysql://127.0.0.1:3306/pdl_mall?useUnicode=true&characterEncoding=utf8"
                        + "&useSSL=false&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true"));
        user = System.getProperty("pdl.db.user", prop.getProperty("user", "root"));
        password = System.getProperty("pdl.db.password", prop.getProperty("password", "123456"));
        driver = prop.getProperty("driver", "com.mysql.cj.jdbc.Driver");

        try {
            Class.forName(driver);
        } catch (ClassNotFoundException e) {
            initError = "找不到 JDBC 驱动：" + driver + "，请确认 WEB-INF/lib 下有 mysql-connector-j jar";
        }
    }

    private DBUtil() {
    }

    /** 取得数据库连接 */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, user, password);
    }

    /** 连接是否可用（给首页健康检查用） */
    public static boolean isReady() {
        try (Connection c = getConnection()) {
            return c != null && !c.isClosed();
        } catch (Exception e) {
            return false;
        }
    }

    public static String getInitError() {
        return initError;
    }

    public static String getUrlForDisplay() {
        int q = url.indexOf('?');
        return (q > 0 ? url.substring(0, q) : url).replace("jdbc:mysql://", "");
    }

    public static String getUser() {
        return user;
    }

    /** 安静地关闭资源 */
    public static void close(AutoCloseable... items) {
        for (AutoCloseable item : items) {
            if (item != null) {
                try {
                    item.close();
                } catch (Exception ignored) {
                    // ignore
                }
            }
        }
    }
}