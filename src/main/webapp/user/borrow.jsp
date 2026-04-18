<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, model.ConnectionDB" %>
<%
    String username = (String) session.getAttribute("username");
    String fullName = (String) session.getAttribute("full_name");
    if(username == null){ response.sendRedirect("../login.jsp"); return; }

    // Lấy danh sách sách có thể mượn
    List<String[]> availableBooks = new ArrayList<>();
    try {
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT code, title, quantity FROM books WHERE quantity > 0";
        PreparedStatement ps = conn.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();
        while(rs.next()) availableBooks.add(new String[]{rs.getString("code"), rs.getString("title"), String.valueOf(rs.getInt("quantity"))});
        rs.close(); ps.close(); conn.close();
    } catch(Exception e){ e.printStackTrace(); }

    // Lấy danh sách sách đang mượn
    List<String[]> borrowedBooks = new ArrayList<>();
    try {
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT b.book_code, bo.title, b.borrow_date, b.due_date " +
                     "FROM borrowed b JOIN books bo ON b.book_code=bo.code " +
                     "WHERE b.reader_username=? AND b.return_date IS NULL";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, username);
        ResultSet rs = ps.executeQuery();
        while(rs.next()) borrowedBooks.add(new String[]{rs.getString("book_code"), rs.getString("title"), rs.getString("borrow_date"), rs.getString("due_date")});
        rs.close(); ps.close(); conn.close();
    } catch(Exception e){ e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Mượn sách - Thư viện</title>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header { height:60px; background:#4a69ad; color:white; display:flex; justify-content: space-between; align-items:center; padding:0 20px; }
.header .right-menu { display:flex; gap:20px; align-items:center; }
.header a { color:white; text-decoration:none; padding:6px 12px; background:#337ab7; border-radius:4px; }

.container { display:flex; min-height:100vh; }
.sidebar { width:220px; background:#3a5999; color:white; display:flex; flex-direction:column; padding-top:20px; }
.sidebar a { padding:12px 20px; color:white; text-decoration:none; display:flex; align-items:center; gap:10px;}
.sidebar a.active, .sidebar a:hover { background:#2d4373; }

.main { flex:1; padding:20px; }

.cards { display:flex; gap:20px; margin-bottom:20px; }
.card { flex:1; background:white; padding:15px; border-radius:5px; box-shadow:0 2px 5px rgba(0,0,0,0.1); }

table { width:100%; border-collapse: collapse; background:white; margin-top:20px;}
th, td { border:1px solid #555; padding:8px 12px; text-align:center;}
th { background:#337ab7; color:white; }
tr:nth-child(even){ background:#f2f2f2; }

form select, form input[type=date], form input[type=submit] { padding:5px; margin-right:10px; }
</style>
</head>
<body>

<div class="header">
    <div>HỆ THỐNG QUẢN LÝ THƯ VIỆN</div>
    <div class="right-menu">
        👤 <%= fullName %>
        <a href="<%=request.getContextPath()%>/LogoutServlet">Đăng xuất</a>
    </div>
</div>

<div class="container">
    <div class="sidebar">
        <a href="index.jsp" >🏠 Trang chủ</a>
        <a href="../user/quanlysach.jsp">📚 Danh sách sách có thể mượn</a>
        <a href="borrow.jsp" class="active">📚 Mượn sách</a>
        <a href="return.jsp">📖 Trả sách</a>
        <a href="history.jsp">📜 Lịch sử</a>
    </div>

    <div class="main">
            <div class="cards">
        <div class="card">
            <h3>Số sách có thể mượn</h3>
            <p><%= availableBooks.size() %> cuốn</p>
        </div>
        <div class="card">
            <h3>Số sách đang mượn</h3>
            <p><%= borrowedBooks.size() %> cuốn</p>
        </div>
    </div>

<!-- Nút + Mượn sách -->
        <a href="borrowForm.jsp" style="display:inline-block; padding:10px 20px; background:#27ae60; color:white; border-radius:5px; text-decoration:none; margin-bottom:20px;">+ Mượn sách</a>

        <h3>Sách đang mượn</h3>
        <table>
            <tr><th>Mã sách</th><th>Tiêu đề</th><th>Ngày mượn</th><th>Ngày hẹn trả</th></tr>
            <% for(String[] b : borrowedBooks) { %>
            <tr>
                <td><%=b[0]%></td>
                <td><%=b[1]%></td>
                <td><%=b[2]%></td>
                <td><%=b[3]%></td>
            </tr>
            <% } %>
        </table>
    </div>
</div>
</body>
</html>