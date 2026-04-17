package com.gzsz.dao;

import com.gzsz.bean.Building;
import com.gzsz.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BuildingDAO {

    // 根据小区ID获取楼栋列表
    public List<Building> getBuildingsByCommunityId(int communityId) {
        List<Building> list = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT b.*, c.community_name FROM building b " +
                "LEFT JOIN community c ON b.community_id = c.id " +
                "WHERE b.community_id = ? ORDER BY b.building_no";

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, communityId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                Building building = mapResultSetToBuilding(rs);
                list.add(building);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return list;
    }

    // 根据楼栋ID获取楼栋信息
    public Building getBuildingById(int id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT b.*, c.community_name FROM building b " +
                "LEFT JOIN community c ON b.community_id = c.id " +
                "WHERE b.id = ?";

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                return mapResultSetToBuilding(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return null;
    }

    // 添加楼栋
    public boolean addBuilding(Building building) {
        String sql = "INSERT INTO building (community_id, building_no, building_name, " +
                "total_floors, total_units, total_rooms, status, coord_x, coord_y, color, " +
                "polygon_coords, building_type, area_size) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try {
            int result = DBUtil.executeUpdate(sql,
                    building.getCommunityId(),
                    building.getBuildingNo(),
                    building.getBuildingName(),
                    building.getTotalFloors(),
                    building.getTotalUnits(),
                    building.getTotalRooms(),
                    building.getStatus(),
                    building.getCoordX(),
                    building.getCoordY(),
                    building.getColor(),
                    building.getPolygonCoords(),
                    building.getBuildingType(),
                    building.getAreaSize()
            );
            return result > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 更新楼栋信息
    public boolean updateBuilding(Building building) {
        String sql = "UPDATE building SET building_no = ?, building_name = ?, " +
                "total_floors = ?, total_units = ?, total_rooms = ?, status = ?, " +
                "coord_x = ?, coord_y = ?, color = ?, polygon_coords = ?, " +
                "building_type = ?, area_size = ?, update_time = NOW() " +
                "WHERE id = ?";

        try {
            int result = DBUtil.executeUpdate(sql,
                    building.getBuildingNo(),
                    building.getBuildingName(),
                    building.getTotalFloors(),
                    building.getTotalUnits(),
                    building.getTotalRooms(),
                    building.getStatus(),
                    building.getCoordX(),
                    building.getCoordY(),
                    building.getColor(),
                    building.getPolygonCoords(),
                    building.getBuildingType(),
                    building.getAreaSize(),
                    building.getId()
            );
            return result > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 更新楼栋多边形坐标
    public boolean updateBuildingPolygon(int buildingId, String polygonCoords) {
        String sql = "UPDATE building SET polygon_coords = ?, update_time = NOW() WHERE id = ?";

        try {
            int result = DBUtil.executeUpdate(sql, polygonCoords, buildingId);
            return result > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 删除楼栋
    public boolean deleteBuilding(int id) {
        String sql = "DELETE FROM building WHERE id = ?";

        try {
            int result = DBUtil.executeUpdate(sql, id);
            return result > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 切换楼栋状态
    public boolean toggleStatus(int id, int status) {
        String sql = "UPDATE building SET status = ?, update_time = NOW() WHERE id = ?";

        try {
            int result = DBUtil.executeUpdate(sql, status, id);
            return result > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // 获取小区内的楼栋数量
    public int getBuildingCount(int communityId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT COUNT(*) FROM building WHERE community_id = ? AND status = 1";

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

    // 获取小区内的总房间数
    public int getTotalRooms(int communityId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT SUM(total_rooms) FROM building WHERE community_id = ? AND status = 1";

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

    // 获取小区内启用楼栋的总楼层数
    public int getTotalFloors(int communityId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT SUM(total_floors) FROM building WHERE community_id = ? AND status = 1";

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

    // 获取小区内启用楼栋的总单元数
    public int getTotalUnits(int communityId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT SUM(total_units) FROM building WHERE community_id = ? AND status = 1";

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

    private Building mapResultSetToBuilding(ResultSet rs) throws SQLException {
        Building building = new Building();
        building.setId(rs.getInt("id"));
        building.setCommunityId(rs.getInt("community_id"));
        building.setBuildingNo(rs.getString("building_no"));
        building.setBuildingName(rs.getString("building_name"));
        building.setTotalFloors(rs.getInt("total_floors"));
        building.setTotalUnits(rs.getInt("total_units"));
        building.setTotalRooms(rs.getInt("total_rooms"));
        building.setStatus(rs.getInt("status"));
        building.setCreateTime(rs.getTimestamp("create_time"));
        building.setUpdateTime(rs.getTimestamp("update_time"));
        building.setCoordX(rs.getInt("coord_x"));
        building.setCoordY(rs.getInt("coord_y"));
        building.setColor(rs.getString("color"));
        building.setPolygonCoords(rs.getString("polygon_coords"));
        building.setBuildingType(rs.getString("building_type"));
        building.setAreaSize(rs.getDouble("area_size"));
        building.setCommunityName(rs.getString("community_name"));
        return building;
    }

    // 检查楼栋编号是否已存在
    public boolean isBuildingNoExists(int communityId, String buildingNo, int excludeId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT COUNT(*) FROM building WHERE community_id = ? AND building_no = ? AND id != ?";

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, communityId);
            pstmt.setString(2, buildingNo);
            pstmt.setInt(3, excludeId);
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

    // 获取小区内不同类型楼栋的数量
    public int getBuildingCountByType(int communityId, String buildingType) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT COUNT(*) FROM building WHERE community_id = ? AND building_type = ? AND status = 1";

        try {
            conn = DBUtil.getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, communityId);
            pstmt.setString(2, buildingType);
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
}