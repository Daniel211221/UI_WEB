package model;

import java.sql.Timestamp;

public class User {
    // 1. Khai báo các biến
    private int user_id;
    private String username;
    private String password;
    private String fullname;
    private String email;
    private String phone;
    private String address;
    private int role_id;
    private int status_usr;
    private Timestamp created_at;


    // 2. Constructor rỗng

    public User() {
    }


    // 3. Constructor đầy đủ tham số


    public User(int user_id, String username, String password, String fullname, String email, String phone, String address, int role_id, int status_usr) {
        this.user_id = user_id;
        this.username = username;
        this.password = password;
        this.fullname = fullname;
        this.email = email;
        this.phone = phone;
        this.address = address;
        this.role_id = role_id;
        this.status_usr = status_usr;
        this.created_at = created_at;
    }

    // 4. Các hàm Getter và Setter
    public int getUser_id() {
        return user_id;
    }

    public void setUser_id(int user_id) {
        this.user_id = user_id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getFullname() {
        return fullname;
    }

    public void setFullname(String fullname) {
        this.fullname = fullname;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public int getRole_id() {
        return role_id;
    }

    public void setRole_id(int role_id) {
        this.role_id = role_id;
    }

    public int getStatus_usr() {
        return status_usr;
    }

    public void setStatus_usr(int status_usr) {
        this.status_usr = status_usr;
    }

    public Timestamp getCreated_at() {return created_at; }

    public void setCreated_at(Timestamp created_at) {this.created_at = created_at;  }
}