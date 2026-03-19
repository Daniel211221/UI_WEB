package model;

public class Product {
    private int id;
    private String name;
    private double price;
    private String image;
    private String description;
    private int categoryId; // Thêm biến này để lưu mã danh mục

    public Product() {}

    // Constructor 5 tham số cũ (Giữ lại để code của Daniel không lỗi)
    public Product(int id, String name, double price, String image, String description) {
        this.id = id;
        this.name = name;
        this.price = price;
        this.image = image;
        this.description = description;
    }

    // Constructor 6 tham số MỚI (Để dùng trong ProductDAO của bạn)
    public Product(int id, String name, String image, double price, String description, int categoryId) {
        this.id = id;
        this.name = name;
        this.image = image;
        this.price = price;
        this.description = description;
        this.categoryId = categoryId;
    }

    // Getter và Setter cho categoryId
    public int getCategoryId() { return categoryId; }
    public void setCategoryId(int categoryId) { this.categoryId = categoryId; }

    // Các Getter/Setter khác giữ nguyên...
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public double getPrice() { return price; }
    public void setPrice(double price) { this.price = price; }
    public String getImage() { return image; }
    public void setImage(String image) { this.image = image; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
}