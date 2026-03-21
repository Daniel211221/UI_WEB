package model;

import java.util.ArrayList;
import java.util.List;

public class Category {
    private int id;
    private String name;
    private String description;
    private Integer parentId;
    private String groupName;
    private List<Category> subCategories; // Danh sách các hãng con (ASUS, MSI...)
    private List<Product> topProducts;    // Danh sách 5 máy để hiện thanh trượt

    private Category parentCategory;
    // 1. Constructor mặc định (QUAN TRỌNG: Phải khởi tạo ArrayList)
    public Category() {
        this.subCategories = new ArrayList<>();
        this.topProducts = new ArrayList<>(); // Khởi tạo để tránh lỗi Null
    }

    // 2. Constructor 3 tham số (Cho code cũ)
    public Category(int id, String name, String description) {
        this.id = id;
        this.name = name;
        this.description = description;
        this.subCategories = new ArrayList<>();
        this.topProducts = new ArrayList<>(); // Luôn khởi tạo ở mọi constructor
    }

    // 3. Constructor đầy đủ tham số
    public Category(int id, String name, String description, Integer parentId, String groupName) {
        this.id = id;
        this.name = name;
        this.description = description;
        this.parentId = parentId;
        this.groupName = groupName;
        this.subCategories = new ArrayList<>();
        this.topProducts = new ArrayList<>(); // Luôn khởi tạo ở đây
    }

    // --- Getter và Setter cho topProducts (Để DAO gọi được) ---
    public List<Product> getTopProducts() {
        return topProducts;
    }
    // --- Getter và Setter cho parentCategory (QUAN TRỌNG) ---
    public Category getParentCategory() { return parentCategory; }
    public void setParentCategory(Category parentCategory) { this.parentCategory = parentCategory; }
    public void setTopProducts(List<Product> topProducts) {
        this.topProducts = topProducts;
    }

    // --- Các Getter và Setter cũ (Giữ nguyên) ---
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Integer getParentId() { return parentId; }
    public void setParentId(Integer parentId) { this.parentId = parentId; }

    public String getGroupName() { return groupName; }
    public void setGroupName(String groupName) { this.groupName = groupName; }

    public List<Category> getSubCategories() { return subCategories; }
    public void setSubCategories(List<Category> subCategories) { this.subCategories = subCategories; }
}