package dal;

import model.Brand;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BrandDAO extends DBContext {

    public List<Brand> getAllBrands() {

        List<Brand> list = new ArrayList<>();

        String sql = "SELECT * FROM Brands";

        try (
                PreparedStatement st = connection.prepareStatement(sql);
                ResultSet rs = st.executeQuery()
        ) {

            while (rs.next()) {

                list.add(new Brand(
                        rs.getInt("brand_id"),
                        rs.getString("brand_name"),
                        rs.getInt("category_id"),
                        rs.getInt("status_brand")
                ));
            }

        } catch (SQLException e) {
            System.out.println("Lỗi getAllBrands: " + e.getMessage());
        }

        return list;
    }


    public List<Brand> getBrandsByCategory(int categoryId) {
        List<Brand> list = new ArrayList<>();

        String sql = """
        SELECT *
        FROM Brands
        WHERE category_id = ?
        AND status_brand = 1
    """;

        try (PreparedStatement st = connection.prepareStatement(sql)) {

            st.setInt(1, categoryId);

            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(new Brand(
                            rs.getInt("brand_id"),
                            rs.getString("brand_name"),
                            rs.getInt("category_id"),
                            rs.getInt("status_brand")
                    ));
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }
    public void insertBrand(String name, int categoryId) {
        String sql = "INSERT INTO Brands (brand_name, category_id, status_brand) VALUES (?, ?, 1)";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, name);
            st.setInt(2, categoryId);
            st.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public void updateBrandName(int id, String name) {
        String sql = "UPDATE Brands SET brand_name = ? WHERE brand_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, name);
            st.setInt(2, id);
            st.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }


    public void delete(int id) {
        String sql = "DELETE FROM Brands WHERE brand_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, id);
            st.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    public String getBrandNameById(int brandId) {
        String sql = "SELECT brand_name FROM Brands WHERE brand_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, brandId);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("brand_name");
                }
            }
        } catch (SQLException e) {
            System.out.println("Lỗi getBrandNameById: " + e.getMessage());
        }
        return "";
    }
}