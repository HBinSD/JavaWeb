<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.UserDAO, model.User, java.util.List" %>
<%
    String role = (String) session.getAttribute("role");
    if(role == null || !"admin".equals(role)){
        response.sendRedirect("../login.jsp");
        return;
    }
    String adminName = (String) session.getAttribute("full_name");

    UserDAO dao = new UserDAO();
    List<User> usersList = dao.getAllUsers(); // User có borrowedCount và getBorrowedBooks()
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Quản lý độc giả</title>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header { height:60px; background:#4a69ad; color:white; display:flex; justify-content:space-between; align-items:center; padding:0 20px; }
.header .user { background:#d3d6db; color:#333; padding:5px 10px; border-radius:5px; display:flex; gap:10px; align-items:center; }
.container { display:flex; min-height:100vh; }
.sidebar { width:220px; background:#3a5999; color:white; display:flex; flex-direction:column; padding-top:20px; }
.sidebar a { padding:12px 20px; color:white; text-decoration:none; display:flex; gap:10px;}
.sidebar a.active, .sidebar a:hover { background:#2d4373; }
.main { flex:1; padding:20px; background:white; margin:20px; border-radius:8px; max-width:100%; }
table { width:100%; border-collapse:collapse; margin-bottom:20px; }
th, td { border:1px solid #555; padding:8px 12px; text-align:center; }
th { background:#337ab7; color:white; }
tr:nth-child(even){ background:#f2f2f2; }
.accordion-label { cursor:pointer; color:#337ab7; text-decoration:underline; display:block; margin-top:5px; }
.accordion-content { display:none; margin-top:5px; }
input[type=checkbox] { display:none; }
input[type=checkbox]:checked + .accordion-label + .accordion-content { display:block; }
.borrowed-table { width:100%; border-collapse:collapse; }
.borrowed-table th, .borrowed-table td { border:1px solid #999; padding:5px; text-align:center; font-size:13px; }
.borrowed-table th { background:#5dade2; color:white; }
</style>
<script>
function confirmDelete(username, borrowedCount){
    if(borrowedCount > 0){
        return confirm("Người dùng này đang mượn " + borrowedCount + " cuốn sách. Bạn có chắc muốn xóa?");
    } else {
        return confirm("Bạn có chắc muốn xóa người dùng này?");
    }
}
</script>
</head>
<body>

<div class="header">
    <div>HỆ THỐNG QUẢN LÝ THƯ VIỆN</div>
    <div class="user">👤 <%= adminName %> 
        <a href="<%=request.getContextPath()%>/LogoutServlet" style="background:#d9534f;color:white;padding:4px 8px;border-radius:4px;text-decoration:none;">Đăng xuất</a>
    </div>
</div>

<div class="container">
    <div class="sidebar">
        <a href="../admin/index.jsp">🏠 Trang chủ</a>
        <a href="quanlysach.jsp">📊 Quản lý sách</a>
        <a href="manageReaders.jsp" class="active">👥 Quản lý độc giả</a>
        <a href="statistics.jsp">📈 Thống kê</a>
    </div>

    <div class="main">
        <h2>Danh sách độc giả</h2>
        <a href="addReader.jsp" style="padding:6px 12px; background:#27ae60; color:white; border-radius:4px; text-decoration:none;">+ Thêm độc giả</a>
        <br><br>
        <table>
            <tr>
                <th>Username</th>
                <th>Họ tên</th>
                <th>Ngày sinh</th>
                <th>Phone</th>
                <th>Email</th>
                <th>Đang mượn</th>
                <th>Thao tác</th>
            </tr>
            <% 
                for(User u: usersList){ 
                List<String[]> borrowedBooks = dao.getBorrowedBooks(u.getUsername());
            %>
            <tr>
                <td><%= u.getUsername() %></td>
                <td><%= u.getFullName() %></td>
                <td><%= u.getDob() != null ? u.getDob() : "" %></td>
                <td><%= u.getPhone() %></td>
                <td><%= u.getEmail() %></td>
                <td><%= u.getBorrowedCount() %></td>
                <td>
                    <a href="editReader.jsp?username=<%=u.getUsername()%>" style="margin-left:5px; padding:4px 8px; background:#27ae60; color:white; border-radius:4px; text-decoration:none;">Sửa</a> /
                    <a href="<%=request.getContextPath()%>/DeleteUserServlet?username=<%=u.getUsername()%>"  style="margin-left:5px; padding:4px 8px; background:#d9534f; color:white; border-radius:4px; text-decoration:none;"
                       onclick="return confirmDelete('<%=u.getUsername()%>', <%=u.getBorrowedCount()%>);">Xóa</a>
                </td>
            </tr>
            <tr>
                <td colspan="7">
                    <!-- Checkbox + label để xổ xuống sách đang mượn -->
                    <input type="checkbox" id="borrowed-<%=u.getUsername()%>">
                    <label class="accordion-label" for="borrowed-<%=u.getUsername()%>">Xem sách đang mượn</label>
                    <div class="accordion-content">
                        <table class="borrowed-table">
                            <tr><th>Mã sách</th><th>Tiêu đề</th><th>Ngày mượn</th><th>Ngày hẹn trả</th></tr>
                            <% for(String[] b : borrowedBooks){ %>
                            <tr>
                                <td><%= b[0] %></td>
                                <td><%= b[1] %></td>
                                <td><%= b[2] %></td>
                                <td><%= b[3] %></td>
                            </tr>
                            <% } %>
                        </table>
                    </div>
                </td>
            </tr>
            <% } %>
        </table>
    </div>
</div>
</body>
</html>