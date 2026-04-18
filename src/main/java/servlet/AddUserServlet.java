package servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import model.ConnectionDB;

public class AddUserServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        // Lấy dữ liệu từ form
        request.setCharacterEncoding("UTF-8");
        String username = request.getParameter("username");
        String fullName = request.getParameter("full_name");
        String dob = request.getParameter("dob"); // định dạng yyyy-MM-dd
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");

        Connection conn = null;
        PreparedStatement psUser = null;
        PreparedStatement psInfo = null;

        try {
            
            conn = ConnectionDB.getConnection();
            conn.setAutoCommit(false); // transaction

            // 1. Thêm vào bảng users với role='user'
            String sqlUser = "INSERT INTO users(username, password, role) VALUES(?, ?, 'user')";
            psUser = conn.prepareStatement(sqlUser, Statement.RETURN_GENERATED_KEYS);
            psUser.setString(1, username);
            psUser.setString(2, "123456"); // Mật khẩu mặc định
            psUser.executeUpdate();

          

            // 2. Thêm vào bảng user_info
            String sqlInfo = "INSERT INTO user_info(username, full_name, phone, email, dob) VALUES(?, ?, ?, ?, ?)";
            psInfo = conn.prepareStatement(sqlInfo);
            psInfo.setString(1, username);
            psInfo.setString(2, fullName);
            psInfo.setString(3, phone);
            psInfo.setString(4, email);
            if(dob != null && !dob.isEmpty()) {
                psInfo.setDate(5, java.sql.Date.valueOf(dob));
            } else {
                psInfo.setDate(5, null);
            }
            psInfo.executeUpdate();

            conn.commit();

            // Chuyển hướng trở lại manageReaders.jsp
            response.sendRedirect("admin/manageReaders.jsp?success=1");

        } catch(Exception e){
            e.printStackTrace();
            try { if(conn != null) conn.rollback(); } catch(Exception ex) { ex.printStackTrace(); }
            response.sendRedirect("admin/manageReaders.jsp?error=1");
        } finally {
            try { if(psUser != null) psUser.close(); } catch(Exception e) {}
            try { if(psInfo != null) psInfo.close(); } catch(Exception e) {}
            try { if(conn != null) conn.close(); } catch(Exception e) {}
        }
    }
}