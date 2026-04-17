package com.gzsz.util;

import java.math.BigDecimal;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.*;

public class DBUtil {

    private static final String URL = "jdbc:mysql://localhost:3306/rationality?useUnicode=true&characterEncoding=utf-8&serverTimezone=Asia/Shanghai";
    private static final String USER = "root";
    private static final String PASSWORD = "123456";
    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";

    static {
        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("数据库驱动加载失败", e);
        }
    }

    public static Connection getConnection() {
        try {
            return DriverManager.getConnection(URL, USER, PASSWORD);
        } catch (SQLException e) {
            throw new RuntimeException("数据库连接失败", e);
        }
    }

    // 通用关闭方法
    public static void close(ResultSet rs, Statement stmt, Connection conn) {
        try {
            if (rs != null) rs.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        try {
            if (stmt != null) stmt.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        try {
            if (conn != null) conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // 通用增删改
    public static int executeUpdate(String sql, Object... params) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            for (int i = 0; i < params.length; i++) {
                pstmt.setObject(i + 1, params[i]);
            }
            return pstmt.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("数据库操作失败", e);
        } finally {
            close(null, pstmt, conn);
        }
    }

    // 验证用户登录
    public static boolean validateUser(String username, String userpassword) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            String sql = "SELECT id FROM users WHERE username = ? AND userpassword = MD5(?) AND status = 1";
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            pstmt.setString(2, userpassword);
            rs = pstmt.executeQuery();
            return rs.next();
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            close(rs, pstmt, conn);
        }
    }

    /**
     * 获取用户信息
     */
    public static Map<String, Object> getUserInfo(String username) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Map<String, Object> userMap = null;

        try {
            String sql = "SELECT id, username, phone, role FROM users WHERE username = ? AND status = 1";
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                userMap = new HashMap<>();
                userMap.put("id", rs.getInt("id"));
                userMap.put("username", rs.getString("username"));
                userMap.put("phone", rs.getString("phone"));
                userMap.put("role", rs.getInt("role"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return userMap;
    }

    /**
     * 更新用户电话
     */
    public static int updateUserPhone(int userId, String phone) {
        String sql = "UPDATE users SET phone = ? WHERE id = ?";
        return executeUpdate(sql, phone, userId);
    }

    public static void updateLoginInfo(String username) {
        String sql = "UPDATE users SET last_login_time = NOW(), login_count = login_count + 1 WHERE username = ?";
        executeUpdate(sql, username);
    }

    public static int addUser(String username, String userpassword, String phone, int role) {
        String sql = "INSERT INTO users (username, userpassword, phone, role) VALUES (?, MD5(?), ?, ?)";
        return executeUpdate(sql, username, userpassword, phone, role);
    }

    public static boolean checkUsernameExists(String username) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            String sql = "SELECT id FROM users WHERE username = ?";
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();
            return rs.next();
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            close(rs, pstmt, conn);
        }
    }

    public static int changePassword(String username, String oldPassword, String newPassword) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            // 1. 验证旧密码
            String checkSql = "SELECT id FROM users WHERE username = ? AND userpassword = MD5(?)";
            conn = getConnection();
            pstmt = conn.prepareStatement(checkSql);
            pstmt.setString(1, username);
            pstmt.setString(2, oldPassword);
            ResultSet rs = pstmt.executeQuery();
            if (!rs.next()) {
                return 0; // 旧密码错误
            }
            rs.close();
            pstmt.close();

            // 2. 更新新密码
            String updateSql = "UPDATE users SET userpassword = MD5(?) WHERE username = ?";
            pstmt = conn.prepareStatement(updateSql);
            pstmt.setString(1, newPassword);
            pstmt.setString(2, username);
            return pstmt.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("修改密码失败", e);
        } finally {
            close(null, pstmt, conn);
        }
    }

    /**
     * 插入投诉建议记录
     */
    public static int insertComplaint(String type, String title, String content, int submitBy, int communityId) {
        String complaintNo = "C" + new SimpleDateFormat("yyyyMMddHHmmss").format(new Date())
                + (int)(Math.random() * 1000);
        String sql = "INSERT INTO complaints (complaint_no, type, title, content, submit_by, community_id, status) " +
                "VALUES (?, ?, ?, ?, ?, ?, 'pending')";
        return executeUpdate(sql, complaintNo, type, title, content, submitBy, communityId);
    }

    /**
     * 根据用户ID获取其所属小区ID（通过业主关联房屋）
     */
    public static Integer getUserCommunityId(int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            String sql = "SELECT h.community_id FROM owner o " +
                    "JOIN houses h ON o.id = h.owner_id " +
                    "WHERE o.user_id = ? LIMIT 1";
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return null;
    }

    /**
     * 获取管理员所管理的小区ID列表
     */
    public static List<Integer> getAdminCommunities(int adminId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Integer> list = new ArrayList<>();
        try {
            String sql = "SELECT community_id FROM admin_community WHERE admin_id = ?";
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, adminId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                list.add(rs.getInt(1));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return list;
    }

    /**
     * 根据小区ID获取小区名称
     * @param communityId 小区ID
     * @return 小区名称，若不存在则返回"未知小区"
     */
    public static String getCommunityNameById(int communityId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            String sql = "SELECT community_name FROM community WHERE id = ?";
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, communityId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getString("community_name");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return "未知小区";
    }

    /**
     * 获取管理员所管理的小区名称列表（方便直接使用）
     * @param adminId 管理员用户ID
     * @return 小区名称列表
     */
    public static List<String> getAdminCommunityNames(int adminId) {
        List<Integer> ids = getAdminCommunities(adminId);
        List<String> names = new ArrayList<>();
        for (int id : ids) {
            names.add(getCommunityNameById(id));
        }
        return names;
    }

    /**
     * 根据小区ID列表查询投诉建议（按时间倒序）
     */
    public static List<Map<String, Object>> getComplaintsByCommunityIds(List<Integer> communityIds, String status) {
        if (communityIds == null || communityIds.isEmpty()) {
            return new ArrayList<>();
        }
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Map<String, Object>> result = new ArrayList<>();
        StringBuilder inSql = new StringBuilder();
        for (int i = 0; i < communityIds.size(); i++) {
            if (i > 0) inSql.append(",");
            inSql.append("?");
        }
        String sql = "SELECT c.*, u.username as submit_username, u.phone as submit_phone " +
                "FROM complaints c " +
                "LEFT JOIN users u ON c.submit_by = u.id " +
                "WHERE c.community_id IN (" + inSql.toString() + ") ";
        if (status != null && !status.isEmpty()) {
            sql += " AND c.status = ?";
        }
        sql += " ORDER BY c.create_time DESC";

        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            int paramIndex = 1;
            for (Integer cid : communityIds) {
                pstmt.setInt(paramIndex++, cid);
            }
            if (status != null && !status.isEmpty()) {
                pstmt.setString(paramIndex, status);
            }
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("id", rs.getInt("id"));
                map.put("complaint_no", rs.getString("complaint_no"));
                map.put("type", rs.getString("type"));
                map.put("title", rs.getString("title"));
                map.put("content", rs.getString("content"));
                map.put("submit_by", rs.getInt("submit_by"));
                map.put("community_id", rs.getInt("community_id"));
                map.put("status", rs.getString("status"));
                map.put("priority", rs.getString("priority"));
                map.put("assigned_to", rs.getObject("assigned_to"));
                map.put("response", rs.getString("response"));
                map.put("response_by", rs.getObject("response_by"));
                map.put("response_time", rs.getTimestamp("response_time"));
                map.put("create_time", rs.getTimestamp("create_time"));
                map.put("submit_username", rs.getString("submit_username"));
                map.put("submit_phone", rs.getString("submit_phone"));
                result.add(map);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return result;
    }

    /**
     * 更新投诉建议回复和状态
     */
    public static int updateComplaintResponse(int complaintId, String response, int responderId, String newStatus) {
        String sql = "UPDATE complaints SET response = ?, response_by = ?, response_time = NOW(), status = ? WHERE id = ?";
        return executeUpdate(sql, response, responderId, newStatus, complaintId);
    }

    // ==================== 权限管理相关方法 ====================

    /**
     * 获取所有权限（平铺列表，用于构建树）
     */
    public static List<Map<String, Object>> getAllPermissions() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT id, name, parent_id, page_url, sort_order FROM permission ORDER BY sort_order";
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("id", rs.getInt("id"));
                map.put("name", rs.getString("name"));
                map.put("parentId", rs.getInt("parent_id"));
                map.put("pageUrl", rs.getString("page_url"));
                map.put("sortOrder", rs.getInt("sort_order"));
                list.add(map);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return list;
    }

    /**
     * 构建权限树（返回树形结构，每个节点包含 children 列表）
     */
    public static List<Map<String, Object>> getPermissionTree() {
        List<Map<String, Object>> all = getAllPermissions();
        Map<Integer, Map<String, Object>> map = new HashMap<>();
        List<Map<String, Object>> roots = new ArrayList<>();

        for (Map<String, Object> p : all) {
            map.put((Integer) p.get("id"), p);
            p.put("children", new ArrayList<Map<String, Object>>());
        }

        for (Map<String, Object> p : all) {
            Integer parentId = (Integer) p.get("parentId");
            if (parentId == 0) {
                roots.add(p);
            } else {
                Map<String, Object> parent = map.get(parentId);
                if (parent != null) {
                    ((List<Map<String, Object>>) parent.get("children")).add(p);
                }
            }
        }
        return roots;
    }

    /**
     * 根据角色ID获取已分配的权限ID列表（只返回叶子节点权限）
     */
    public static List<Integer> getPermissionIdsByRole(int roleId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Integer> list = new ArrayList<>();
        String sql = "SELECT permission_id FROM role_permission WHERE role_id = ?";
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, roleId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                list.add(rs.getInt("permission_id"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return list;
    }

    /**
     * 保存角色权限（先删除原有，再插入新权限）
     */
    public static boolean saveRolePermissions(int roleId, List<Integer> permissionIds) {
        Connection conn = null;
        PreparedStatement pstmtDel = null;
        PreparedStatement pstmtIns = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false);

            String delSql = "DELETE FROM role_permission WHERE role_id = ?";
            pstmtDel = conn.prepareStatement(delSql);
            pstmtDel.setInt(1, roleId);
            pstmtDel.executeUpdate();

            String insSql = "INSERT INTO role_permission (role_id, permission_id) VALUES (?, ?)";
            pstmtIns = conn.prepareStatement(insSql);
            for (Integer permId : permissionIds) {
                pstmtIns.setInt(1, roleId);
                pstmtIns.setInt(2, permId);
                pstmtIns.addBatch();
            }
            pstmtIns.executeBatch();

            conn.commit();
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            return false;
        } finally {
            close(null, pstmtDel, null);
            close(null, pstmtIns, null);
            close(null, null, conn);
        }
    }

    /**
     * 获取所有角色
     */
    public static List<Map<String, Object>> getRoles() {
        List<Map<String, Object>> list = new ArrayList<>();
        list.add(createRoleMap(1, "系统管理员"));
        list.add(createRoleMap(0, "物业管理员"));
        list.add(createRoleMap(2, "普通用户"));
        return list;
    }

    private static Map<String, Object> createRoleMap(int id, String name) {
        Map<String, Object> map = new HashMap<>();
        map.put("id", id);
        map.put("name", name);
        return map;
    }
    // ==================== 住户信息查询 ====================

    /**
     * 根据用户ID获取业主信息
     */
    public static Map<String, Object> getOwnerByUserId(int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Map<String, Object> owner = null;
        try {
            String sql = "SELECT id, name, phone, id_card FROM owner WHERE user_id = ?";
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                owner = new HashMap<>();
                owner.put("id", rs.getInt("id"));
                owner.put("name", rs.getString("name"));
                owner.put("phone", rs.getString("phone"));
                owner.put("idCard", rs.getString("id_card"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return owner;
    }

    /**
     * 根据业主ID获取房屋信息
     */
    public static Map<String, Object> getHouseByOwnerId(int ownerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Map<String, Object> house = null;
        try {
            String sql = "SELECT id, house_no, building_no, unit_no, room_no, community_id FROM houses WHERE owner_id = ?";
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, ownerId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                house = new HashMap<>();
                house.put("id", rs.getInt("id"));
                house.put("houseNo", rs.getString("house_no"));
                house.put("building_no", rs.getString("building_no"));
                house.put("unit_no", rs.getString("unit_no"));
                house.put("room_no", rs.getString("room_no"));
                house.put("community_id", rs.getInt("community_id"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return house;
    }

    /**
     * 根据手机号查询用户是否存在，返回userId，否则返回null
     */
    public static Integer getUserIdByPhone(String phone) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            String sql = "SELECT id FROM users WHERE phone = ?";
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, phone);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt("id");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return null;
    }
    // ==================== 收费管理相关方法 ====================

    /**
     * 获取指定小区下的所有房屋及业主信息（用于物业端下拉选择）
     * @param communityId 小区ID
     * @return List<Map> 包含房屋ID、楼栋号、房间号、业主姓名等
     */
    /**
     * 获取指定小区下的所有房屋及业主信息（仅返回已有业主的房屋，用于物业端下拉选择）
     */
    public static List<Map<String, Object>> getHousesWithOwnerByCommunity(int communityId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Map<String, Object>> list = new ArrayList<>();
        try {
            String sql = "SELECT h.id as house_id, h.house_no, h.building_no, h.unit_no, h.room_no, " +
                    "o.id as owner_id, o.name as owner_name, o.phone as owner_phone " +
                    "FROM houses h " +
                    "INNER JOIN owner o ON h.owner_id = o.id " +  // 关键：只返回有业主的房屋
                    "WHERE h.community_id = ? AND h.status != 'vacant' " +
                    "ORDER BY h.building_no, h.unit_no, h.room_no";
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, communityId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("houseId", rs.getInt("house_id"));
                map.put("houseNo", rs.getString("house_no"));
                map.put("buildingNo", rs.getString("building_no"));
                map.put("unitNo", rs.getString("unit_no"));
                map.put("roomNo", rs.getString("room_no"));
                map.put("ownerId", rs.getInt("owner_id"));
                map.put("ownerName", rs.getString("owner_name"));
                map.put("ownerPhone", rs.getString("owner_phone"));
                list.add(map);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return list;
    }

    /**
     * 生成唯一的缴费单号
     */
    public static String generatePaymentNo() {
        SimpleDateFormat sdf = new SimpleDateFormat("yyyyMMddHHmmss");
        String timestamp = sdf.format(new Date());
        int random = (int)(Math.random() * 10000);
        return "P" + timestamp + String.format("%04d", random);
    }

    /**
     * 插入缴费记录（直接写入 payments 表，不关联子账单）
     */
    public static int insertPayment(int houseId, String paymentType, BigDecimal amount,
                                    Date periodStart, Date periodEnd, int createBy) {
        String paymentNo = generatePaymentNo();
        String sql = "INSERT INTO payments (house_id, payment_no, payment_type, amount, " +
                "period_start, period_end, status, create_time, create_by) " +
                "VALUES (?, ?, ?, ?, ?, ?, 'unpaid', NOW(), ?)";
        return executeUpdate(sql, houseId, paymentNo, paymentType, amount,
                periodStart, periodEnd, createBy);
    }

    /**
     * 根据用户ID获取其拥有的房屋ID（用于用户端），并输出日志
     */
    public static Integer getHouseIdByUserId(int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            String sql = "SELECT h.id FROM owner o JOIN houses h ON o.id = h.owner_id WHERE o.user_id = ?";
            System.out.println("[DBUtil] getHouseIdByUserId SQL: " + sql + ", userId=" + userId);
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                int houseId = rs.getInt(1);
                System.out.println("[DBUtil] 用户 " + userId + " 关联的房屋ID: " + houseId);
                return houseId;
            } else {
                System.out.println("[DBUtil] 用户 " + userId + " 没有关联任何房屋");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return null;
    }

    /**
     * 根据房屋ID获取所有待缴费的账单，并输出日志
     */
    public static List<Map<String, Object>> getUnpaidPaymentsByHouseId(int houseId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Map<String, Object>> list = new ArrayList<>();
        try {
            String sql = "SELECT id, payment_no, payment_type, amount, period_start, period_end, create_time " +
                    "FROM payments WHERE house_id = ? AND status = 'unpaid' ORDER BY create_time DESC";
            System.out.println("[DBUtil] getUnpaidPaymentsByHouseId SQL: " + sql + ", houseId=" + houseId);
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, houseId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("id", rs.getInt("id"));
                map.put("paymentNo", rs.getString("payment_no"));
                map.put("paymentType", rs.getString("payment_type"));
                map.put("amount", rs.getBigDecimal("amount"));
                map.put("periodStart", rs.getDate("period_start"));
                map.put("periodEnd", rs.getDate("period_end"));
                map.put("createTime", rs.getTimestamp("create_time"));
                list.add(map);
            }
            System.out.println("[DBUtil] 房屋 " + houseId + " 的待缴费账单数量: " + list.size());
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return list;
    }

    /**
     * 直接查询所有未缴费账单（全局），用于调试
     */
    public static List<Map<String, Object>> getAllUnpaidPayments() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Map<String, Object>> list = new ArrayList<>();
        try {
            String sql = "SELECT id, house_id, payment_type, amount, status FROM payments WHERE status='unpaid'";
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("id", rs.getInt("id"));
                map.put("house_id", rs.getInt("house_id"));
                map.put("payment_type", rs.getString("payment_type"));
                map.put("amount", rs.getBigDecimal("amount"));
                map.put("status", rs.getString("status"));
                list.add(map);
            }
            System.out.println("[DBUtil] 全局未缴费账单总数: " + list.size());
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return list;
    }

    /**
     * 用户支付账单（通用）
     */
    public static boolean payPayment(int paymentId, BigDecimal actualAmount, String paymentMethod, int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            String sql = "UPDATE payments SET status = 'paid', actual_amount = ?, payment_date = CURDATE(), payment_method = ? WHERE id = ? AND status = 'unpaid'";
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setBigDecimal(1, actualAmount);
            pstmt.setString(2, paymentMethod);
            pstmt.setInt(3, paymentId);
            int rows = pstmt.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            close(null, pstmt, conn);
        }
    }
// ==================== 获取系统单价配置 ====================

    /**
     * 获取水费单价（元/吨）
     */
    public static double getWaterPrice() {
        String sql = "SELECT config_value FROM system_config WHERE config_key = 'water_price'";
        return getDoubleConfig(sql, 3.5);
    }

    /**
     * 获取电费单价（元/度）
     */
    public static double getElectricityPrice() {
        String sql = "SELECT config_value FROM system_config WHERE config_key = 'electricity_price'";
        return getDoubleConfig(sql, 0.68);
    }

    private static double getDoubleConfig(String sql, double defaultValue) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getDouble(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return defaultValue;
    }

// ==================== 插入水费/电费账单（带用量，正确返回ID） ====================

    /**
     * 插入水费账单（自动计算金额），返回生成的账单ID
     */
    public static int insertWaterBill(int houseId, double waterUsage, String billMonth, int createBy) {
        double price = getWaterPrice();
        double fee = waterUsage * price;
        String sql = "INSERT INTO water_bill (house_id, water_usage, water_fee, bill_month, status) VALUES (?, ?, ?, ?, 'unpaid')";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            pstmt.setInt(1, houseId);
            pstmt.setDouble(2, waterUsage);
            pstmt.setDouble(3, fee);
            pstmt.setString(4, billMonth);
            int affected = pstmt.executeUpdate();
            if (affected > 0) {
                rs = pstmt.getGeneratedKeys();
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return -1;
    }

    /**
     * 插入电费账单（自动计算金额），返回生成的账单ID
     */
    public static int insertElectricityBill(int houseId, double electricityUsage, String billMonth, int createBy) {
        double price = getElectricityPrice();
        double fee = electricityUsage * price;
        String sql = "INSERT INTO electricity_bill (house_id, electricity_usage, electricity_fee, bill_month, status) VALUES (?, ?, ?, ?, 'unpaid')";
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = getConnection();
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            pstmt.setInt(1, houseId);
            pstmt.setDouble(2, electricityUsage);
            pstmt.setDouble(3, fee);
            pstmt.setString(4, billMonth);
            int affected = pstmt.executeUpdate();
            if (affected > 0) {
                rs = pstmt.getGeneratedKeys();
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            close(rs, pstmt, conn);
        }
        return -1;
    }

    /**
     * 插入通用账单（物业费、维修费、停车费等）
     */
    public static int insertGeneralPayment(int houseId, String paymentType, BigDecimal amount,
                                           Date periodStart, Date periodEnd, int createBy) {
        String paymentNo = generatePaymentNo();
        String sql = "INSERT INTO payments (house_id, payment_no, payment_type, amount, " +
                "period_start, period_end, status, create_time, create_by) " +
                "VALUES (?, ?, ?, ?, ?, ?, 'unpaid', NOW(), ?)";
        return executeUpdate(sql, houseId, paymentNo, paymentType, amount, periodStart, periodEnd, createBy);
    }
}