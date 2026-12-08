package com.pdl.vo;

import java.math.BigDecimal;

/**
 * 购物车行 VO：商品 + 数量 + 小计。
 * 页面用 EL 直接取：${item.product.name} / ${item.qty} / ${item.subtotal}
 */
public class CartItemVO {

    private Product product;
    private int qty;

    public CartItemVO() {
    }

    public CartItemVO(Product product, int qty) {
        this.product = product;
        this.qty = qty;
    }

    public Product getProduct() {
        return product;
    }

    public void setProduct(Product product) {
        this.product = product;
    }

    public int getQty() {
        return qty;
    }

    public void setQty(int qty) {
        this.qty = qty;
    }

    /** 小计 = 单价 × 数量 */
    public BigDecimal getSubtotal() {
        if (product == null || product.getPrice() == null) {
            return BigDecimal.ZERO;
        }
        return product.getPrice().multiply(BigDecimal.valueOf(qty));
    }

    /** 是否还有货（库存 >= 数量） */
    public boolean isEnough() {
        return product != null && product.getStock() >= qty;
    }
}
