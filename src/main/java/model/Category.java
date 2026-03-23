package model;

import java.util.ArrayList;
import java.util.List;

public class Category {
    private int category_id;
    private String category_name;
    private String description;
    private int parent_id;
    private String group_name;
    private List<Category> subCategories; // Danh sách các hãng con (ASUS, MSI...)
    private List<Product> topProducts;    // Danh sách 20 máy để hiện thanh trượt

    private Category parentCategory;
    // 1. Constructor mặc định (QUAN TRỌNG: Phải khởi tạo ArrayList)
    public Category() {
        this.subCategories = new ArrayList<>();
        this.topProducts = new ArrayList<>(); // Khởi tạo để tránh lỗi Null
    }

    // 2. Constructor co tham số
    public Category(int category_id, String category_name, String description, int parent_id, String group_name, List<Category> subCategories, List<Product> topProducts, Category parentCategory) {
        this.category_id = category_id;
        this.category_name = category_name;
        this.description = description;
        this.parent_id = parent_id;
        this.group_name = group_name;
        this.subCategories = subCategories;
        this.topProducts = topProducts;
        this.parentCategory = parentCategory;
    }



    // --- Getter và Setter cho topProducts, ParentCategory, SubCategories  (Để DAO gọi được) ---
    public List<Product> getTopProducts() {return topProducts;    }
    public void setTopProducts(List<Product> topProducts) {this.topProducts = topProducts;    }
    public Category getParentCategory() { return parentCategory; }
    public void setParentCategory(Category parentCategory) { this.parentCategory = parentCategory; }
    public List<Category> getSubCategories() { return subCategories; }
    public void setSubCategories(List<Category> subCategories) { this.subCategories = subCategories; }

    // --- Các Getter và Setter---

    public int getCategory_id() {
        return category_id;
    }

    public void setCategory_id(int category_id) {
        this.category_id = category_id;
    }

    public String getCategory_name() {
        return category_name;
    }

    public void setCategory_name(String category_name) {
        this.category_name = category_name;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public int getParent_id() {
        return parent_id;
    }

    public void setParent_id(int parent_id) {
        this.parent_id = parent_id;
    }

    public String getGroup_name() {
        return group_name;
    }

    public void setGroup_name(String group_name) {
        this.group_name = group_name;
    }
}