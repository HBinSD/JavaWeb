<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="model.ConnectionDB" %>
<%
    // Kiểm tra session role
    String role = (String) session.getAttribute("role");
    if(role == null){
        response.sendRedirect("../login.jsp");
        return;
    }

    String username = (String) session.getAttribute("full_name");
%>



<%
    // Lấy danh sách thể loại
    List<String[]> categories = new ArrayList<>();
    try{
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT code, name FROM categories";
        PreparedStatement ps = conn.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();
        while(rs.next()){
            categories.add(new String[]{ rs.getString("code"), rs.getString("name") });
        }
        rs.close(); ps.close(); conn.close();
    } catch(Exception e){ e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Thêm sách</title>
<style>
body { font-family: Arial; margin:0; background:#f0f2f5; }
.header {
    height:60px; background:#4a69ad; color:white; display:flex;
    justify-content: space-between; align-items:center; padding:0 20px;
}
.header .user { background:#d3d6db; color:#333; padding:5px 10px; border-radius:5px; }
.container { display:flex; min-height:100vh; }
.sidebar { width:220px; background:#3a5999; color:white; display:flex; flex-direction:column; padding-top:20px; }
.sidebar a { padding:12px 20px; color:white; text-decoration:none; display:flex; gap:10px; }
.sidebar a.active, .sidebar a:hover { background:#2d4373; }
.main { flex:1; padding:20px; background:white; margin:20px; border-radius:8px; max-width:100%; }

.main h2 { margin-bottom:20px; }
.main form label { display:block; margin:8px 0 3px; }
.main form input[type=text], .main form input[type=number], .main form select { width:100%; padding:8px; margin-bottom:10px; border-radius:4px; border:1px solid #ccc; }
.main form input[type=submit], .main form input[type=button] { padding:10px 20px; border:none; border-radius:4px; cursor:pointer; margin-right:10px; }
.main form input[type=submit]{ background:#27ae60; color:white; font-weight:bold; }
.main form input[type=submit]:hover{ background:#219150; }
.main form input[type=button]{ background:#bdc3c7; }
</style>
</head>
<body>

<div class="header">
    <div>HỆ THỐNG QUẢN LÝ THƯ VIỆN</div>
    <div class="user" style="display:flex; align-items:center; gap:10px;">
        👤 <%= username %>
        <a href="<%=request.getContextPath()%>/LogoutServlet" 
           style="background:#d9534f; color:white; padding:4px 8px; border-radius:4px; text-decoration:none;">
           Đăng xuất
        </a>
    </div>
</div>

<div class="container">
    <div class="sidebar">
        <a href="index.jsp">🏠 Trang chủ</a>
        <a href="quanlysach.jsp" class="active">📊 Quản lý sách</a>
        <a href="manageReaders.jsp">👥 Quản lý độc giả</a>
        <a href="#">📈 Thống kê</a>
    </div>

    <div class="main">
        <h2>Thêm sách</h2>
        <form action="<%=request.getContextPath()%>/AddBookServlet" method="post">
            <label>Tên sách:</label>
            <input type="text" name="title" required>

            <label>Tác giả:</label>
            <input type="text" name="author" required>

            <label>Thể loại:</label>
            <select name="category" required>
                <% for(String[] c : categories){ %>
                    <option value="<%=c[0]%>"><%=c[1]%></option>
                <% } %>
            </select>

            <label>Năm xuất bản:</label>
            <input type="number" name="year" min="1900" max="2100" required>

            <label>Nhà xuất bản:</label>
            <input type="text" name="publisher" required>

            <label>Số lượng sách:</label>
            <input type="number" name="quantity" min="1" value="1" required>

            <input type="submit" value="Thêm sách">
            <input type="button" value="Hủy" onclick="window.location='quanlysach.jsp';">
        </form>
    </div>
</div>

</body>
</html>