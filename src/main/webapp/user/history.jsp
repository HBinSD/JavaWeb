<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="model.ConnectionDB" %>
<%
    String username = (String) session.getAttribute("username");
    if(username == null){
        response.sendRedirect("../login.jsp");
        return;
    }
    
    String fullName = (String) session.getAttribute("full_name");

    List<String[]> historyList = new ArrayList<>();
    try{
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT b.book_code, bo.title, b.borrow_date, b.due_date, b.return_date, b.penalty " +
                     "FROM borrowed b JOIN books bo ON b.book_code=bo.code " +
                     "WHERE b.reader_username=? ORDER BY b.borrow_date DESC";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, username);
        ResultSet rs = ps.executeQuery();
        while(rs.next()){
            historyList.add(new String[]{
                rs.getString("book_code"),
                rs.getString("title"),
                rs.getString("borrow_date"),
                rs.getString("due_date"),
                rs.getString("return_date"),
                String.valueOf(rs.getDouble("penalty"))
            });
        }
        rs.close(); ps.close(); conn.close();
    }catch(Exception e){ e.printStackTrace(); }

    java.util.Date today = new java.util.Date();
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Lịch sử mượn/trả sách</title>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header { height:60px; background:#4a69ad; color:white; display:flex; justify-content:space-between; align-items:center; padding:0 20px; }
.header .right-menu { display:flex; gap:20px; align-items:center; }
.header a { color:white; text-decoration:none; padding:6px 12px; background:#337ab7; border-radius:4px; }

.container { display:flex; min-height:100vh; }
.sidebar { width:220px; background:#3a5999; color:white; display:flex; flex-direction:column; padding-top:20px; }
.sidebar a { padding:12px 20px; color:white; text-decoration:none; display:flex; align-items:center; gap:10px; }
.sidebar a.active, .sidebar a:hover { background:#2d4373; }

.main { flex:1; padding:20px; background:white; margin:20px; border-radius:8px; }

.cards { display:flex; gap:20px; margin-bottom:20px; }
.card { flex:1; background:white; padding:15px; border-radius:5px; box-shadow:0 2px 5px rgba(0,0,0,0.1); }

table { width:100%; border-collapse: collapse; margin-top:10px; background:white; }
th, td { border:1px solid #555; padding:8px 12px; text-align:center; }
th { background:#337ab7; color:white; }
tr:nth-child(even){ background:#f2f2f2; }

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

<div class="container">
    <div class="sidebar">
        <a href="index.jsp">🏠 Trang chủ</a>
        <a href="quanlysach.jsp">📚 Danh sách sách có thể mượn</a>
        <a href="borrow.jsp">📚 Mượn sách</a>
        <a href="return.jsp">📖 Trả sách</a>
        <a href="history.jsp" class="active">📜 Lịch sử</a>
    </div>

    <div class="main">
        <div class="cards">
            <div class="card">
                <h3>Tổng sách mượn</h3>
                <p><%= historyList.size() %> cuốn</p>
            </div>
        </div>

        <h2>Lịch sử mượn/trả sách</h2>
        <table>
            <tr>
                <th>Mã sách</th>
                <th>Tiêu đề</th>
                <th>Ngày mượn</th>
                <th>Ngày hẹn trả</th>
                <th>Ngày trả</th>
                <th>Trạng thái</th>
                <th>Phạt (VND)</th>
            </tr>
            <% for(String[] h : historyList){
                java.sql.Date dueDate = java.sql.Date.valueOf(h[3]);
                java.sql.Date returnDate = h[4] != null && !h[4].isEmpty() ? java.sql.Date.valueOf(h[4]) : null;
                boolean late = false;
                if(returnDate != null){
                    late = returnDate.after(dueDate);
                } else {
                    late = today.after(dueDate);
                }
            %>
            <tr>
                <td><%= h[0] %></td>
                <td><%= h[1] %></td>
                <td><%= h[2] %></td>
                <td><%= h[3] %></td>
                <td><%= h[4] != null ? h[4] : "-" %></td>
                <td class="status <%= late ? "late" : "on-time" %>">
                    <%= late ? "Quá hạn" : "Chưa đến hạn" %>
                </td>
                <td><%= h[5] %></td>
            </tr>
            <% } %>
        </table>
    </div>
</div>

</body>
</html>