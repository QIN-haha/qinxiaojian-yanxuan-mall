# 秦小建严选 · JavaWeb 电商平台

JAVA+WEB 应用开发课程作业（第二套）。基于 JSP + Servlet + JavaBean + JDBC 的传统 JavaWeb 电商平台，使用 Tomcat 9 部署、MySQL 8 存储数据，前台采用原生 HTML、CSS 与 JavaScript。

## 功能范围

- 前台：首页、商品分类、商品列表与详情、搜索、购物车、结算下单、订单查询、个人中心
- 后台：管理员登录、经营看板、商品管理、订单管理、库存出入库、用户管理
- 下单使用数据库事务，订单主表、订单明细与库存扣减在同一连接内提交或回滚

## 目录结构

| 目录 | 内容 |
| --- | --- |
| `src` | Java 源码（Servlet、DAO、JavaBean、工具类） |
| `web` | JSP 页面、样式、脚本与静态资源 |
| `sql` | MySQL 建库与演示数据脚本 |
| `lib-provided` | 编译期使用的 Servlet、JSP、EL API |
| `tools` | 辅助脚本 |
| `build.bat` / `build.sh` | 编译与打包脚本 |
| `deploy.bat` / `deploy.sh` | 部署到 Tomcat 的脚本 |

## 运行环境

- JDK 1.8
- Tomcat 9.x
- MySQL 8.x

## 快速开始

1. 在 MySQL 中执行 `sql` 目录下的建库脚本
2. 按本机环境修改数据库连接配置
3. 执行 `build.bat` 编译，或直接执行 `deploy.bat` 部署到 Tomcat
4. 浏览器访问 `http://localhost:8080/pdl/`

后台管理员入口为 `/pdl/admin/login.jsp`，演示账号见 `IDE打开说明.txt`。

## 说明

- 支付环节为模拟流程，未接入真实支付渠道
- 商品图片为本地静态资源，不依赖外部图片服务
- 本项目为课程作业，仅用于教学与演示

