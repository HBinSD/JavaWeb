package servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import model.ConnectionDB;

public class RegisterServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String fullName = request.getParameter("full_name");
        String dobStr = request.getParameter("dob");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");

        try {
            Connection conn = ConnectionDB.getConnection();

            // Kiểm tra username tồn tại chưa
            String sqlCheck = "SELECT username FROM users WHERE username=?";
            PreparedStatement psCheck = conn.prepareStatement(sqlCheck);
            psCheck.setString(1, username);
            ResultSet rs = psCheck.executeQuery();
            if(rs.next()){
                response.sendRedirect("register.jsp?error=1");
                return;
            }

            // Thêm vào bảng users
            String sqlUser = "INSERT INTO users(username,password,role) VALUES(?, ?, 'user')";
            PreparedStatement psUser = conn.prepareStatement(sqlUser);
            psUser.setString(1, username);
            psUser.setString(2, password);
            psUser.executeUpdate();

            // Thêm vào bảng user_info
            String sqlInfo = "INSERT INTO user_info(username, full_name, dob, email, phone) VALUES(?,?,?,?,?)";
            PreparedStatement psInfo = conn.prepareStatement(sqlInfo);
            psInfo.setString(1, username);
            psInfo.setString(2, fullName);
            if(dobStr != null && !dobStr.isEmpty())
                psInfo.setDate(3, java.sql.Date.valueOf(dobStr));
            else
                psInfo.setDate(3, null);
            psInfo.setString(4, email);
            psInfo.setString(5, phone);
            psInfo.executeUpdate();

            response.sendRedirect("login.jsp");
        } catch(Exception e){
            e.printStackTrace();
            response.sendRedirect("register.jsp?error=1");
        }
    }
}