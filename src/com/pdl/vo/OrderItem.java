package com.pdl.vo;

/** 订单明细 */
public class OrderItem {

    private int id;
    private int orderId;
    private int productId;
    private String productName;
    private String image;
    private java.math.BigDecimal price;
    private int qty;

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getOrderId() {
        return orderId;
    }

    public void setOrderId(int orderId) {
        this.orderId = orderId;
    }

    public int getProductId() {
        return productId;
    }

    public void setProductId(int productId) {
        this.productId = productId;
    }

    public String getProductName() {
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }

    public String getImage() {
        return image;
    }

    public void setImage(String image) {
        this.image = image;
    }

    public java.math.BigDecimal getPrice() {
        return price;
    }

    public void setPrice(java.math.BigDecimal price) {
        this.price = price;
    }

    public int getQty() {
        return qty;
    }

    public void setQty(int qty) {
        this.qty = qty;
    }

    /** 小计 */
    public java.math.BigDecimal getSubtotal() {
        if (price == null) {
            return java.math.BigDecimal.ZERO;
        }
        return price.multiply(java.math.BigDecimal.valueOf(qty));
    }
}