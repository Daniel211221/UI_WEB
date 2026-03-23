package model;

import java.util.ArrayList;
import java.util.List;

public class Cart {
    private List<Item> items;

    public Cart() {
        items = new ArrayList<>();
    }

    public Cart(List<Item> items) {
        this.items = items;
    }

    public List<Item> getItems() {
        return items;
    }

    // 1. Hàm kiểm tra xem món hàng đã có trong giỏ chưa
    private Item getItemById(int id) {
        for (Item i : items) {
            if (i.getProduct().getProduct_id() == id) { // Chú ý: getId() hay getProductID() tùy vào class Product của bạn
                return i;
            }
        }
        return null;
    }

    // 2. Hàm lấy tổng số lượng món hàng trong giỏ
    public int getQuantityById(int id) {
        return getItemById(id).getQuantity();
    }

    // 3. THÊM VÀO GIỎ HÀNG
    public void addItem(Item t) {
        if (getItemById(t.getProduct().getProduct_id()) != null) {
            // Nếu hàng đã có trong giỏ -> Chỉ cộng dồn số lượng
            Item m = getItemById(t.getProduct().getProduct_id());
            m.setQuantity(m.getQuantity() + t.getQuantity());
        } else {
            // Nếu là hàng mới tinh -> Thêm hẳn vào danh sách
            items.add(t);
        }
    }

    // 4. XÓA MÓN HÀNG KHỎI GIỎ
    public void removeItem(int id) {
        if (getItemById(id) != null) {
            items.remove(getItemById(id));
        }
    }

    // 5. TÍNH TỔNG TIỀN THANH TOÁN
    public double getTotalMoney() {
        double t = 0;
        for (Item i : items) {
            t += (i.getQuantity() * i.getPrice());
        }
        return t;
    }
}