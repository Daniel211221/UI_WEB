package model;

import java.util.ArrayList;
import java.util.List;

public class Cart {
    private List<Item> items;

    public Cart() {
        items = new ArrayList<>();
    }

    public List<Item> getItems() {
        return items;
    }

    // 1. Tìm món hàng trong giỏ dựa trên Product ID
    public Item getItemById(int id) {
        for (Item i : items) {
            if (i.getProduct().getProduct_id() == id) {
                return i;
            }
        }
        return null;
    }

    // 2. THÊM VÀO GIỎ HÀNG (Dùng khi khách nhấn nút Add)
    public void addItem(Item t) {
        Item m = getItemById(t.getProduct().getProduct_id());
        if (m != null) {
            // Đã có -> Cộng dồn số lượng mua trong giỏ
            m.setQuantity(m.getQuantity() + t.getQuantity());

            // 🔥 QUAN TRỌNG: Cập nhật lại đối tượng Product mới nhất từ DB
            // Giúp đồng bộ số lượng tồn kho (product.quantity), giá, discount mới nhất vào Session!
            m.setProduct(t.getProduct());
        } else {
            // Chưa có -> Thêm mới
            items.add(t);
        }
    }

    // 3. XÓA MÓN HÀNG KHỎI GIỎ
    public void removeItem(int id) {
        Item i = getItemById(id);
        if (i != null) {
            items.remove(i);
        }
    }

    // 4. TÍNH TỔNG TIỀN (Rất quan trọng để hiển thị thanh toán)
    public double getTotalMoney() {
        double total = 0;
        for (Item i : items) {
            total += (i.getQuantity() * i.getProduct().getPrice());
        }
        return total;
    }

    // 5. LÀM TRỐNG GIỎ HÀNG
    public void clearCart() {
        items.clear();
    }
}