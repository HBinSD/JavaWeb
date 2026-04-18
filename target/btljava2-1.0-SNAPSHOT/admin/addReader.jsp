<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, model.ConnectionDB" %>
<%
    String role = (String) session.getAttribute("role");
    if(role == null || !"admin".equals(role)){
        response.sendRedirect("../login.jsp");
        return;
    }
    String adminName = (String) session.getAttribute("full_name");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Thêm độc giả</title>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header { height:60px; background:#4a69ad; color:white; display:flex; justify-content:space-between; align-items:center; padding:0 20px; }
.header .user { display:flex; align-items:center; gap:10px; background:#d3d6db; color:#333; padding:5px 10px; border-radius:5px; }
.container { display:flex; min-height:100vh; }
.sidebar { width:220px; background:#3a5999; color:white; display:flex; flex-direction:column; padding-top:20px; }
.sidebar a { padding:12px 20px; color:white; text-decoration:none; display:flex; gap:10px;}
.sidebar a.active, .sidebar a:hover { background:#2d4373; }
.main { flex:1; padding:20px; background:white; margin:20px; border-radius:8px; max-width:100%; }

.main h2 { margin-bottom:20px; }
.main form label { display:block; margin:8px 0 3px; }
.main form input[type=text], .main form input[type=date], .main form input[type=email] { width:100%; padding:8px; margin-bottom:10px; border-radius:4px; border:1px solid #ccc; }
.main form input[type=submit], .main form input[type=button] { padding:10px 20px; border:none; border-radius:4px; cursor:pointer; margin-right:10px; }
.main form input[type=submit]{ background:#27ae60; color:white; font-weight:bold; }
.main form input[type=submit]:hover{ background:#219150; }
.main form input[type=button]{ background:#bdc3c7; }
.error { color:red; text-align:center; margin-bottom:10px; }
</style>
</head>
<body>

<div class="header">
    <div>HỆ THỐNG QUẢN LÝ THƯ VIỆN</div>
    <div class="user">👤 <%= adminName %> <a href="<%=request.getContextPath()%>/LogoutServlet" style="background:#d9534f;color:white;padding:4px 8px;border-radius:4px;text-decoration:none;">Đăng xuất</a></div>
</div>

<div class="container">
    <div class="sidebar">
        <a href="../admin/index.jsp">🏠 Trang chủ</a>
        <a href="quanlysach.jsp">📊 Quản lý sách</a>
        <a href="manageReaders.jsp" class="active">👥 Quản lý độc giả</a>
        <a href="statistics.jsp">📈 Thống kê</a>
    </div>

    <div class="main">
        <h2>Thêm độc giả mới</h2>

        <% if(request.getParameter("error") != null){ %>
            <p class="error">Tài khoản đã tồn tại hoặc thông tin không hợp lệ!</p>
        <% } %>

        <form action="<%=request.getContextPath()%>/AddUserServlet" method="post">
            <label>Username:</label>
            <input type="text" name="username" required>

            <label>Họ tên:</label>
            <input type="text" name="full_name" required>

            <label>Ngày sinh:</label>
            <input type="date" name="dob">

            <label>Email:</label>
            <input type="email" name="email">

            <label>Số điện thoại:</label>
            <input type="text" name="phone">

            <input type="submit" value="Thêm">
            <input type="button" value="Hủy" onclick="window.location='manageReaders.jsp';">
        </form>
    </div>
</div>

</body>
</html>