<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, model.ConnectionDB" %>
<%
    // Kiểm tra session
    String username = (String) session.getAttribute("username");
    if(username == null){
        response.sendRedirect("../login.jsp");
        return;
    }

    // Lấy thông tin user từ DB
    String fullName = username;
    String dob = "";
    String phone = "";
    String email = "";

    try {
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT full_name, dob, phone, email FROM user_info WHERE username=?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, username);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            fullName = rs.getString("full_name");
            dob = rs.getString("dob");
            phone = rs.getString("phone");
            email = rs.getString("email");
        }
        rs.close(); ps.close(); conn.close();
    } catch(Exception e){
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Thông tin User</title>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header {
    height:60px; background:#4a69ad; color:white; display:flex;
    justify-content: space-between; align-items:center; padding:0 20px;
}
.header .right-menu { display:flex; gap:20px; align-items:center; }
.header a { color:white; text-decoration:none; padding:6px 12px; background:#337ab7; border-radius:4px; }

.container { display:flex; min-height:100vh; }
.sidebar {
    width:220px; background:#3a5999; color:white; display:flex; flex-direction:column; padding-top:20px;
}
.sidebar a { padding:12px 20px; color:white; text-decoration:none; display:flex; align-items:center; gap:10px;}
.sidebar a.active, .sidebar a:hover { background:#2d4373; }

.main { flex:1; padding:20px; background:white; margin:20px; border-radius:8px; }

.user-info { max-width:600px; margin:auto; }
.user-info h2 { margin-bottom:20px; }
.user-info table { width:100%; border-collapse: collapse; margin-bottom:10px; }
.user-info th, .user-info td { text-align:left; padding:8px; border-bottom:1px solid #ccc; }
.user-info a.button { display:inline-block; margin-top:10px; padding:8px 15px; background:#27ae60; color:white; text-decoration:none; border-radius:4px; }
.user-info a.button:hover { background:#219150; }
</style>
</head>
<body>

<div class="header">
    <div>HỆ THỐNG QUẢN LÝ THƯ VIỆN</div>
    <div class="right-menu">
        <span>👤 <%= fullName %></span>
        <a href="<%=request.getContextPath()%>/LogoutServlet">Đăng xuất</a>
    </div>
</div>

<div class="container">
    <div class="sidebar">
        <a href="../user/index.jsp" class="active">🏠 Trang chủ</a>
        <a href="../user/quanlysach.jsp">📚 Danh sách sách có thể mượn</a>
        <a href="../user/borrow.jsp">📚 Mượn sách</a>
        <a href="../user/return.jsp">📖 Trả sách</a>
        <a href="../user/history.jsp">📜 Lịch sử</a>
    </div>

    <div class="main">
        <div class="user-info">
            <h2>Thông tin người dùng</h2>
            <table>
                <tr><th>Họ tên</th><td><%= fullName %></td></tr>
                <tr><th>Username</th><td><%= username %></td></tr>
                <tr><th>Ngày sinh</th><td><%= dob %></td></tr>
                <tr><th>Số điện thoại</th><td><%= phone %></td></tr>
                <tr><th>Email</th><td><%= email %></td></tr>
            </table>
            <!-- Nút cập nhật -->
            <a class="button" href="editReader.jsp?username=<%=username%>">Cập nhật thông tin</a>
        </div>
    </div>
</div>

</body>
</html>
</html>