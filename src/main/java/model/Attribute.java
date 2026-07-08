package model;

public class Attribute {

    private int attribute_id;
    private String attribute_name;
    private String attribute_type;
    private int category_id;

    public Attribute() {
    }

    public Attribute(int attribute_id,
                     String attribute_name,
                     String attribute_type,
                     int category_id) {
        this.attribute_id = attribute_id;
        this.attribute_name = attribute_name;
        this.attribute_type = attribute_type;
        this.category_id = category_id;
    }

    public int getAttribute_id() {
        return attribute_id;
    }

    public void setAttribute_id(int attribute_id) {
        this.attribute_id = attribute_id;
    }

    public String getAttribute_name() {
        return attribute_name;
    }

    public void setAttribute_name(String attribute_name) {
        this.attribute_name = attribute_name;
    }

    public String getAttribute_type() {
        return attribute_type;
    }

    public void setAttribute_type(String attribute_type) {
        this.attribute_type = attribute_type;
    }

    public int getCategory_id() {
        return category_id;
    }

    public void setCategory_id(int category_id) {
        this.category_id = category_id;
    }
}