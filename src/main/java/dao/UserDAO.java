package dao;

import java.sql.*;
import java.util.*;
import model.ConnectionDB;
import model.User;

public class UserDAO {
    private Connection conn;
    public UserDAO() { conn = ConnectionDB.getConnection(); }

    public User getUserByUsername(String username) {
        User user = null;
        try {
            String sql = "SELECT u.username, u.role, ui.full_name, ui.phone, ui.email, ui.dob, " +
                         "(SELECT COUNT(*) FROM borrowed b WHERE b.reader_username=u.username AND b.return_date IS NULL) AS borrowed_count " +
                         "FROM users u LEFT JOIN user_info ui ON u.username=ui.username " +
                         "WHERE u.username=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) {
                user = new User();
                user.setUsername(rs.getString("username"));
                user.setRole(rs.getString("role"));
                user.setFullName(rs.getString("full_name"));
                user.setPhone(rs.getString("phone"));
                user.setEmail(rs.getString("email"));
                user.setDob(rs.getDate("dob"));
                user.setBorrowedCount(rs.getInt("borrowed_count"));
            }
        } catch(Exception e) { e.printStackTrace(); }
        return user;
    }

    public List<User> getAllUsers() {
        List<User> list = new ArrayList<>();
        try {
            String sql = "SELECT u.username, ui.full_name, ui.dob, ui.phone, ui.email, " +
                         "(SELECT COUNT(*) FROM borrowed b WHERE b.reader_username=u.username AND b.return_date IS NULL) AS borrowed_count " +
                         "FROM users u LEFT JOIN user_info ui ON u.username=ui.username WHERE u.role='user'";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while(rs.next()) {
                User u = new User();
                u.setUsername(rs.getString("username"));
                u.setFullName(rs.getString("full_name"));
                u.setDob(rs.getDate("dob"));
                u.setPhone(rs.getString("phone"));
                u.setEmail(rs.getString("email"));
                u.setBorrowedCount(rs.getInt("borrowed_count"));
                list.add(u);
            }
        } catch(Exception e) { e.printStackTrace(); }
        return list;
    }
    
     public List<String[]> getBorrowedBooks(String username){
        List<String[]> borrowed = new ArrayList<>();
        try (Connection conn = ConnectionDB.getConnection()){
            String sql = "SELECT b.book_code, bo.title, b.borrow_date, b.due_date " +
                         "FROM borrowed b " +
                         "JOIN books bo ON b.book_code = bo.code " +
                         "WHERE b.reader_username=? AND b.return_date IS NULL " +
                         "ORDER BY b.borrow_date DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ResultSet rs = ps.executeQuery();
            while(rs.next()){
                borrowed.add(new String[]{
                    rs.getString("book_code"),
                    rs.getString("title"),
                    rs.getString("borrow_date"),
                    rs.getString("due_date")
                });
            }
            rs.close(); ps.close();
        } catch(Exception e){ e.printStackTrace(); }
        return borrowed;
    }
}