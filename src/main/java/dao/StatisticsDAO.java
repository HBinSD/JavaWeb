package dao;

import java.sql.*;
import model.ConnectionDB;

public class StatisticsDAO {
    
    private Connection conn;

    public StatisticsDAO() {
        this.conn = ConnectionDB.getConnection();
    }

    // Lấy tổng số sách
    public int getTotalBooks() {
        int total = 0;
        try {
            String sql = "SELECT SUM(quantity) AS total FROM books";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) total = rs.getInt("total");
        } catch(Exception e) {
            e.printStackTrace();
        }
        return total;
    }

    // Lấy số độc giả
    public int getTotalReaders() {
     int total = 0;
     try {
         // Đếm tất cả username có role = 'user'
         String sql = "SELECT COUNT(*) AS total FROM users WHERE role='user'";
         PreparedStatement ps = conn.prepareStatement(sql);
         ResultSet rs = ps.executeQuery();
         if(rs.next()) total = rs.getInt("total");
     } catch(Exception e) {
         e.printStackTrace();
     }
     return total;
 }

    // Lấy số sách đang mượn
    public int getBooksBorrowed() {
        int total = 0;
        try {
            String sql = "SELECT COUNT(*) AS total FROM borrowed WHERE return_date IS NULL";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) total = rs.getInt("total");
        } catch(Exception e) {
            e.printStackTrace();
        }
        return total;
    }
    
    public int[] getMonthlyBorrow() {
        int[] monthly = new int[12]; // T1 đến T7
        try {
            String sql = "SELECT MONTH(borrow_date) AS month, COUNT(*) AS cnt " +
                         "FROM borrowed GROUP BY MONTH(borrow_date)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while(rs.next()) {
                int m = rs.getInt("month");
                if(m >= 1 && m <= 12) {
                    monthly[m-1] = rs.getInt("cnt");
                }
            }
        } catch(Exception e) {
            e.printStackTrace();
        }
        return monthly;
    }
}