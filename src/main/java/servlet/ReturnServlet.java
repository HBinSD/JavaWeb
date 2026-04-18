package servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import model.ConnectionDB;

public class ReturnServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int borrowId = Integer.parseInt(request.getParameter("borrow_id"));
        try {
            Connection conn = ConnectionDB.getConnection();
            conn.setAutoCommit(false);

            // Lấy thông tin sách và due_date
            String sql = "SELECT book_code, due_date FROM borrowed WHERE id=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, borrowId);
            ResultSet rs = ps.executeQuery();
            if(rs.next()){
                String bookCode = rs.getString("book_code");
                java.sql.Date dueDateSQL = rs.getDate("due_date");
                java.util.Date dueDate = new java.util.Date(dueDateSQL.getTime());
                java.util.Date today = new java.util.Date();

                long diff = today.getTime() - dueDate.getTime();
                int daysLate = (int)(diff / (1000*60*60*24));
                double penalty = 0;
                if(daysLate > 0){
                    penalty = daysLate * 1000 * 0.1; // ví dụ 10% * số ngày * 1000 VND
                }

                // Cập nhật borrowed
                String sqlUpdate = "UPDATE borrowed SET return_date=GETDATE(), penalty=? WHERE id=?";
                PreparedStatement psUpdate = conn.prepareStatement(sqlUpdate);
                psUpdate.setDouble(1, penalty);
                psUpdate.setInt(2, borrowId);
                psUpdate.executeUpdate();

                // Tăng quantity sách
                String sqlBook = "UPDATE books SET quantity=quantity+1 WHERE code=?";
                PreparedStatement psBook = conn.prepareStatement(sqlBook);
                psBook.setString(1, bookCode);
                psBook.executeUpdate();

                conn.commit();
            }

            rs.close(); ps.close(); conn.close();
            response.sendRedirect(request.getContextPath()+"/user/return.jsp");
        } catch(Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath()+"/user/return.jsp");
        }
    }
}