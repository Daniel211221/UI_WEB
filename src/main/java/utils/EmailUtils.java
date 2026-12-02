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
    private static final String DEFAULT_MAIL_USERNAME = "technomous.coop@gmail.com";

    private static String getMailUsername() {
        String value = System.getenv("MAIL_USERNAME");
        return value == null || value.isBlank() ? DEFAULT_MAIL_USERNAME : value.trim();
    }

    private static String getMailAppPassword() {
        String value = System.getenv("MAIL_APP_PASSWORD");
        if (value == null || value.isBlank()) {
            return null;
        }
        // Gmail app passwords may be displayed with spaces.
        return value.replaceAll("\\s+", "");
    }

    private static void logEmailSkippedWhenUnconfigured() {
        System.err.println("Chưa cấu hình MAIL_APP_PASSWORD; bỏ qua gửi email. Hãy đặt MAIL_USERNAME và MAIL_APP_PASSWORD trong môi trường chạy.");
    }

    public static void sendOrderEmail(User user, Cart cart, int orderId, String address, String paymentMethod, double totalAmount) {
        String sender = getMailUsername();
        String appPassword = getMailAppPassword();
        if (appPassword == null) {
            logEmailSkippedWhenUnconfigured();
            return;
        }

        Properties props = new Properties();
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "465");
        props.put("mail.smtp.auth", "true");

        // CẤU HÌNH QUAN TRỌNG CHO PORT 465
        props.put("mail.smtp.socketFactory.port", "465");
        props.put("mail.smtp.socketFactory.class", "javax.net.ssl.SSLSocketFactory");
        props.put("mail.smtp.ssl.protocols", "TLSv1.2");
        props.put("mail.smtp.ssl.checkserveridentity", "true");

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(sender, appPassword);
            }
        });

        try {
            MimeMessage message = new MimeMessage(session);
            message.setFrom(new InternetAddress(sender, "TECHNOMOUS"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(user.getEmail()));
            message.setSubject("Đơn hàng #" + orderId + " đã được đặt thành công!");

            NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));
            String currentTime = LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd/MM/yyyy - HH:mm"));

            // 1. TẠO DANH SÁCH SẢN PHẨM
            StringBuilder productListHtml = new StringBuilder();
            for (Item item : cart.getItems()) {
                productListHtml.append("<tr>")
                        .append("<td style='padding: 12px 0; border-bottom: 1px solid #eee;'>")
                        .append("<span style='font-size: 14px; font-weight: bold; color: #333;'>").append(item.getProduct().getProduct_name()).append("</span>")
                        .append("</td>")
                        .append("<td style='padding: 12px 0; border-bottom: 1px solid #eee; text-align: right; color: #666; font-size: 13px;'>")
                        .append("Số lượng: ").append(item.getQuantity()).append("<br>")
                        // Sử dụng item.getPrice() - Giá này đã được gán là giá Sale ở Servlet
                        .append("<span style='font-weight: bold; color: #333;'>").append(nf.format(item.getPrice())).append("đ</span>")
                        .append("</td>")
                        .append("</tr>");
            }

            // 2. NỘI DUNG HTML
            String htmlContent = "<div style='font-family: Arial, sans-serif; background-color: #f0f2f5; padding: 20px; color: #333;'>"
                    + "  <div style='max-width: 600px; margin: 0 auto; background-color: #ffffff; border-radius: 8px; overflow: hidden; box-shadow: 0 4px 15px rgba(0,0,0,0.05);'>"
                    + "    <div style='background-color: #2196F3; padding: 20px; text-align: center; color: white;'>"
                    + "      <h1 style='margin: 0; font-size: 24px; letter-spacing: 2px;'>TECHNOMOUS</h1>"
                    + "    </div>"
                    + "    <div style='padding: 30px;'>"
                    + "      <div style='text-align: center; margin-bottom: 20px;'>"
                    + "         <img src='https://cdn-icons-png.flaticon.com/512/5610/5610944.png' width='60' height='60' alt='Success' style='margin-bottom: 15px;'>"
                    + "         <h2 style='margin: 0; color: #333; font-size: 20px;'>Đơn hàng đã được đặt thành công!</h2>"
                    + "         <p style='color: #666; font-size: 14px;'>Chào <b>" + user.getFullname() + "</b>, cảm ơn bạn đã tin tưởng Technomous.</p>"
                    + "      </div>"
                    + "      <table style='width: 100%; margin-bottom: 25px; font-size: 13px; color: #444;'>"
                    + "        <tr><td style='padding: 5px 0;'>Mã đơn hàng:</td><td style='text-align: right; font-weight: bold;'>#" + orderId + "</td></tr>"
                    + "        <tr><td style='padding: 5px 0;'>Ngày đặt hàng:</td><td style='text-align: right;'>" + currentTime + "</td></tr>"
                    + "        <tr><td style='padding: 5px 0;'>Dự kiến giao hàng:</td><td style='text-align: right; color: #2196F3;'>2 - 4 ngày tới</td></tr>"
                    + "      </table>"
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
                    + "      <h4 style='color: #2196F3; border-bottom: 2px solid #2196F3; padding-bottom: 5px; margin-bottom: 5px; font-size: 14px;'>THÔNG TIN ĐƠN HÀNG</h4>"
                    + "      <table style='width: 100%; border-collapse: collapse;'>"
                    + productListHtml.toString()
                    + "      </table>"
                    + "      <div style='margin-top: 15px; text-align: right; font-size: 14px;'>"
                    + "        <p style='margin: 5px 0; color: #777;'>Phí vận chuyển: <b>Miễn phí</b></p>"
                    // SỬA TẠI ĐÂY: Dùng tham số totalAmount thay vì cart.getTotalMoney()
                    + "        <p style='margin: 10px 0; font-size: 16px; font-weight: bold;'>Tổng cộng: <span style='color: #d32f2f;'>" + nf.format(totalAmount) + "đ</span></p>"
                    + "      </div>"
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
            System.out.println(">>> [SUCCESS] Da gui mail cho: " + user.getEmail());

        } catch (Exception e) {
            System.err.println(">>> [ERROR] Gui mail that bai: " + e.getMessage());
            e.printStackTrace();
        }
    }
    public static void sendEmail(String toEmail, String subject, String content) throws MessagingException {
        String sender = getMailUsername();
        String appPassword = getMailAppPassword();
        if (appPassword == null) {
            throw new MessagingException("Thiếu MAIL_APP_PASSWORD; hãy cấu hình email trong môi trường chạy.");
        }

        Properties props = new Properties();
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");

        Session session = Session.getInstance(props, new Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(sender, appPassword);
            }
        });

        MimeMessage message = new MimeMessage(session);
        message.setFrom(new InternetAddress(sender));
        message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
        message.setSubject(subject);
        message.setText(content);

        Transport.send(message);
    }

    public static void sendShippingEmail(User user, Cart cart, int orderId, String trackingNumber, String address, String paymentMethod, double totalAmount) {
        String sender = getMailUsername();
        String appPassword = getMailAppPassword();
        if (appPassword == null) {
            logEmailSkippedWhenUnconfigured();
            return;
        }

        Properties props = new Properties();
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(sender, appPassword);
            }
        });

        try {
            MimeMessage message = new MimeMessage(session);
            message.setFrom(new InternetAddress(sender, "TECHNOMOUS"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(user.getEmail()));
            message.setSubject("Đơn hàng #" + orderId + " đang trên đường giao đến bạn!");

            NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));

            // Xác định số tiền cần thu dựa trên Hình thức thanh toán
            String amountToCollect = "0đ";
            if (paymentMethod != null) {
                String pMethodLower = paymentMethod.toLowerCase().trim();
                // Kiểm tra từ khóa "tiền mặt" hoặc "cod" để hiện số tiền tổng
                if (pMethodLower.contains("tiền mặt") || pMethodLower.contains("tien mat") || pMethodLower.contains("cod")) {
                    amountToCollect = nf.format(totalAmount) + "đ";
                }
            }

            // Tạo danh sách sản phẩm
            StringBuilder productListHtml = new StringBuilder();
            for (Item item : cart.getItems()) {
                productListHtml.append("<tr>")
                        .append("<td style='padding: 12px 0; border-bottom: 1px solid #eee;'>")
                        .append("<span style='font-size: 14px; font-weight: bold; color: #333;'>").append(item.getProduct().getProduct_name()).append("</span>")
                        .append("</td>")
                        .append("<td style='padding: 12px 0; border-bottom: 1px solid #eee; text-align: right; color: #333; font-weight: bold;'>")
                        .append(nf.format(item.getPrice())).append("đ")
                        .append("<br><span style='font-weight: normal; color: #666; font-size: 12px;'>SL: ").append(item.getQuantity()).append("</span>")
                        .append("</td>")
                        .append("</tr>");
            }

            String htmlContent = "<div style='font-family: Arial, sans-serif; background-color: #f0f2f5; padding: 20px; color: #333;'>"
                    + "  <div style='max-width: 600px; margin: 0 auto; background-color: #ffffff; border-radius: 8px; overflow: hidden; box-shadow: 0 4px 15px rgba(0,0,0,0.05);'>"
                    + "    <div style='background-color: #1A237E; padding: 20px; text-align: center; color: white;'>"
                    + "      <h1 style='margin: 0; font-size: 24px; letter-spacing: 2px;'>TECHNOMOUS</h1>"
                    + "    </div>"
                    + "    <div style='padding: 30px;'>"
                    + "      <div style='text-align: center; margin-bottom: 20px;'>"
                    + "         <img src='https://cdn-icons-png.flaticon.com/512/754/754854.png' width='80' height='80' alt='Shipping' style='margin-bottom: 15px;'>"
                    + "         <h2 style='margin: 0; color: #1A237E; font-size: 22px;'>Đơn hàng đang được giao!</h2>"
                    + "         <p style='color: #666; font-size: 14px;'>Chào <b>" + user.getFullname() + "</b>, đơn hàng của bạn đã rời kho và đang trên đường tới bạn.</p>"
                    + "      </div>"
                    + "      <div style='display: flex; gap: 10px; margin-bottom: 25px;'>"
                    + "         <div style='flex: 1; background-color: #E8EAF6; border-left: 4px solid #1A237E; padding: 15px;'>"
                    + "            <p style='margin: 0; font-size: 12px; color: #555; text-transform: uppercase;'>Mã vận đơn</p>"
                    + "            <p style='margin: 5px 0 0 0; font-size: 16px; font-weight: bold; color: #1A237E;'>" + trackingNumber + "</p>"
                    + "         </div>"
                    + "         <div style='flex: 1; background-color: #FFF3E0; border-left: 4px solid #FF9800; padding: 15px;'>"
                    + "            <p style='margin: 0; font-size: 12px; color: #555; text-transform: uppercase;'>Tiền cần thanh toán</p>"
                    + "            <p style='margin: 5px 0 0 0; font-size: 16px; font-weight: bold; color: #E65100;'>" + amountToCollect + "</p>"
                    + "         </div>"
                    + "      </div>"
                    + "      <div style='display: flex; justify-content: space-between; border-top: 1px solid #eee; padding-top: 20px; margin-bottom: 25px;'>"
                    + "        <div style='width: 48%;'>"
                    + "          <h4 style='color: #1A237E; margin: 0 0 10px 0; font-size: 14px; text-transform: uppercase;'>Người nhận hàng</h4>"
                    + "          <p style='font-size: 13px; margin: 0; line-height: 1.5;'><b>" + user.getFullname() + "</b><br>SĐT: " + user.getPhone() + "<br>Địa chỉ: " + address + "</p>"
                    + "        </div>"
                    + "        <div style='width: 48%; text-align: right;'>"
                    + "          <h4 style='color: #1A237E; margin: 0 0 10px 0; font-size: 14px; text-transform: uppercase;'>Chi tiết đơn hàng</h4>"
                    + "          <p style='font-size: 13px; margin: 0; line-height: 1.5;'>Mã đơn: <b>#" + orderId + "</b><br>HTTT: " + paymentMethod + "<br>Trạng thái: <span style='color: #FF9800; font-weight: bold;'>Đang giao hàng</span></p>"
                    + "        </div>"
                    + "      </div>"
                    + "      <h4 style='color: #1A237E; border-bottom: 2px solid #1A237E; padding-bottom: 5px; margin-bottom: 10px; font-size: 14px;'>DANH SÁCH SẢN PHẨM</h4>"
                    + "      <table style='width: 100%; border-collapse: collapse;'>"
                    + productListHtml.toString()
                    + "      </table>"
                    + "      <div style='margin-top: 15px; text-align: right; font-size: 14px;'>"
                    + "        <p style='margin: 5px 0; color: #777;'>Phí vận chuyển: <b>Miễn phí</b></p>"
                    + "        <p style='margin: 10px 0; font-size: 16px; font-weight: bold;'>Tổng cộng: <span style='color: #d32f2f;'>" + nf.format(totalAmount) + "đ</span></p>"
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
        } catch (Exception e) {
            System.err.println("Lỗi gửi mail: " + e.getMessage());
        }
    }
}