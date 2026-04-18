<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="model.ConnectionDB" %>
<%
    String username = (String) session.getAttribute("username");
    String fullName = (String) session.getAttribute("full_name");
    if(username == null){ response.sendRedirect("../login.jsp"); return; }

    List<String[]> availableBooks = new ArrayList<>();
    try {
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT code, title, quantity FROM books WHERE quantity > 0";
        PreparedStatement ps = conn.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();
        while(rs.next()) availableBooks.add(new String[]{rs.getString("code"), rs.getString("title"), String.valueOf(rs.getInt("quantity"))});
        rs.close(); ps.close(); conn.close();
    } catch(Exception e){ e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Mượn sách</title>
<style>
body { font-family: Arial; background:#f0f2f5; margin:0; }
.header { height:60px; background:#4a69ad; color:white; display:flex; justify-content:space-between; align-items:center; padding:0 20px; }
.container { display:flex; min-height:100vh; }
.sidebar { width:220px; background:#3a5999; color:white; display:flex; flex-direction:column; padding-top:20px; }
.sidebar a { padding:12px 20px; color:white; text-decoration:none; display:flex; align-items:center; gap:10px; }
.sidebar a.active, .sidebar a:hover { background:#2d4373; }
.main { flex:1; padding:20px; background:white; margin:20px; border-radius:8px; max-width:700px; }
form label { display:block; margin-top:10px; }
form select, form input[type=date], form input[type=submit] { width:100%; padding:8px; margin-top:5px; border-radius:4px; border:1px solid #ccc; }
form input[type=submit] { background:#27ae60; color:white; font-weight:bold; border:none; margin-top:10px; cursor:pointer; }
form input[type=submit]:hover { background:#219150; }
form input[type=return]  { background: red ; color:white; font-weight:bold; border:none; margin-top:10px; cursor:pointer; }
.notice { margin-top:10px; font-weight:bold; color:red; }
</style>
</head>
<body>

<div class="header">
    <div>HỆ THỐNG QUẢN LÝ THƯ VIỆN</div>
    <div>👤 <%= fullName %> | <a href="<%=request.getContextPath()%>/LogoutServlet" style="color:white;">Đăng xuất</a></div>
</div>

<div class="container">
    <div class="sidebar">
        <a href="index.jsp">🏠 Trang chủ</a>
        <a href="../user/quanlysach.jsp">📚 Danh sách sách có thể mượn</a>
        <a href="borrowForm.jsp" class="active">📚 Mượn sách</a>
        <a href="return.jsp">📖 Trả sách</a>
        <a href="history.jsp">📜 Lịch sử</a>
    </div>

    <div class="main">
        <h2>Mượn sách</h2>
        <p class="notice">Phụ phí khi mượn sách: 50,000 VND</p>

        <form action="<%=request.getContextPath()%>/BorrowServlet" method="post">
            <label>Chọn sách:</label>
            <select name="book_code" required>
                <% for(String[] b : availableBooks){ %>
                    <option value="<%=b[0]%>"><%=b[1]%> (Số lượng: <%=b[2]%>)</option>
                <% } %>
            </select>

            <label>Thời gian hẹn trả:</label>
            <select name="due_option" required>
                <option value="day">1 Ngày</option>
                <option value="week">1 Tuần</option>
                <option value="month">1 Tháng</option>
            </select>

            <input type="submit" value="Xác nhận mượn">
            <input type="return" value="Hủy">
        </form>
    </div>
</div>

</body>
</html>