package dal;

import model.Attribute;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class AttributeDAO extends DBContext {

    public List<Attribute> getAttributesByCategory(int categoryId) {

        List<Attribute> list = new ArrayList<>();

        String sql = """
                     SELECT *
                     FROM Attributes
                     WHERE category_id = ?
                     """;

        try (PreparedStatement st = connection.prepareStatement(sql)) {

            st.setInt(1, categoryId);

            try (ResultSet rs = st.executeQuery()) {

                while (rs.next()) {

                    Attribute a = new Attribute(
                            rs.getInt("attribute_id"),
                            rs.getString("attribute_name"),
                            rs.getString("attribute_type"),
                            rs.getInt("category_id")
                    );

                    list.add(a);
                }
            }

        } catch (SQLException e) {
            System.out.println("Lỗi getAttributesByCategory: " + e.getMessage());
        }

        return list;
    }


    public void insertAttribute(String name, int categoryId) {
        String sql = "INSERT INTO Attributes (attribute_name, category_id, attribute_type) VALUES (?, ?, 'usage')";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, name);
            st.setInt(2, categoryId);
            st.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public void updateAttributeName(int id, String name) {
        String sql = "UPDATE Attributes SET attribute_name = ? WHERE attribute_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setString(1, name);
            st.setInt(2, id);
            st.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public void delete(int id) {
        String sql = "DELETE FROM Attributes WHERE attribute_id = ?";
        try (PreparedStatement st = connection.prepareStatement(sql)) {
            st.setInt(1, id);
            st.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public List<Attribute> getAllAttributes() {

        List<Attribute> list = new ArrayList<>();

        String sql = "SELECT * FROM Attributes";

        try (
                PreparedStatement st = connection.prepareStatement(sql);
                ResultSet rs = st.executeQuery()
        ) {

            while (rs.next()) {

                list.add(new Attribute(
                        rs.getInt("attribute_id"),
                        rs.getString("attribute_name"),
                        rs.getString("attribute_type"),
                        rs.getInt("category_id")
                ));
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }
}