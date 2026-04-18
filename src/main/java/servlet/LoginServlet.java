    package servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import model.ConnectionDB;

public class LoginServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        try {
            Connection conn = ConnectionDB.getConnection();
            String sql = "SELECT username, role FROM users WHERE username=? AND password=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ps.setString(2, password);
            ResultSet rs = ps.executeQuery();

            if(rs.next()) {
                String role = rs.getString("role");
                HttpSession session = request.getSession();
                session.setAttribute("username", username);
                session.setAttribute("role", role);

                // Lấy full_name
                String fullName = username;
                String sqlInfo = "SELECT full_name FROM user_info WHERE username=?";
                PreparedStatement psInfo = conn.prepareStatement(sqlInfo);
                psInfo.setString(1, username);
                ResultSet rsInfo = psInfo.executeQuery();
                if(rsInfo.next()) fullName = rsInfo.getString("full_name");
                session.setAttribute("full_name", fullName);

                if("admin".equals(role)) response.sendRedirect(request.getContextPath()+"/admin/index.jsp");
                else response.sendRedirect(request.getContextPath()+"/user/index.jsp");
            } else response.sendRedirect("login.jsp?error=1");
        } catch(Exception e) { e.printStackTrace(); response.sendRedirect("login.jsp?error=1"); }
    }
}