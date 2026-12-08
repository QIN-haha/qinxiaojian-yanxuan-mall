package com.pdl.util;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 页面小工具：HTML 转义、金额格式化、参数解析、分类名、订单号生成。
 */
public final class Web {

    /** 分类编码 -> 中文名（顺序即首页导航顺序） */
    public static final Map<String, String> CATEGORIES = new LinkedHashMap<String, String>();

    static {
        CATEGORIES.put("plush", "玩偶周边");
        CATEGORIES.put("specialty", "河南特产");
        CATEGORIES.put("fresh", "生鲜熟食");
        CATEGORIES.put("home", "家居日用");
        CATEGORIES.put("beauty", "美妆个护");
        CATEGORIES.put("snack", "零食饮料");
    }

    private Web() {
    }

    public static String categoryName(String code) {
        String name = CATEGORIES.get(code);
        return name == null ? "全部商品" : name;
    }

    /** HTML 转义，防止用户输入把页面弄坏 */
    public static String h(String s) {
        if (s == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder(s.length() + 16);
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '<': sb.append("&lt;"); break;
                case '>': sb.append("&gt;"); break;
                case '&': sb.append("&amp;"); break;
                case '"': sb.append("&quot;"); break;
                case '\'': sb.append("&#39;"); break;
                default: sb.append(c);
            }
        }
        return sb.toString();
    }

    /** 金额显示：158.9 -> 158.90 */
    public static String money(BigDecimal v) {
        if (v == null) {
            return "0.00";
        }
        return v.setScale(2, RoundingMode.HALF_UP).toPlainString();
    }

    public static String money(double v) {
        return money(BigDecimal.valueOf(v));
    }

    /** 安全取 int，失败返回默认值 */
    public static int toInt(String s, int def) {
        if (s == null || s.trim().isEmpty()) {
            return def;
        }
        try {
            return Integer.parseInt(s.trim());
        } catch (NumberFormatException e) {
            return def;
        }
    }

    public static BigDecimal toDecimal(String s, BigDecimal def) {
        if (s == null || s.trim().isEmpty()) {
            return def;
        }
        try {
            return new BigDecimal(s.trim());
        } catch (NumberFormatException e) {
            return def;
        }
    }

    /** 订单号：PDL + 时间 + 3 位随机 */
    public static String newOrderNo() {
        String t = new SimpleDateFormat("yyyyMMddHHmmss").format(new Date());
        int r = 100 + (int) (Math.random() * 900);
        return "PDL" + t + r;
    }

    public static String now() {
        return new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date());
    }

    /** 摘要截断（列表页一句话卖点） */
    public static String cut(String s, int max) {
        if (s == null) {
            return "";
        }
        return s.length() <= max ? s : s.substring(0, max) + "…";
    }
}