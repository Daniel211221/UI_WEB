package model;

public class Item {
    private Product product; // Tham chiếu đến class Product (Sản phẩm) của bạn
    private int quantity;    // Số lượng khách chọn mua
    private double price;    // Giá của sản phẩm lúc mua (đề phòng sau này web đổi giá)

    public Item() {
    }

    public Item(Product product, int quantity, double price) {
        this.product = product;
        this.quantity = quantity;
        this.price = price;
    }

    public Product getProduct() {
        return product;
    }

    public void setProduct(Product product) {
        this.product = product;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public double getPrice() {
        return price;
    }

    public void setPrice(double price) {
        this.price = price;
    }
}