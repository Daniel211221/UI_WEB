package model;

import java.util.List;

public class Category {

    private int category_id;
    private String category_name;
    private List<model.Brand> brands;
    private List<Attribute> attributes;
    public Category() {
    }

    public Category(int category_id, String category_name, List<Brand> brands, List<Attribute> attributes) {
        this.category_id = category_id;
        this.category_name = category_name;
        this.brands = brands;
        this.attributes = attributes;
    }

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

    @Override
    public String toString() {
        return category_name;
    }

    public List<Brand> getBrands() { return brands;   }

    public void setBrands(List<Brand> brands) {   this.brands = brands;    }

    public List<Attribute> getAttributes() {     return attributes;   }

    public void setAttributes(List<Attribute> attributes) {        this.attributes = attributes;    }
}