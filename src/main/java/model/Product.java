package model;

import java.sql.Timestamp;
import java.util.List;

public class Product {

    private int product_id;
    private String product_name;
    private double price;
    private int discount_percent;
    private int quantity;
    private String image_url;
    private String description;
    private List<String> subImages;
    private int category_id;
    private int brand_id;
    private int attribute_id;
    private int status_prod;
    private Timestamp created_at;

    public Product() {
    }

    public Product(int product_id, String product_name, double price, int quantity, String image_url,
                   String description, int category_id, int discount_percent, int brand_id, int status_prod, Timestamp created_at) {
        this.product_id = product_id;
        this.product_name = product_name;
        this.price = price;
        this.quantity = quantity;
        this.image_url = image_url;
        this.description = description;
        this.category_id = category_id;
        this.discount_percent = discount_percent;
        this.brand_id = brand_id;
        this.status_prod = status_prod;
        this.created_at = created_at;
    }


    public double getDiscountedPrice() {
        return price * (1 - discount_percent / 100.0);
    }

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

    public int getDiscount_percent() {
        return discount_percent;
    }

    public void setDiscount_percent(int discount_percent) {
        this.discount_percent = discount_percent;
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

    public int getBrand_id() {
        return brand_id;
    }

    public void setBrand_id(int brand_id) {
        this.brand_id = brand_id;
    }

    public int getStatus_prod() {
        return status_prod;
    }

    public void setStatus_prod(int status_prod) {
        this.status_prod = status_prod;
    }

    public Timestamp getCreated_at() {
        return created_at;
    }

    public void setCreated_at(Timestamp created_at) {
        this.created_at = created_at;
    }

    public int getAttribute_id() {return attribute_id;}

    public void setAttribute_id(int attribute_id) {this.attribute_id = attribute_id;}

    public List<String> getSubImages() {        return subImages;    }

    public void setSubImages(List<String> subImages) {        this.subImages = subImages;    }
}