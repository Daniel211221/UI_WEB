package model;

import java.util.Date;

public class Order {
    private int order_id;
    private int user_id;
    private Date order_date;
    private double total_money; // Đã đổi tên
    private String status_od;      // Đã đổi tên (giả định kiểu int theo status_usr)
    private String shipping_address;
    private String payment_method;
    private String tracking_number;
    private String cancel_reason;


    public Order() {}

    public Order(int order_id, int user_id, Date order_date, double total_money, String status_od, String shipping_address, String payment_method, String tracking_number, String cancel_reason) {
        this.order_id = order_id;
        this.user_id = user_id;
        this.order_date = order_date;
        this.total_money = total_money;
        this.status_od = status_od;
        this.shipping_address = shipping_address;
        this.payment_method = payment_method;
        this.tracking_number = tracking_number;
        this.cancel_reason = cancel_reason;
    }
    private User user;

    public User getUser() {
        return user;
    }

    public void setUser(User user) {
        this.user = user;
    }
    public int getOrder_id() {
        return order_id;
    }

    public void setOrder_id(int order_id) {
        this.order_id = order_id;
    }

    public int getUser_id() {
        return user_id;
    }

    public void setUser_id(int user_id) {
        this.user_id = user_id;
    }

    public Date getOrder_date() {
        return order_date;
    }

    public void setOrder_date(Date order_date) {
        this.order_date = order_date;
    }

    public double getTotal_money() {
        return total_money;
    }

    public void setTotal_money(double total_money) {
        this.total_money = total_money;
    }

    public String getStatus_od() {
        return status_od;
    }

    public void setStatus_od(String status_od) {
        this.status_od = status_od;
    }

    public String getShipping_address() {
        return shipping_address;
    }

    public void setShipping_address(String shipping_address) {
        this.shipping_address = shipping_address;
    }

    public String getPayment_method() {
        return payment_method;
    }

    public void setPayment_method(String payment_method) {
        this.payment_method = payment_method;
    }

    public String getTracking_number() {
        return tracking_number;
    }

    public void setTracking_number(String tracking_number) {
        this.tracking_number = tracking_number;
    }

    public String getCancel_reason() {
        return cancel_reason;
    }

    public void setCancel_reason(String cancel_reason) {
        this.cancel_reason = cancel_reason;
    }
}