<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.Connection"%>
<%@page import="model.ConnectionDB"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, model.Book, dao.BookDAO" %>

<%
    String username = (String) session.getAttribute("full_name");
    
    String searchTitle = request.getParameter("title");
    String searchAuthor = request.getParameter("author");
    String searchCategory = request.getParameter("category");
    String searchPublisher = request.getParameter("publisher");
    String searchYear = request.getParameter("year");

    BookDAO dao = new BookDAO();
    List<Book> booksList = dao.searchBooks(searchTitle, searchAuthor, searchCategory, searchPublisher, searchYear);

    
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Quản lý sách</title>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header {
    height: 60px; background:#4a69ad; color:white; display:flex;
    justify-content: space-between; align-items:center; padding:0 20px;
}
.header .user { background:#d3d6db; color:#333; padding:5px 10px; border-radius:5px; }

.container { display:flex; min-height: calc(100vh - 60px); }
.sidebar {
    width: 220px; background:#3a5999; color:white; display:flex; flex-direction:column; padding-top:20px;
}
.sidebar a { padding:12px 20px; color:white; text-decoration:none; display:flex; align-items:center; gap:10px;}
.sidebar a.active, .sidebar a:hover { background:#2d4373; }

.main { flex:1; padding:20px; }

.search-form {
    background:#d4e0f0; padding:15px; display:flex; align-items:center; gap:10px; flex-wrap:wrap;
}
.search-left { display:flex; gap:10px; flex-wrap:wrap; }
.search-left input, .search-left select { padding:5px 10px; }
.search-left button { padding:6px 12px; cursor:pointer; border:none; color:white; border-radius:4px; background:#2e6da4; }
.search-right a { padding:6px 12px; color:white; border-radius:4px; background:#337ab7; text-decoration:none; display:inline-block; text-align:center; }

table { width:100%; border-collapse:collapse; margin-top:20px; background:white;}
th, td { border:1px solid #555; padding:8px 12px; text-align:center;}
th { background:#337ab7; color:white; }
tr:nth-child(even){ background:#f2f2f2; }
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
        <a href="index.jsp" >🏠 Trang chủ</a>
        <a href="quanlysach.jsp" class="active">📊 Quản lý sách</a>
        <a href="manageReaders.jsp">👥 Quản lý độc giả</a>
        <a href="#">📈 Thống kê</a>
    </div>

    <div class="main">
        <div class="search-form">
            <form method="get" action="quanlysach.jsp" class="search-left">
                    <input type="text" name="title" placeholder="Tên sách" value="<%= request.getParameter("title") != null ? request.getParameter("title") : "" %>">
                    <input type="text" name="author" placeholder="Tác giả" value="<%= request.getParameter("author") != null ? request.getParameter("author") : "" %>">
                    <select name="category">
                        <option value="">Lĩnh vực</option>
                        <%-- Load categories từ DB --%>
                        <%
                            Connection conn = ConnectionDB.getConnection();
                            PreparedStatement psCat = conn.prepareStatement("SELECT code, name FROM categories");
                            ResultSet rsCat = psCat.executeQuery();
                            while(rsCat.next()){
                                String code = rsCat.getString("code");
                                String name = rsCat.getString("name");
                                String selected = code.equals(request.getParameter("category")) ? "selected" : "";
                        %>
                            <option value="<%= code %>" <%= selected %>><%= name %></option>
                        <% } rsCat.close(); psCat.close(); conn.close(); %>
                    </select>

                    <select name="publisher">
                        <option value="">Nhà xb</option>
                        <%-- Load distinct publisher từ books --%>
                        <%
                            conn = ConnectionDB.getConnection();
                            psCat = conn.prepareStatement("SELECT DISTINCT publisher FROM books");
                            rsCat = psCat.executeQuery();
                            while(rsCat.next()){
                                String pub = rsCat.getString("publisher");
                                String selected = pub.equals(request.getParameter("publisher")) ? "selected" : "";
                        %>
                            <option value="<%= pub %>" <%= selected %>><%= pub %></option>
                        <% } rsCat.close(); psCat.close(); conn.close(); %>
                    </select>

                    <select name="year">
                        <option value="">Năm xb</option>
                        <%
                            conn = ConnectionDB.getConnection();
                            psCat = conn.prepareStatement("SELECT DISTINCT year FROM books ORDER BY year DESC");
                            rsCat = psCat.executeQuery();
                            while(rsCat.next()){
                                String y = rsCat.getString("year");
                                String selected = y.equals(request.getParameter("year")) ? "selected" : "";
                        %>
                            <option value="<%= y %>" <%= selected %>><%= y %></option>
                        <% } rsCat.close(); psCat.close(); conn.close(); %>
                    </select>

                    <button type="submit">Tìm kiếm 🔍</button>
                </form>
            <div class="search-right">
                <a href="addBook.jsp">+ Thêm</a>
            </div>
        </div>
        
        

        <table>
            <thead>
                <tr>
                    <th>STT</th>
                    <th>Mã sách</th>
                    <th>Tên sách</th>
                    <th>Thể loại</th>
                    <th>Tên tác giả</th>
                    <th>Năm xuất bản</th>
                    <th>NXB</th>
                    <th>SL</th>
                    <th>Edit</th>
                </tr>
            </thead>
            <tbody>
            <%
                if(booksList != null && !booksList.isEmpty()){
                    int stt = 1;
                    for(Book b : booksList){
            %>
                <tr>
                    <td><%= stt++ %></td>
                    <td><%= b.getCode() %></td>
                    <td><%= b.getTitle() %></td>
                    <td><%= b.getCategories() %></td>
                    <td><%= b.getAuthor() %></td>
                    <td><%= b.getYear() %></td>
                    <td><%= b.getPublisher() %></td>
                    <td>
                        <%= b.getQuantity() %>
                   
                    </td>
                    <td><a href="editBook.jsp?code=<%= b.getCode() %>" style="margin-left:5px; padding:4px 8px; background:#27ae60; color:white; border-radius:4px; text-decoration:none;">Chỉnh sửa</a></td>
                </tr>
            <%
                    }
                } else {
            %>
                <tr><td colspan="7">Chưa có dữ liệu</td></tr>
            <%
                }
            %>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>