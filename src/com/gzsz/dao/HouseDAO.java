package com.gzsz.dao;

import com.gzsz.model.House;
import com.gzsz.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class HouseDAO {

    // ========== 系统管理员：全量查询（原有） ==========
    public List<House> getHouseList(Map<String, Object> params) {
        List<House> houseList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        StringBuilder sql = new StringBuilder("SELECT * FROM houses WHERE 1=1");

        if (params != null) {
            if (params.containsKey("houseNo")) {
                sql.append(" AND house_no LIKE ?");
            }
            if (params.containsKey("buildingNo")) {
                sql.append(" AND building_no LIKE ?");
            }
            if (params.containsKey("status")) {
                sql.append(" AND status = ?");
            }
        }
        sql.append(" ORDER BY create_time DESC");

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql.toString());
            int paramIndex = 1;

            if (params != null) {
                if (params.containsKey("houseNo")) {
                    pstmt.setString(paramIndex++, "%" + params.get("houseNo") + "%");
                }
                if (params.containsKey("buildingNo")) {
                    pstmt.setString(paramIndex++, "%" + params.get("buildingNo") + "%");
                }
                if (params.containsKey("status")) {
                    pstmt.setString(paramIndex++, (String) params.get("status"));
                }
            }

            rs = pstmt.executeQuery();
            while (rs.next()) {
                houseList.add(extractHouseFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return houseList;
    }

    // [MODIFIED] 物业管理员：按小区查询（带条件）
    public List<House> getHouseListByCommunity(Map<String, Object> params) {
        List<House> houseList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        StringBuilder sql = new StringBuilder("SELECT * FROM houses WHERE community_id = ?");

        if (params != null) {
            if (params.containsKey("houseNo")) {
                sql.append(" AND house_no LIKE ?");
            }
            if (params.containsKey("status")) {
                sql.append(" AND status = ?");
            }
        }
        sql.append(" ORDER BY create_time DESC");

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql.toString());
            int paramIndex = 1;

            Integer communityId = (Integer) params.get("communityId");
            pstmt.setInt(paramIndex++, communityId);

            if (params.containsKey("houseNo")) {
                pstmt.setString(paramIndex++, "%" + params.get("houseNo") + "%");
            }
            if (params.containsKey("status")) {
                pstmt.setString(paramIndex++, (String) params.get("status"));
            }

            rs = pstmt.executeQuery();
            while (rs.next()) {
                houseList.add(extractHouseFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return houseList;
    }

    // [MODIFIED] 物业管理员：获取某小区的房间总数
    public int getHouseCountByCommunity(int communityId) {
        String sql = "SELECT COUNT(*) FROM houses WHERE community_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, communityId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return 0;
    }

    // [MODIFIED] 物业管理员：获取某小区各状态房间数量
    public Map<String, Integer> getHouseStatusCountByCommunity(int communityId) {
        String sql = "SELECT status, COUNT(*) as count FROM houses WHERE community_id = ? GROUP BY status";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Map<String, Integer> statusCount = new HashMap<>();

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, communityId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                statusCount.put(rs.getString("status"), rs.getInt("count"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return statusCount;
    }

    // [MODIFIED] 物业管理员：获取某小区最近添加的房间
    public List<House> getRecentHousesByCommunity(int communityId, int limit) {
        List<House> houseList = new ArrayList<>();
        String sql = "SELECT * FROM houses WHERE community_id = ? ORDER BY create_time DESC LIMIT ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, communityId);
            pstmt.setInt(2, limit);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                houseList.add(extractHouseFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return houseList;
    }

    // [MODIFIED] 物业管理员：检查某小区内房屋编号是否重复
    public boolean isHouseNoExistInCommunity(String houseNo, int communityId) {
        String sql = "SELECT COUNT(*) FROM houses WHERE house_no = ? AND community_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, houseNo);
            pstmt.setInt(2, communityId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return false;
    }

    // ========== 原有方法（保持不变，但已修改SQL支持communityId） ==========
    public House getHouseById(int id) {
        String sql = "SELECT * FROM houses WHERE id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return extractHouseFromResultSet(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return null;
    }

    // [MODIFIED] 添加房间：增加community_id字段
    public boolean addHouse(House house) {
        String sql = "INSERT INTO houses (house_no, building_no, unit_no, room_no, address, " +
                "area, house_type, direction, status, monthly_fee, owner_id, community_id) " +   // 增加community_id
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            pstmt.setString(1, house.getHouseNo());
            pstmt.setString(2, house.getBuildingNo());
            pstmt.setString(3, house.getUnitNo());
            pstmt.setString(4, house.getRoomNo());
            pstmt.setString(5, house.getAddress());

            if (house.getArea() != null) {
                pstmt.setDouble(6, house.getArea());
            } else {
                pstmt.setNull(6, Types.DECIMAL);
            }

            pstmt.setString(7, house.getHouseType());
            pstmt.setString(8, house.getDirection());
            pstmt.setString(9, house.getStatus());
            pstmt.setDouble(10, house.getMonthlyFee());

            if (house.getOwnerId() != null) {
                pstmt.setInt(11, house.getOwnerId());
            } else {
                pstmt.setNull(11, Types.INTEGER);
            }

            // [MODIFIED] 设置community_id
            if (house.getCommunityId() != null) {
                pstmt.setInt(12, house.getCommunityId());
            } else {
                pstmt.setNull(12, Types.INTEGER);
            }

            int rows = pstmt.executeUpdate();

            if (rows > 0) {
                ResultSet generatedKeys = pstmt.getGeneratedKeys();
                if (generatedKeys.next()) {
                    house.setId(generatedKeys.getInt(1));
                }
                generatedKeys.close();
            }

            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(null, pstmt, conn);
        }
    }

    // [MODIFIED] 更新房间：增加community_id字段
    public boolean updateHouse(House house) {
        String sql = "UPDATE houses SET house_no = ?, building_no = ?, unit_no = ?, " +
                "room_no = ?, address = ?, area = ?, house_type = ?, direction = ?, " +
                "status = ?, monthly_fee = ?, owner_id = ?, community_id = ? WHERE id = ?";  // 增加community_id
        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, house.getHouseNo());
            pstmt.setString(2, house.getBuildingNo());
            pstmt.setString(3, house.getUnitNo());
            pstmt.setString(4, house.getRoomNo());
            pstmt.setString(5, house.getAddress());

            if (house.getArea() != null) {
                pstmt.setDouble(6, house.getArea());
            } else {
                pstmt.setNull(6, Types.DECIMAL);
            }

            pstmt.setString(7, house.getHouseType());
            pstmt.setString(8, house.getDirection());
            pstmt.setString(9, house.getStatus());
            pstmt.setDouble(10, house.getMonthlyFee());

            if (house.getOwnerId() != null) {
                pstmt.setInt(11, house.getOwnerId());
            } else {
                pstmt.setNull(11, Types.INTEGER);
            }

            // [MODIFIED] 设置community_id
            if (house.getCommunityId() != null) {
                pstmt.setInt(12, house.getCommunityId());
            } else {
                pstmt.setNull(12, Types.INTEGER);
            }

            pstmt.setInt(13, house.getId());

            int rows = pstmt.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(null, pstmt, conn);
        }
    }

    public boolean deleteHouse(int id) {
        String sql = "DELETE FROM houses WHERE id = ?";
        // ... 保持不变
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(null, pstmt, conn);
        }
    }

    public boolean isHouseNoExist(String houseNo) {
        String sql = "SELECT COUNT(*) FROM houses WHERE house_no = ?";
        // ... 保持不变
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, houseNo);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return false;
    }

    public int getTotalHouseCount() {
        String sql = "SELECT COUNT(*) FROM houses";
        // ... 保持不变
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return 0;
    }

    public Map<String, Integer> getHouseCountByStatus() {
        String sql = "SELECT status, COUNT(*) as count FROM houses GROUP BY status";
        // ... 保持不变
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Map<String, Integer> statusCount = new HashMap<>();
        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                statusCount.put(rs.getString("status"), rs.getInt("count"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return statusCount;
    }

    public List<House> getRecentHouses(int limit) {
        List<House> houseList = new ArrayList<>();
        String sql = "SELECT * FROM houses ORDER BY create_time DESC LIMIT ?";
        // ... 保持不变
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, limit);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                houseList.add(extractHouseFromResultSet(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return houseList;
    }

    // [MODIFIED] 从ResultSet提取时增加community_id
    private House extractHouseFromResultSet(ResultSet rs) throws SQLException {
        House house = new House();
        house.setId(rs.getInt("id"));
        house.setHouseNo(rs.getString("house_no"));
        house.setBuildingNo(rs.getString("building_no"));
        house.setUnitNo(rs.getString("unit_no"));
        house.setRoomNo(rs.getString("room_no"));
        house.setAddress(rs.getString("address"));
        house.setArea(rs.getDouble("area"));
        if (rs.wasNull()) house.setArea(null);
        house.setHouseType(rs.getString("house_type"));
        house.setDirection(rs.getString("direction"));
        house.setStatus(rs.getString("status"));
        house.setMonthlyFee(rs.getDouble("monthly_fee"));
        house.setOwnerId(rs.getInt("owner_id"));
        if (rs.wasNull()) house.setOwnerId(null);
        // [MODIFIED] 读取community_id
        house.setCommunityId(rs.getInt("community_id"));
        if (rs.wasNull()) house.setCommunityId(null);
        house.setCreateTime(rs.getTimestamp("create_time"));
        house.setUpdateTime(rs.getTimestamp("update_time"));
        return house;
    }
}