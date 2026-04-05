package model;

public class Product {
    private int product_id;
    private String product_name;
    private double price;
    private int quantity;
    private String image_url;
    private String description;
    private int category_id;
    private int discount_percent;

    // Constructor không tham số
    public Product() {}

    // Constructor có tham số
    public Product(int product_id, String product_name, double price, int quantity, String image_url, String description, int category_id, int discount_percent) {
        this.product_id = product_id;
        this.product_name = product_name;
        this.price = price;
        this.quantity = quantity;
        this.image_url = image_url;
        this.description = description;
        this.category_id = category_id;
        this.discount_percent = discount_percent;
    }

    public double getDiscountedPrice() {
        return this.price * (1 - (this.discount_percent / 100.0));
    }

    // Getter và Setter
    public int getProduct_id() {
        return product_id;
    }

    public void setProduct_id(int product_id) {
        this.product_id = product_id;
    }

    public String getProduct_name() {
        return product_name;
    }

    public void setProduct_name(String product_name) {
        this.product_name = product_name;
    }

    public double getPrice() {
        return price;
    }

    public void setPrice(double price) {
        this.price = price;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public String getImage_url() {
        return image_url;
    }

    public void setImage_url(String image_url) {
        this.image_url = image_url;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public int getCategory_id() {
        return category_id;
    }

    public void setCategory_id(int category_id) {
        this.category_id = category_id;
    }

    public int getDiscount_percent() {
        return discount_percent;
    }

    public void setDiscount_percent(int discount_percent) {
        this.discount_percent = discount_percent;
    }
}