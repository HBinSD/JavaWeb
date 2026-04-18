<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.StatisticsDAO" %>
<%
    // Kiểm tra session role
    String role = (String) session.getAttribute("role");
    if(role == null){
        response.sendRedirect("../login.jsp");
        return;
    }

    String username = (String) session.getAttribute("full_name");

    // Lấy dữ liệu thống kê
    StatisticsDAO statsDAO = new StatisticsDAO();
    int totalBooks = statsDAO.getTotalBooks();
    int totalReaders = statsDAO.getTotalReaders();
    int borrowedBooks = statsDAO.getBooksBorrowed();
    int[] monthlyBorrow = statsDAO.getMonthlyBorrow();
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Trang Chủ - Thư viện</title>
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header {
    height:60px; background:#4a69ad; color:white; display:flex;
    justify-content: space-between; align-items:center; padding:0 20px;
}
.header .user { background:#d3d6db; color:#333; padding:5px 10px; border-radius:5px; }

.container { display:flex; min-height:100vh; }
.sidebar {
    width:220px; background:#3a5999; color:white; display:flex; flex-direction:column; padding-top:20px;
}
.sidebar a { padding:12px 20px; color:white; text-decoration:none; display:flex; align-items:center; gap:10px;}
.sidebar a.active, .sidebar a:hover { background:#2d4373; }

.main { flex:1; padding:20px; }
.cards { display:flex; gap:20px; margin-bottom:20px; }
.card { flex:1; background:white; padding:15px; border-radius:5px;
       display:flex; align-items:center; gap:10px; box-shadow:0 2px 5px rgba(0,0,0,0.1); }

.chart-container {
    background:white; padding:20px; border-radius:5px; box-shadow:0 2px 5px rgba(0,0,0,0.1);
    height:300px; margin-top:20px;
}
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
        <a href="#" class="active">🏠 Trang chủ</a>
        <a href="quanlysach.jsp">📊 Quản lý sách</a>
        <a href="manageReaders.jsp">👥 Quản lý độc giả</a>
        <a href="#">📈 Thống kê</a>

    </div>

    <div class="main">
        <div class="cards">
            <div class="card">📚 Tổng sách: <%= totalBooks %></div>
            <div class="card">👥 Độc giả: <%= totalReaders %></div>
            <div class="card">📖 Đang mượn: <%= borrowedBooks %></div>
        </div>

        <div class="chart-container">
            <canvas id="borrowChart"></canvas>
        </div>
    </div>
</div>

<script>
const ctx = document.getElementById('borrowChart').getContext('2d');
const data = {
    labels: ['T1','T2','T3','T4','T5','T6','T7','T8','T9','T10','T11','T12'],
    datasets: [{
        label: 'Số sách mượn',
        data: <%= java.util.Arrays.toString(monthlyBorrow) %>,
        backgroundColor: '#5dade2'
    }]
};

new Chart(ctx, {
    type: 'bar',
    data: data,
    options: {
        responsive: true,
        maintainAspectRatio: false,
        scales: { y: { beginAtZero: true } }
    }
});
</script>

</body>
</html>