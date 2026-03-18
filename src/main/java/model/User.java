package model;

public class User {
    private int uID;
    private String user_name;
    private String password;
    private String full_name;
    private int role;
    private int status;

    // Constructor rỗng
    public User() {
    }

    // Constructor 6 tham số
    public User(int uID, String user_name, String password, String full_name, int role, int status) {
        this.uID = uID;
        this.user_name = user_name;
        this.password = password;
        this.full_name = full_name;
        this.role = role;
        this.status = status;
    }

    //Getter và Setter
    public int getUser_ID() {
        return uID;
    }

    public void setUser_ID(int uID) {
        this.uID = uID;
    }

    public String getUser_name() {
        return user_name;
    }

    public void setUser_name(String user_name) {
        this.user_name = user_name;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getFull_name() {
        return full_name;
    }

    public void setFull_name(String full_name) {
        this.full_name = full_name;
    }

    public int getRole() {
        return role;
    }

    public void setRole(int role) {
        this.role = role;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }
}
