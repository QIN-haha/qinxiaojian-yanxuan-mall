package com.pdl.admin;

import java.io.IOException;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * 后台登录拦截器：/admin/* 下除了登录页、登录处理、退出，其余页面必须登录。
 * 对应作业3「要求输入用户名&密码登录」。
 */
public class AdminFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String ctx = req.getContextPath();
        String uri = req.getRequestURI();
        String path = uri.substring(ctx.length());

        // 放行：登录页、登录处理、退出
        if (path.equals("/admin/login.jsp")
                || path.equals("/admin/do_login.jsp")
                || path.equals("/admin/logout.jsp")) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = req.getSession(false);
        Object user = session == null ? null : session.getAttribute("adminUser");

        if (user == null) {
            resp.sendRedirect(ctx + "/admin/login.jsp?need=1");
            return;
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}