package com.pdl.util;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import java.awt.Desktop;
import java.net.URI;
import java.sql.Driver;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Enumeration;

/**
 * 开发辅助：应用启动完成后自动打开浏览器。
 *
 * 默认不生效，只有 JVM 参数里显式开启才会动作：
 *     -Dpdl.openBrowser=true
 * 可选自定义地址：
 *     -Dpdl.openBrowserUrl=http://localhost:8080/pdl/
 *
 * 正式部署到 Tomcat（不带这个参数）时，本类什么都不做，不影响网站。
 */
public class BootListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        if (!"true".equalsIgnoreCase(System.getProperty("pdl.openBrowser"))) {
            return;
        }
        final String url = System.getProperty("pdl.openBrowserUrl", "http://localhost:8080/pdl/");

        // 延迟一小会儿，等 Tomcat 把端口和上下文都准备好
        Thread t = new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    Thread.sleep(2000L);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                    return;
                }
                try {
                    if (Desktop.isDesktopSupported()) {
                        Desktop.getDesktop().browse(new URI(url));
                    }
                } catch (Exception ignore) {
                    // 没有图形界面 / 没有默认浏览器时静默跳过
                }
            }
        });
        t.setDaemon(true);
        t.start();
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        // 停止 MySQL 驱动的清理线程，并注销本应用加载的 JDBC 驱动，
        // 避免 Tomcat 热部署时提示驱动和线程未释放。
        try {
            Class<?> cleanup = Class.forName("com.mysql.cj.jdbc.AbandonedConnectionCleanupThread");
            cleanup.getMethod("checkedShutdown").invoke(null);
        } catch (Exception ignore) {
            // 使用其他 JDBC 驱动时无需处理
        }
        Enumeration<Driver> drivers = DriverManager.getDrivers();
        while (drivers.hasMoreElements()) {
            Driver driver = drivers.nextElement();
            if (driver.getClass().getClassLoader() == getClass().getClassLoader()) {
                try {
                    DriverManager.deregisterDriver(driver);
                } catch (SQLException ignore) {
                    // 驱动可能已被容器注销
                }
            }
        }
    }
}
