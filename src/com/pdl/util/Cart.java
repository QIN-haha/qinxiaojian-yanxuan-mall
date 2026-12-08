package com.pdl.util;

import java.io.Serializable;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 购物车：放在 session 里，只存「商品 id -> 数量」。
 * 价格一律在结算时从数据库重新取，避免客户端篡改。
 */
public class Cart implements Serializable {

    private static final long serialVersionUID = 1L;

    private final Map<Integer, Integer> items = new LinkedHashMap<Integer, Integer>();

    public void add(int productId, int qty) {
        if (qty <= 0) {
            return;
        }
        Integer old = items.get(productId);
        items.put(productId, (old == null ? 0 : old) + qty);
    }

    /** 直接设置数量，<=0 视为删除 */
    public void set(int productId, int qty) {
        if (qty <= 0) {
            items.remove(productId);
        } else {
            items.put(productId, qty);
        }
    }

    public void remove(int productId) {
        items.remove(productId);
    }

    public void clear() {
        items.clear();
    }

    public Map<Integer, Integer> getItems() {
        return items;
    }

    public boolean isEmpty() {
        return items.isEmpty();
    }

    /** 商品种类数 */
    public int getKindCount() {
        return items.size();
    }

    /** 商品总件数 */
    public int getQtyCount() {
        int n = 0;
        for (Integer q : items.values()) {
            n += q;
        }
        return n;
    }
}