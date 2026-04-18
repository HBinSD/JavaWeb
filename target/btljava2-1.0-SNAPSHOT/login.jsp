<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Đăng nhập hệ thống</title>
<style>
body {
    margin:0;
    font-family: Arial, sans-serif;
    background-color: #3b7bbf;
    display: flex;
    justify-content: center;
    align-items: center;
    height: 100vh;
}

.login-box {
    background: white;
    width: 40%;
    border-radius: 8px;
    overflow: hidden;
    box-shadow: 0 4px 15px rgba(0,0,0,0.2);
}

.login-header {
    background: #4a8acf;
    color: white;
    text-align: center;
    padding: 20px;
}

.login-header h2 {
    margin: 0;
    font-size: 22px;
}

.login-header p {
    margin: 5px 0 0 0;
    font-size: 14px;
}

.login-body {
    padding: 20px;
}

.login-body label {
    display: block;
    margin-top: 10px;
    font-size: 14px;
    color: #333;
}

.login-body input[type="text"],
.login-body input[type="password"] {
    width: 100%;
    padding: 10px;
    margin-top: 5px;
    border: 1px solid #ccc;
    border-radius: 4px;
    box-sizing: border-box;
}

.login-body input[type="submit"] {
    width: 100%;
    padding: 12px;
    background-color: #4CAF50;
    color: white;
    margin-top: 20px;
    border: none;
    border-radius: 4px;
    cursor: pointer;
    font-size: 16px;
}

.login-body input[type="submit"]:hover {
    background-color: #45a049;
}

.login-footer {
    text-align: center;
    padding: 15px;
    font-size: 13px;
    color: #555;
    border-top: 1px solid #ddd;
}

.login-footer a {
    color: #3b7bbf;
    text-decoration: none;
    font-weight: bold;
}
</style>
</head>
<body>

<div class="login-box">
    <div class="login-header">
        <h2>HỆ THỐNG QUẢN LÝ THƯ VIỆN</h2>
        <p>Vui lòng đăng nhập để tiếp tục</p>
    </div>

    <div class="login-body">
        <form action="LoginServlet" method="post">
            <label>Tên đăng nhập</label>
            <input type="text" name="username" required>
            
            <label>Mật khẩu</label>
            <input type="password" name="password" required>

            <input type="submit" value="ĐĂNG NHẬP">
        </form>

        <% if(request.getParameter("error") != null){ %>
            <p style="color:red; margin-top:10px;">Tên đăng nhập hoặc mật khẩu sai!</p>
        <% } %>
    </div>

    <div class="login-footer">
        Chưa có tài khoản? <a href="register.jsp">Đăng ký ngay</a>
    </div>
</div>

</body>
</html>