package com.gzsz.dao;

import com.gzsz.entity.ParkingFee;
import com.gzsz.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ParkingFeeDao {

    /**
     * 根据条件分页查询停车费记录
     * @param plate 车牌号（模糊查询）
     * @param status 缴费状态（null表示全部）
     * @param page 当前页码
     * @param pageSize 每页大小
     * @return 包含记录列表的List
     */
    public List<ParkingFee> findList(String plate, Integer status, int page, int pageSize) {
        List<ParkingFee> list = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder("SELECT * FROM parking_fee WHERE 1=1");
            List<Object> params = new ArrayList<>();

            if (plate != null && !plate.trim().isEmpty()) {
                sql.append(" AND plate_number LIKE ?");
                params.add("%" + plate.trim() + "%");
            }
            if (status != null) {
                sql.append(" AND status = ?");
                params.add(status);
            }
            sql.append(" ORDER BY entry_time DESC LIMIT ? OFFSET ?");

            pstmt = conn.prepareStatement(sql.toString());
            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }
            pstmt.setInt(params.size() + 1, pageSize);
            pstmt.setInt(params.size() + 2, (page - 1) * pageSize);

            // 调试输出
            System.out.println("【DEBUG】执行查询SQL: " + pstmt.toString());

            rs = pstmt.executeQuery();
            while (rs.next()) {
                ParkingFee fee = new ParkingFee();
                fee.setId(rs.getInt("id"));
                fee.setPlateNumber(rs.getString("plate_number"));
                fee.setParkingArea(rs.getString("parking_area"));
                fee.setParkingSpaceNumber(rs.getString("parking_space_number"));
                fee.setEntryTime(rs.getTimestamp("entry_time"));
                fee.setExitTime(rs.getTimestamp("exit_time"));
                fee.setParkingDuration(rs.getObject("parking_duration") != null ? rs.getInt("parking_duration") : null);
                fee.setFee(rs.getObject("fee") != null ? rs.getDouble("fee") : null);
                fee.setStatus(rs.getInt("status"));
                list.add(fee);
            }
            System.out.println("【DEBUG】查询到记录数: " + list.size());
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return list;
    }

    /**
     * 获取符合条件的总记录数
     */
    public int count(String plate, Integer status) {
        int total = 0;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM parking_fee WHERE 1=1");
            List<Object> params = new ArrayList<>();

            if (plate != null && !plate.trim().isEmpty()) {
                sql.append(" AND plate_number LIKE ?");
                params.add("%" + plate.trim() + "%");
            }
            if (status != null) {
                sql.append(" AND status = ?");
                params.add(status);
            }

            pstmt = conn.prepareStatement(sql.toString());
            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

            rs = pstmt.executeQuery();
            if (rs.next()) {
                total = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return total;
    }

    /**
     * 更新缴费状态
     */
    public boolean updateStatus(int id, int status) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE parking_fee SET status = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, status);
            pstmt.setInt(2, id);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(null, pstmt, conn);
        }
    }
}