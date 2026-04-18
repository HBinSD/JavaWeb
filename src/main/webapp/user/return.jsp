<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="model.ConnectionDB" %>
<%
    String username = (String) session.getAttribute("username");
    String fullName = (String) session.getAttribute("full_name");
    if(username==null){ response.sendRedirect("../login.jsp"); return; }

    List<String[]> borrowedBooks = new ArrayList<>();
    try {
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT b.id, bo.title, b.borrow_date, b.due_date " +
                     "FROM borrowed b JOIN books bo ON b.book_code=bo.code " +
                     "WHERE b.reader_username=? AND b.return_date IS NULL";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, username);
        ResultSet rs = ps.executeQuery();
        while(rs.next()){
            borrowedBooks.add(new String[]{
                rs.getString("id"),
                rs.getString("title"),
                rs.getString("borrow_date"),
                rs.getString("due_date")
            });
        }
        rs.close(); ps.close(); conn.close();
    } catch(Exception e){ e.printStackTrace(); }

    java.util.Date today = new java.util.Date();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Trả sách</title>
<style>
body { font-family: Arial; background:#f0f2f5; margin:0; }
.header { height:60px; background:#4a69ad; color:white; display:flex; justify-content: space-between; align-items:center; padding:0 20px; }
.header .right-menu { display:flex; gap:20px; align-items:center; }
.header a { color:white; text-decoration:none; padding:6px 12px; background:#337ab7; border-radius:4px; }

.sidebar { width:220px; background:#3a5999; color:white; float:left; min-height:100vh; padding-top:20px; }
.sidebar a { display:block; color:white; padding:12px 20px; text-decoration:none; }
.sidebar a.active, .sidebar a:hover { background:#2d4373; }
.main { margin-left:220px; padding:20px; }
table { width:100%; border-collapse:collapse; background:white; }
th, td { border:1px solid #555; padding:8px 12px; text-align:center; }
th { background:#337ab7; color:white; }
tr:nth-child(even){ background:#f2f2f2; }
button { padding:6px 12px; cursor:pointer; }
.status { font-weight:bold; }
.status.on-time { color:green; }
.status.late { color:red; }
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
<div class="sidebar">
    <a href="index.jsp">🏠 Trang chủ</a>
    <a href="../user/quanlysach.jsp">📚 Danh sách sách có thể mượn</a>
    <a href="borrow.jsp">📚 Mượn sách</a>
    <a href="return.jsp" class="active">📖 Trả sách</a>
    <a href="history.jsp">📜 Lịch sử</a>
</div>
<div class="main">
<h2>Sách đang mượn</h2>
<table>
<tr><th>Tiêu đề</th><th>Ngày mượn</th><th>Ngày hẹn trả</th><th>Trạng thái</th><th>Trả sách</th></tr>
<% for(String[] b : borrowedBooks) { 
       java.sql.Date dueDate = java.sql.Date.valueOf(b[3]);
       boolean late = today.after(dueDate);
%>
<tr>
    <td><%= b[1] %></td>
    <td><%= b[2] %></td>
    <td><%= b[3] %></td>
    <td class="status <%= late ? "late" : "on-time" %>">
        <%= late ? "Quá hạn" : "Chưa đến hạn" %>
    </td>
    <td>
        <form action="<%=request.getContextPath()%>/ReturnServlet" method="post">
            <input type="hidden" name="borrow_id" value="<%= b[0] %>">
            <input type="submit" value="Trả">
        </form>
    </td>
</tr>
<% } %>
</table>
</div>
</body>
</html>