package servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.Calendar;
import model.ConnectionDB;

public class BorrowServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        String username = (String) request.getSession().getAttribute("username");
        if(username == null){
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String bookCode = request.getParameter("book_code");
        String dueOption = request.getParameter("due_option"); // day / week / month

        try {
            Connection conn = ConnectionDB.getConnection();
            conn.setAutoCommit(false);

            // Kiểm tra số lượng sách
            String sqlCheck = "SELECT quantity FROM books WHERE code=?";
            PreparedStatement psCheck = conn.prepareStatement(sqlCheck);
            psCheck.setString(1, bookCode);
            ResultSet rs = psCheck.executeQuery();

            if(rs.next() && rs.getInt("quantity") > 0){
                // Giảm số lượng sách
                String sqlUpdate = "UPDATE books SET quantity=quantity-1 WHERE code=?";
                PreparedStatement psUpdate = conn.prepareStatement(sqlUpdate);
                psUpdate.setString(1, bookCode);
                psUpdate.executeUpdate();
                psUpdate.close();

                // Tính due_date dựa trên option
                Calendar cal = Calendar.getInstance();
                switch(dueOption){
                    case "day": cal.add(Calendar.DAY_OF_MONTH, 1); break;
                    case "week": cal.add(Calendar.DAY_OF_MONTH, 7); break;
                    case "month": cal.add(Calendar.MONTH, 1); break;
                    default: cal.add(Calendar.DAY_OF_MONTH, 1); break;
                }
                java.sql.Date dueDate = new java.sql.Date(cal.getTimeInMillis());

                // Thêm bản ghi borrowed kèm phụ phí 50k
                String sqlBorrow = "INSERT INTO borrowed(book_code, reader_username, borrow_date, due_date, penalty) VALUES(?,?,GETDATE(),?,?)";
                PreparedStatement psBorrow = conn.prepareStatement(sqlBorrow);
                psBorrow.setString(1, bookCode);
                psBorrow.setString(2, username);
                psBorrow.setDate(3, dueDate);
                psBorrow.setDouble(4, 50000); // phụ phí mượn sách
                psBorrow.executeUpdate();
                psBorrow.close();

                conn.commit();
            } else {
                conn.rollback();
            }

            rs.close(); psCheck.close(); conn.close();
            response.sendRedirect(request.getContextPath() + "/user/borrow.jsp");

        } catch(Exception e){
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/user/borrow.jsp?error=1");
        }
    }
}