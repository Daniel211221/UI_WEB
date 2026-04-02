package utils;

import jakarta.mail.*;
import jakarta.mail.internet.*;
import model.Cart;
import model.Item;
import model.User;
import java.util.Properties;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.text.NumberFormat;
import java.util.Locale;

public class EmailUtils {
    private static final String MyEmail = "technomous.coop@gmail.com";
    private static final String AppPassword = "moubjehaligvcrjm";

    public static void sendOrderEmail(User user, Cart cart, int orderId, String address, String paymentMethod) {
        Properties props = new Properties();
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(MyEmail, AppPassword);
            }
        });

        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(MyEmail, "TECHNOMOUS"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(user.getEmail()));
            message.setSubject("Đơn hàng #" + orderId + " đã được đặt thành công!");

            NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));
            String currentTime = LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd/MM/yyyy - HH:mm"));

            // 1. TẠO DANH SÁCH SẢN PHẨM (Đã bỏ cột Ảnh)
            StringBuilder productListHtml = new StringBuilder();
            for (Item item : cart.getItems()) {
                productListHtml.append("<tr>")
                        .append("<td style='padding: 12px 0; border-bottom: 1px solid #eee;'>")
                        .append("<span style='font-size: 14px; font-weight: bold; color: #333;'>").append(item.getProduct().getProduct_name()).append("</span>")
                        .append("</td>")
                        .append("<td style='padding: 12px 0; border-bottom: 1px solid #eee; text-align: right; color: #666; font-size: 13px;'>")
                        .append("Số lượng: ").append(item.getQuantity()).append("<br>")
                        .append("<span style='font-weight: bold; color: #333;'>").append(nf.format(item.getPrice())).append("đ</span>")
                        .append("</td>")
                        .append("</tr>");
            }

            // 2. NỘI DUNG HTML GIAO DIỆN XANH NƯỚC BIỂN
            String htmlContent = "<div style='font-family: Arial, sans-serif; background-color: #f0f2f5; padding: 20px; color: #333;'>"
                    + "  <div style='max-width: 600px; margin: 0 auto; background-color: #ffffff; border-radius: 8px; overflow: hidden; box-shadow: 0 4px 15px rgba(0,0,0,0.05);'>"
                    // Header màu xanh
                    + "    <div style='background-color: #2196F3; padding: 20px; text-align: center; color: white;'>"
                    + "      <h1 style='margin: 0; font-size: 24px; letter-spacing: 2px;'>TECHNOMOUS</h1>"
                    + "    </div>"
                    + "    <div style='padding: 30px;'>"
                    // Dấu tích xanh lấy từ Internet (giống mẫu bạn gửi)
                    + "      <div style='text-align: center; margin-bottom: 20px;'>"
                    + "         <img src='https://cdn-icons-png.flaticon.com/512/5610/5610944.png' width='60' height='60' alt='Success' style='margin-bottom: 15px;'>"
                    + "         <h2 style='margin: 0; color: #333; font-size: 20px;'>Đơn hàng đã được đặt thành công!</h2>"
                    + "         <p style='color: #666; font-size: 14px;'>Chào <b>" + user.getFullname() + "</b>, cảm ơn bạn đã tin tưởng Technomous.</p>"
                    + "      </div>"
                    // Mã đơn hàng
                    + "      <table style='width: 100%; margin-bottom: 25px; font-size: 13px; color: #444;'>"
                    + "        <tr><td style='padding: 5px 0;'>Mã đơn hàng:</td><td style='text-align: right; font-weight: bold;'>#" + orderId + "</td></tr>"
                    + "        <tr><td style='padding: 5px 0;'>Ngày đặt hàng:</td><td style='text-align: right;'>" + currentTime + "</td></tr>"
                    + "        <tr><td style='padding: 5px 0;'>Dự kiến giao hàng:</td><td style='text-align: right; color: #2196F3;'>2 - 4 ngày tới</td></tr>"
                    + "      </table>"
                    // Thông tin khách hàng & Thanh toán
                    + "      <div style='display: flex; justify-content: space-between; border-top: 1px solid #eee; padding-top: 20px; margin-bottom: 25px;'>"
                    + "        <div style='width: 48%;'>"
                    + "          <h4 style='color: #2196F3; margin: 0 0 10px 0; font-size: 14px; text-transform: uppercase;'>Giao hàng đến</h4>"
                    + "          <p style='font-size: 13px; margin: 0; line-height: 1.5;'><b>" + user.getFullname() + "</b><br>SĐT: " + user.getPhone() + "<br>Địa chỉ: " + address + "</p>"
                    + "        </div>"
                    + "        <div style='width: 48%; text-align: right;'>"
                    + "          <h4 style='color: #2196F3; margin: 0 0 10px 0; font-size: 14px; text-transform: uppercase;'>Thanh toán</h4>"
                    + "          <p style='font-size: 13px; margin: 0; line-height: 1.5;'><b>" + paymentMethod + "</b><br>Trạng thái: <span style='color: #4CAF50;'>Chờ xử lý</span></p>"
                    + "        </div>"
                    + "      </div>"
                    // Danh sách sản phẩm
                    + "      <h4 style='color: #2196F3; border-bottom: 2px solid #2196F3; padding-bottom: 5px; margin-bottom: 5px; font-size: 14px;'>THÔNG TIN ĐƠN HÀNG</h4>"
                    + "      <table style='width: 100%; border-collapse: collapse;'>"
                    +           productListHtml.toString()
                    + "      </table>"
                    // Tổng tiền
                    + "      <div style='margin-top: 15px; text-align: right; font-size: 14px;'>"
                    + "        <p style='margin: 5px 0; color: #777;'>Phí vận chuyển: <b>Miễn phí</b></p>"
                    + "        <p style='margin: 10px 0; font-size: 16px; font-weight: bold;'>Tổng cộng: <span style='color: #d32f2f;'>" + nf.format(cart.getTotalMoney()) + "đ</span></p>"
                    + "      </div>"
                    // Nút Theo dõi
                    + "      <div style='text-align: center; margin-top: 30px;'>"
                    + "        <a href='#' style='background-color: #2196F3; color: #ffffff; padding: 12px 25px; text-decoration: none; border-radius: 4px; font-weight: bold; font-size: 14px; display: inline-block;'>THEO DÕI ĐƠN HÀNG</a>"
                    + "      </div>"
                    + "    </div>"
                    // Footer
                    + "    <div style='background-color: #f9f9f9; padding: 20px; text-align: center; font-size: 11px; color: #999;'>"
                    + "      <p style='margin: 0; font-weight: bold; color: #2196F3;'>TECHNOMOUS STORE</p>"
                    + "      <p style='margin: 5px 0;'>Hỗ trợ khách hàng: technomous.coop@gmail.com</p>"
                    + "      <p style='margin: 0;'>© 2026 Technomous. All rights reserved.</p>"
                    + "      <p style='margin: 5px 0;'>Đây là email tự động, vui lòng không phản hồi.</p>"
                    + "    </div>"
                    + "  </div>"
                    + "</div>";

            message.setContent(htmlContent, "text/html; charset=UTF-8");
            Transport.send(message);
            System.out.println("Email sent successfully!");

        } catch (Exception e) {
            System.err.println("Lỗi gửi mail: " + e.getMessage());
        }
    }

    public static void sendEmail(String toEmail, String subject, String content) throws MessagingException {
        Properties props = new Properties();
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");

        Session session = Session.getInstance(props, new Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(MyEmail, AppPassword);
            }
        });

        Message message = new MimeMessage(session);
        message.setFrom(new InternetAddress(MyEmail));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
        message.setSubject(subject);
        message.setText(content);

        Transport.send(message);
    }
}