package controller;

import dal.OrderDAO;
import model.Order;
import model.User;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import java.io.IOException;
import java.io.OutputStream;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(name = "ExportExcelServlet", urlPatterns = {"/admin-export"})
public class ExportExcelServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Kiểm tra quyền Admin
        HttpSession session = request.getSession();
        User admin = (User) session.getAttribute("acc");
        if (admin == null || admin.getRole_id() != 1 && admin.getRole_id() != 2) {
            response.sendRedirect("login.jsp");
            return;
        }

        // 2. Lấy toàn bộ danh sách đơn hàng từ DB
        OrderDAO orderDAO = new OrderDAO();
        List<Order> listOrders = orderDAO.getAllOrders(); // Hàm này bạn đã có sẵn trong OrderDAO

        // 3. Khởi tạo file Excel (.xlsx)
        try (Workbook workbook = new XSSFWorkbook()) {
            Sheet sheet = workbook.createSheet("Thống kê đơn hàng");

            // Style 1: Dành cho hàng Tiêu đề (Nền xám nhạt, in đậm, có viền)
            CellStyle headerStyle = workbook.createCellStyle();
            headerStyle.setBorderTop(BorderStyle.THIN);
            headerStyle.setBorderBottom(BorderStyle.THIN);
            headerStyle.setBorderLeft(BorderStyle.THIN);
            headerStyle.setBorderRight(BorderStyle.THIN);
            headerStyle.setFillForegroundColor(IndexedColors.GREY_25_PERCENT.getIndex());
            headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerStyle.setFont(headerFont);

            // Style 2: Dành cho các ô dữ liệu bình thường
            CellStyle dataStyle = workbook.createCellStyle();
            dataStyle.setBorderTop(BorderStyle.THIN);
            dataStyle.setBorderBottom(BorderStyle.THIN);
            dataStyle.setBorderLeft(BorderStyle.THIN);
            dataStyle.setBorderRight(BorderStyle.THIN);

            // Tạo hàng tiêu đề
            Row headerRow = sheet.createRow(0);
            String[] columns = {"Mã ĐH", "Mã KH", "Ngày đặt", "Tổng tiền", "Phương thức", "Trạng thái"};

            for (int i = 0; i < columns.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(columns[i]);
                cell.setCellStyle(headerStyle);
            }

            // Đổ dữ liệu vào các dòng tiếp theo
            int rowNum = 1;
            for (Order o : listOrders) {
                Row row = sheet.createRow(rowNum++);

                // Tạo từng ô, truyền dữ liệu và áp dụng Style Viền
                Cell cell0 = row.createCell(0);
                cell0.setCellValue(o.getOrder_id());
                cell0.setCellStyle(dataStyle);

                Cell cell1 = row.createCell(1);
                cell1.setCellValue(o.getUser_id());
                cell1.setCellStyle(dataStyle);

                Cell cell2 = row.createCell(2);
                cell2.setCellValue(o.getOrder_date() != null ? o.getOrder_date().toString() : "");
                cell2.setCellStyle(dataStyle);

                Cell cell3 = row.createCell(3);
                cell3.setCellValue(o.getTotal_money());
                cell3.setCellStyle(dataStyle);

                Cell cell4 = row.createCell(4);
                cell4.setCellValue(o.getPayment_method() != null ? o.getPayment_method() : "");
                cell4.setCellStyle(dataStyle);

                Cell cell5 = row.createCell(5);
                cell5.setCellValue(o.getStatus_od() != null ? o.getStatus_od() : "");
                cell5.setCellStyle(dataStyle);
            }

            // Căn chỉnh độ rộng cột tự động
            for (int i = 0; i < columns.length; i++) {
                sheet.autoSizeColumn(i);
            }

            // 4. Thiết lập Header để tải về
            response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
            response.setHeader("Content-Disposition", "attachment; filename=Bao_Cao_Doanh_Thu_Technomous.xlsx");

            // 5. Viết dữ liệu ra luồng tải về của trình duyệt
            OutputStream out = response.getOutputStream();
            workbook.write(out);
            out.flush();
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Có lỗi xảy ra khi xuất file Excel: " + e.getMessage());
        }
    }
}