<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Đăng ký</title>
<style>
body {
    margin:0;
    font-family: Arial;
    background:#4a8acf;
    display:flex;
    justify-content:center;
    align-items:center;
    height:100vh;
}
.container {
    background:white;
    width:40%;
    border-radius:8px;
    box-shadow:0 4px 10px rgba(0,0,0,0.2);
    overflow:hidden;
}
.header {
    background:#4a8acf;
    color:white;
    padding:20px;
    text-align:center;
}
.header h2 { margin:0; }
.header p { font-size:12px; margin-top:5px; color:#e0e0e0; }

.form-container {
    padding:20px;
}
.form-container input[type=text],
.form-container input[type=password],
.form-container input[type=email],
.form-container input[type=date] {
    width:100%;
    padding:10px;
    margin-bottom:12px;
    border-radius:5px;
    border:1px solid #ccc;
    box-sizing:border-box;
}
.form-container input[type=submit] {
    width:100%;
    padding:10px;
    background:#27ae60;
    color:white;
    font-weight:bold;
    border:none;
    border-radius:5px;
    cursor:pointer;
    font-size:14px;
}
.form-container input[type=submit]:hover { background:#219150; }

.form-footer {
    text-align:center;
    margin-top:12px;
    font-size:13px;
}
.form-footer a { color:#2980b9; text-decoration:none; font-weight:bold; }
.form-footer a:hover { text-decoration:underline; }

.error { color:red; text-align:center; margin-bottom:10px; }
</style>
</head>
<body>

<div class="container">
    <div class="header">
        <h2>HỆ THỐNG QUẢN LÝ THƯ VIỆN</h2>
        <p>Vui lòng đăng ký để tiếp tục</p>
    </div>

    <div class="form-container">
        <% if(request.getParameter("error") != null){ %>
            <p class="error">Tài khoản đã tồn tại hoặc thông tin không hợp lệ!</p>
        <% } %>

        <form action="RegisterServlet" method="post">
            <input type="text" name="username" placeholder="Tên đăng nhập" required>
            <input type="password" name="password" placeholder="Mật khẩu" required>
            <input type="text" name="full_name" placeholder="Họ và tên" required>
            <input type="date" name="dob" placeholder="Ngày sinh">
            <input type="email" name="email" placeholder="Email">
            <input type="text" name="phone" placeholder="Số điện thoại">
            <input type="submit" value="Đăng ký">
        </form>

        <div class="form-footer">
            Bạn đã có tài khoản? <a href="login.jsp">Đăng nhập ngay</a>
        </div>
    </div>
</div>

</body>
</html>