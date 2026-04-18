<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, model.Book, model.ConnectionDB" %>
<%
    String role = (String) session.getAttribute("role");
    if(role == null || !"admin".equals(role)){
        response.sendRedirect("../login.jsp");
        return;
    }

    String adminName = (String) session.getAttribute("full_name");
    String code = request.getParameter("code");
    if(code == null || code.isEmpty()){
        response.sendRedirect("quanlysach.jsp");
        return;
    }

    Book book = new Book();
    try{
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT b.code, b.title, b.author, b.categories, b.year, b.publisher, b.quantity, c.name AS category_name " +
                     "FROM books b JOIN categories c ON b.categories=c.code WHERE b.code=?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, code);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            book.setCode(rs.getString("code"));
            book.setTitle(rs.getString("title"));
            book.setAuthor(rs.getString("author"));
            book.setCategories(rs.getString("categories")); // lưu code
            book.setYear(rs.getInt("year"));
            book.setPublisher(rs.getString("publisher"));
            book.setQuantity(rs.getInt("quantity"));
        }
        rs.close(); ps.close(); conn.close();
    } catch(Exception e){ e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Sửa sách</title>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header { height:60px; background:#4a69ad; color:white; display:flex; justify-content: space-between; align-items:center; padding:0 20px; }
.header .user { display:flex; align-items:center; gap:10px; background:#d3d6db; color:#333; padding:5px 10px; border-radius:5px; }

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
    <div class="user">👤 <%= adminName %>
        <a href="<%=request.getContextPath()%>/LogoutServlet" style="background:#d9534f; color:white; padding:4px 8px; border-radius:4px; text-decoration:none;">Đăng xuất</a>
    </div>
</div>

<div class="container">
    <div class="sidebar">
        <a href="../admin/index.jsp">🏠 Trang chủ</a>
        <a href="quanlysach.jsp" class="active">📊 Quản lý sách</a>
        <a href="manageReaders.jsp">👥 Quản lý độc giả</a>
        <a href="statistics.jsp">📈 Thống kê</a>
    </div>

    <div class="main">
        <h2>Sửa thông tin sách</h2>
        <form action="<%=request.getContextPath()%>/EditBookServlet" method="post">
            <input type="hidden" name="code" value="<%= book.getCode() %>">

            <label>Tên sách:</label>
            <input type="text" name="title" value="<%= book.getTitle() %>" required>

            <label>Tác giả:</label>
            <input type="text" name="author" value="<%= book.getAuthor() %>" required>

            <label>Thể loại:</label>
            <select name="category" required>
                <%
                    try{
                        Connection conn = ConnectionDB.getConnection();
                        String sqlCat = "SELECT code, name FROM categories";
                        PreparedStatement psCat = conn.prepareStatement(sqlCat);
                        ResultSet rsCat = psCat.executeQuery();
                        while(rsCat.next()){
                            String codeCat = rsCat.getString("code");
                            String nameCat = rsCat.getString("name");
                            String selected = codeCat.equals(book.getCategories()) ? "selected" : "";
                %>
                    <option value="<%= codeCat %>" <%= selected %>><%= nameCat %></option>
                <%  } rsCat.close(); psCat.close(); conn.close();
                    }catch(Exception e){ e.printStackTrace(); }
                %>
            </select>

            <label>Năm xuất bản:</label>
            <input type="number" name="year" value="<%= book.getYear() %>" min="1900" max="2100" required>

            <label>Nhà xuất bản:</label>
            <input type="text" name="publisher" value="<%= book.getPublisher() %>" required>

            <label>Số lượng sách:</label>
            <input type="number" name="quantity" value="<%= book.getQuantity() %>" min="0" required>

            <input type="submit" value="Cập nhật">
            <input type="button" value="Hủy" onclick="window.location='quanlysach.jsp';">
        </form>
    </div>
</div>

</body>
</html>