package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Slider;

public class SliderDAO extends DBContext {

    // Lấy tất cả slider để Admin quản lý
    public List<Slider> getAllSliders() {
        List<Slider> list = new ArrayList<>();
        String sql = "SELECT * FROM Sliders";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(new Slider(
                        rs.getInt("slider_id"),
                        rs.getNString("title"),
                        rs.getString("image_url"),
                        rs.getInt("status_slider")
                ));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getAllSliders: " + e.getMessage());
        }
        return list;
    }

    // Lấy các slider đang được hiển thị (Cho trang chủ)
    public List<Slider> getActiveSliders() {
        List<Slider> list = new ArrayList<>();
        String sql = "SELECT * FROM Sliders WHERE status_slider = 1";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                // Sử dụng Constructor của bạn với các tên biến mới
                list.add(new Slider(
                        rs.getInt("slider_id"),
                        rs.getNString("title"),
                        rs.getString("image_url"),
                        rs.getInt("status_slider")
                ));
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getActiveSliders: " + e.getMessage());
        }
        return list;
    }
}