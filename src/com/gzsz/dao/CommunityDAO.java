package com.gzsz.dao;

import com.gzsz.bean.Community;
import com.gzsz.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CommunityDAO {

    // 获取所有小区
    public List<Community> getAllCommunities() {
        List<Community> list = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT * FROM community ORDER BY create_time DESC";

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Community community = mapResultSetToCommunity(rs);
                list.add(community);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return list;
    }

    // 搜索小区（带分页参数）
    public List<Community> searchCommunities(String keyword, String status, String city, int page, int pageSize) {
        List<Community> list = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        StringBuilder sql = new StringBuilder("SELECT * FROM community WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (community_name LIKE ? OR address LIKE ? OR property_company LIKE ?)");
            String likeKeyword = "%" + keyword + "%";
            params.add(likeKeyword);
            params.add(likeKeyword);
            params.add(likeKeyword);
        }

        if (status != null && !status.isEmpty()) {
            sql.append(" AND status = ?");
            params.add(Integer.parseInt(status));
        }

        if (city != null && !city.isEmpty()) {
            sql.append(" AND city = ?");
            params.add(city);
        }

        sql.append(" ORDER BY create_time DESC LIMIT ?, ?");
        params.add((page - 1) * pageSize);
        params.add(pageSize);

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql.toString());

            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

            rs = pstmt.executeQuery();
            while (rs.next()) {
                Community community = mapResultSetToCommunity(rs);
                list.add(community);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return list;
    }

    // 获取统计信息
    public int getTotalCommunities() {
        String sql = "SELECT COUNT(*) FROM community WHERE status = 1";
        return getCount(sql);
    }

    public int getTotalBuildings() {
        String sql = "SELECT SUM(total_buildings) FROM community WHERE status = 1";
        return getCount(sql);
    }

    public int getTotalResidents() {
        String sql = "SELECT SUM(total_residents) FROM community WHERE status = 1";
        return getCount(sql);
    }

    public double getTotalArea() {
        String sql = "SELECT SUM(total_area) FROM community WHERE status = 1";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return rs.getDouble(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return 0;
    }

    // 获取城市列表
    public List<String> getCities() {
        List<String> cities = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT DISTINCT city FROM community ORDER BY city";

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                cities.add(rs.getString("city"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return cities;
    }

    // 获取总记录数（用于分页）
    public int getTotalCount(String keyword, String status, String city) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM community WHERE 1=1");
        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (community_name LIKE ? OR address LIKE ? OR property_company LIKE ?)");
            String likeKeyword = "%" + keyword + "%";
            params.add(likeKeyword);
            params.add(likeKeyword);
            params.add(likeKeyword);
        }

        if (status != null && !status.isEmpty()) {
            sql.append(" AND status = ?");
            params.add(Integer.parseInt(status));
        }

        if (city != null && !city.isEmpty()) {
            sql.append(" AND city = ?");
            params.add(city);
        }

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql.toString());

            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }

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

    // 切换状态
    public boolean toggleStatus(int id, int status) {
        String sql = "UPDATE community SET status = ?, update_time = NOW() WHERE id = ?";

        try {
            int result = DBUtil.executeUpdate(sql, status, id);
            return result > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 删除小区
    public boolean deleteCommunity(int id) {
        String sql = "DELETE FROM community WHERE id = ?";

        try {
            int result = DBUtil.executeUpdate(sql, id);
            return result > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 添加小区
    public boolean addCommunity(Community community) {
        String sql = "INSERT INTO community (community_name, address, city, district, property_company, " +
                "property_fee, total_buildings, total_rooms, total_residents, total_area, status, " +
                "admin_id, description, contact_phone, contact_person) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try {
            int result = DBUtil.executeUpdate(sql,
                    community.getCommunityName(),
                    community.getAddress(),
                    community.getCity(),
                    community.getDistrict(),
                    community.getPropertyCompany(),
                    community.getPropertyFee(),
                    community.getTotalBuildings(),
                    community.getTotalRooms(),
                    community.getTotalResidents(),
                    community.getTotalArea(),
                    community.getStatus(),
                    community.getAdminId(),
                    community.getDescription(),
                    community.getContactPhone(),
                    community.getContactPerson()
            );
            return result > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 根据ID获取小区
    public Community getCommunityById(int id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT * FROM community WHERE id = ?";

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return mapResultSetToCommunity(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return null;
    }

    // 更新小区信息
    public boolean updateCommunity(Community community) {
        String sql = "UPDATE community SET community_name = ?, address = ?, city = ?, district = ?, " +
                "property_company = ?, property_fee = ?, total_buildings = ?, total_rooms = ?, " +
                "total_residents = ?, total_area = ?, status = ?, update_time = NOW(), " +
                "description = ?, contact_phone = ?, contact_person = ? WHERE id = ?";

        try {
            int result = DBUtil.executeUpdate(sql,
                    community.getCommunityName(),
                    community.getAddress(),
                    community.getCity(),
                    community.getDistrict(),
                    community.getPropertyCompany(),
                    community.getPropertyFee(),
                    community.getTotalBuildings(),
                    community.getTotalRooms(),
                    community.getTotalResidents(),
                    community.getTotalArea(),
                    community.getStatus(),
                    community.getDescription(),
                    community.getContactPhone(),
                    community.getContactPerson(),
                    community.getId()
            );
            return result > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    private int getCount(String sql) {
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

    private Community mapResultSetToCommunity(ResultSet rs) throws SQLException {
        Community community = new Community();
        community.setId(rs.getInt("id"));
        community.setCommunityName(rs.getString("community_name"));
        community.setAddress(rs.getString("address"));
        community.setCity(rs.getString("city"));
        community.setDistrict(rs.getString("district"));
        community.setPropertyCompany(rs.getString("property_company"));
        community.setPropertyFee(rs.getDouble("property_fee"));
        community.setTotalBuildings(rs.getInt("total_buildings"));
        community.setTotalRooms(rs.getInt("total_rooms"));
        community.setTotalResidents(rs.getInt("total_residents"));
        community.setTotalArea(rs.getDouble("total_area"));
        community.setStatus(rs.getInt("status"));
        community.setCreateTime(rs.getTimestamp("create_time"));
        community.setUpdateTime(rs.getTimestamp("update_time"));
        community.setAdminId(rs.getInt("admin_id"));
        community.setDescription(rs.getString("description"));
        community.setContactPhone(rs.getString("contact_phone"));
        community.setContactPerson(rs.getString("contact_person"));
        return community;
    }
}