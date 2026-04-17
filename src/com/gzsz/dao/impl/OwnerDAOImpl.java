// OwnerDAOImpl.java - 修复版本
package com.gzsz.dao.impl;

import com.gzsz.dao.OwnerDAO;
import com.gzsz.model.Owner;
import com.gzsz.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class OwnerDAOImpl implements OwnerDAO {

    // ========== 原有方法的实现需要修改以支持新字段 ==========

    @Override
    public boolean addOwner(Owner owner) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            // 扩展SQL以包含新字段
            String sql = "INSERT INTO owner (user_id, name, phone, address, id_card, email, gender, age, " +
                    "room_number, building_number, area, purchase_date, status, wechat, emergency_contact, " +
                    "emergency_phone, nationality, marital_status, education, occupation, unit_no, floor_no, " +
                    "room_type, room_status, move_in_date, contract_start_date, contract_end_date, " +
                    "ownership_type, property_right_no, remark, id_card_front, id_card_back, " +
                    "property_certificate, contract_file, avatar, birth_date, create_by, last_update_by, " +
                    "id_card_verified, create_time) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())";

            pstmt = conn.prepareStatement(sql);

            int index = 1;
            pstmt.setInt(index++, owner.getUserId());
            pstmt.setString(index++, owner.getName());
            pstmt.setString(index++, owner.getPhone());
            pstmt.setString(index++, owner.getAddress());
            pstmt.setString(index++, owner.getIdCard());
            pstmt.setString(index++, owner.getEmail());
            pstmt.setInt(index++, owner.getGender());

            if (owner.getAge() > 0) {
                pstmt.setInt(index++, owner.getAge());
            } else {
                pstmt.setNull(index++, Types.INTEGER);
            }

            pstmt.setString(index++, owner.getRoomNumber());
            pstmt.setString(index++, owner.getBuildingNumber());

            if (owner.getArea() > 0) {
                pstmt.setDouble(index++, owner.getArea());
            } else {
                pstmt.setNull(index++, Types.DOUBLE);
            }

            if (owner.getPurchaseDate() != null) {
                pstmt.setDate(index++, new java.sql.Date(owner.getPurchaseDate().getTime()));
            } else {
                pstmt.setNull(index++, Types.DATE);
            }

            pstmt.setInt(index++, owner.getStatus());

            // 设置新增字段
            setNullableString(pstmt, index++, owner.getWechat());
            setNullableString(pstmt, index++, owner.getEmergencyContact());
            setNullableString(pstmt, index++, owner.getEmergencyPhone());
            setNullableString(pstmt, index++, owner.getNationality());
            setNullableString(pstmt, index++, owner.getMaritalStatus());
            setNullableString(pstmt, index++, owner.getEducation());
            setNullableString(pstmt, index++, owner.getOccupation());
            setNullableString(pstmt, index++, owner.getUnitNo());

            if (owner.getFloorNo() != null) {
                pstmt.setInt(index++, owner.getFloorNo());
            } else {
                pstmt.setNull(index++, Types.INTEGER);
            }

            setNullableString(pstmt, index++, owner.getRoomType());
            setNullableString(pstmt, index++, owner.getRoomStatus());

            if (owner.getMoveInDate() != null) {
                pstmt.setDate(index++, new java.sql.Date(owner.getMoveInDate().getTime()));
            } else {
                pstmt.setNull(index++, Types.DATE);
            }

            if (owner.getContractStartDate() != null) {
                pstmt.setDate(index++, new java.sql.Date(owner.getContractStartDate().getTime()));
            } else {
                pstmt.setNull(index++, Types.DATE);
            }

            if (owner.getContractEndDate() != null) {
                pstmt.setDate(index++, new java.sql.Date(owner.getContractEndDate().getTime()));
            } else {
                pstmt.setNull(index++, Types.DATE);
            }

            setNullableString(pstmt, index++, owner.getOwnershipType());
            setNullableString(pstmt, index++, owner.getPropertyRightNo());
            setNullableString(pstmt, index++, owner.getRemark());
            setNullableString(pstmt, index++, owner.getIdCardFront());
            setNullableString(pstmt, index++, owner.getIdCardBack());
            setNullableString(pstmt, index++, owner.getPropertyCertificate());
            setNullableString(pstmt, index++, owner.getContractFile());
            setNullableString(pstmt, index++, owner.getAvatar());

            if (owner.getBirthDate() != null) {
                pstmt.setDate(index++, new java.sql.Date(owner.getBirthDate().getTime()));
            } else {
                pstmt.setNull(index++, Types.DATE);
            }

            setNullableString(pstmt, index++, owner.getCreateBy());
            setNullableString(pstmt, index++, owner.getLastUpdateBy());
            pstmt.setInt(index++, owner.getIdCardVerified() != null ? owner.getIdCardVerified() : 0);

            int result = pstmt.executeUpdate();
            return result > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            // 修复：改为三个参数，第一个参数为null（没有ResultSet）
            DBUtil.close(null, pstmt, conn);
        }
    }

    @Override
    public boolean updateOwner(Owner owner) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            // 扩展SQL以包含新字段
            String sql = "UPDATE owner SET user_id=?, name=?, phone=?, address=?, id_card=?, email=?, " +
                    "gender=?, age=?, room_number=?, building_number=?, area=?, purchase_date=?, " +
                    "status=?, wechat=?, emergency_contact=?, emergency_phone=?, nationality=?, " +
                    "marital_status=?, education=?, occupation=?, unit_no=?, floor_no=?, room_type=?, " +
                    "room_status=?, move_in_date=?, contract_start_date=?, contract_end_date=?, " +
                    "ownership_type=?, property_right_no=?, remark=?, id_card_front=?, id_card_back=?, " +
                    "property_certificate=?, contract_file=?, avatar=?, birth_date=?, last_update_by=?, " +
                    "id_card_verified=?, update_time=NOW() WHERE id=?";

            pstmt = conn.prepareStatement(sql);

            int index = 1;
            pstmt.setInt(index++, owner.getUserId());
            pstmt.setString(index++, owner.getName());
            pstmt.setString(index++, owner.getPhone());
            pstmt.setString(index++, owner.getAddress());
            pstmt.setString(index++, owner.getIdCard());
            pstmt.setString(index++, owner.getEmail());
            pstmt.setInt(index++, owner.getGender());

            if (owner.getAge() > 0) {
                pstmt.setInt(index++, owner.getAge());
            } else {
                pstmt.setNull(index++, Types.INTEGER);
            }

            pstmt.setString(index++, owner.getRoomNumber());
            pstmt.setString(index++, owner.getBuildingNumber());

            if (owner.getArea() > 0) {
                pstmt.setDouble(index++, owner.getArea());
            } else {
                pstmt.setNull(index++, Types.DOUBLE);
            }

            if (owner.getPurchaseDate() != null) {
                pstmt.setDate(index++, new java.sql.Date(owner.getPurchaseDate().getTime()));
            } else {
                pstmt.setNull(index++, Types.DATE);
            }

            pstmt.setInt(index++, owner.getStatus());

            // 设置新增字段
            setNullableString(pstmt, index++, owner.getWechat());
            setNullableString(pstmt, index++, owner.getEmergencyContact());
            setNullableString(pstmt, index++, owner.getEmergencyPhone());
            setNullableString(pstmt, index++, owner.getNationality());
            setNullableString(pstmt, index++, owner.getMaritalStatus());
            setNullableString(pstmt, index++, owner.getEducation());
            setNullableString(pstmt, index++, owner.getOccupation());
            setNullableString(pstmt, index++, owner.getUnitNo());

            if (owner.getFloorNo() != null) {
                pstmt.setInt(index++, owner.getFloorNo());
            } else {
                pstmt.setNull(index++, Types.INTEGER);
            }

            setNullableString(pstmt, index++, owner.getRoomType());
            setNullableString(pstmt, index++, owner.getRoomStatus());

            if (owner.getMoveInDate() != null) {
                pstmt.setDate(index++, new java.sql.Date(owner.getMoveInDate().getTime()));
            } else {
                pstmt.setNull(index++, Types.DATE);
            }

            if (owner.getContractStartDate() != null) {
                pstmt.setDate(index++, new java.sql.Date(owner.getContractStartDate().getTime()));
            } else {
                pstmt.setNull(index++, Types.DATE);
            }

            if (owner.getContractEndDate() != null) {
                pstmt.setDate(index++, new java.sql.Date(owner.getContractEndDate().getTime()));
            } else {
                pstmt.setNull(index++, Types.DATE);
            }

            setNullableString(pstmt, index++, owner.getOwnershipType());
            setNullableString(pstmt, index++, owner.getPropertyRightNo());
            setNullableString(pstmt, index++, owner.getRemark());
            setNullableString(pstmt, index++, owner.getIdCardFront());
            setNullableString(pstmt, index++, owner.getIdCardBack());
            setNullableString(pstmt, index++, owner.getPropertyCertificate());
            setNullableString(pstmt, index++, owner.getContractFile());
            setNullableString(pstmt, index++, owner.getAvatar());

            if (owner.getBirthDate() != null) {
                pstmt.setDate(index++, new java.sql.Date(owner.getBirthDate().getTime()));
            } else {
                pstmt.setNull(index++, Types.DATE);
            }

            setNullableString(pstmt, index++, owner.getLastUpdateBy());
            pstmt.setInt(index++, owner.getIdCardVerified() != null ? owner.getIdCardVerified() : 0);
            pstmt.setInt(index++, owner.getId());

            int result = pstmt.executeUpdate();
            return result > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            // 修复：改为三个参数，第一个参数为null
            DBUtil.close(null, pstmt, conn);
        }
    }

    @Override
    public Owner getOwnerById(int id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            // 查询所有字段
            String sql = "SELECT * FROM owner WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToOwner(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            // 这里已经有三个参数，不需要修改
            DBUtil.close(rs, pstmt, conn);
        }
        return null;
    }

    // ========== 其他方法的修复 ==========
    // 对于所有使用ResultSet的方法，保持DBUtil.close(rs, pstmt, conn);
    // 对于没有使用ResultSet的方法，改为DBUtil.close(null, pstmt, conn);

    @Override
    public List<Owner> getAllOwners(int page, int pageSize) {
        List<Owner> owners = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            int offset = (page - 1) * pageSize;
            String sql = "SELECT * FROM owner WHERE status = 1 ORDER BY id DESC LIMIT ?, ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, offset);
            pstmt.setInt(2, pageSize);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                owners.add(mapResultSetToOwner(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return owners;
    }

    @Override
    public List<Owner> searchOwners(String keyword, String searchType, int page, int pageSize) {
        List<Owner> owners = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            int offset = (page - 1) * pageSize;

            String sql = "SELECT * FROM owner WHERE status = 1 ";
            if (searchType != null && !"all".equals(searchType)) {
                switch (searchType) {
                    case "name":
                        sql += "AND name LIKE ? ";
                        break;
                    case "idCard":
                        sql += "AND id_card LIKE ? ";
                        break;
                    case "phone":
                        sql += "AND phone LIKE ? ";
                        break;
                    case "roomNumber":
                        sql += "AND room_number LIKE ? ";
                        break;
                    case "buildingNumber":
                        sql += "AND building_number LIKE ? ";
                        break;
                    default:
                        sql += "AND (name LIKE ? OR id_card LIKE ? OR phone LIKE ?) ";
                        break;
                }
            } else {
                sql += "AND (name LIKE ? OR id_card LIKE ? OR phone LIKE ? OR room_number LIKE ? OR building_number LIKE ?) ";
            }
            sql += "ORDER BY id DESC LIMIT ?, ?";

            pstmt = conn.prepareStatement(sql);

            String likeKeyword = "%" + keyword + "%";
            int paramIndex = 1;

            if (searchType != null && !"all".equals(searchType)) {
                pstmt.setString(paramIndex++, likeKeyword);
            } else {
                pstmt.setString(paramIndex++, likeKeyword);
                pstmt.setString(paramIndex++, likeKeyword);
                pstmt.setString(paramIndex++, likeKeyword);
                pstmt.setString(paramIndex++, likeKeyword);
                pstmt.setString(paramIndex++, likeKeyword);
            }

            pstmt.setInt(paramIndex++, offset);
            pstmt.setInt(paramIndex++, pageSize);

            rs = pstmt.executeQuery();
            while (rs.next()) {
                owners.add(mapResultSetToOwner(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return owners;
    }

    @Override
    public int getTotalCount() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM owner WHERE status = 1";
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

    @Override
    public int countByGender(int gender) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM owner WHERE status = 1 AND gender = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, gender);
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

    @Override
    public int countNewThisMonth() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM owner WHERE status = 1 AND " +
                    "MONTH(create_time) = MONTH(CURRENT_DATE()) AND " +
                    "YEAR(create_time) = YEAR(CURRENT_DATE())";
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

    @Override
    public Owner getOwnerByUserId(int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM owner WHERE user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToOwner(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return null;
    }

    @Override
    public boolean isIdCardExist(String idCard) {
        return isIdCardExist(idCard, 0);
    }

    @Override
    public boolean isPhoneExist(String phone) {
        return isPhoneExist(phone, 0);
    }

    @Override
    public boolean deleteOwner(int id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            // 软删除：将状态设置为0
            String sql = "UPDATE owner SET status = 0 WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);
            int result = pstmt.executeUpdate();
            return result > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            // 修复：改为三个参数，第一个参数为null
            DBUtil.close(null, pstmt, conn);
        }
    }

    // ========== 办理入住新增方法的实现 ==========

    @Override
    public boolean isIdCardExist(String idCard, int excludeId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM owner WHERE id_card = ? AND id != ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, idCard);
            pstmt.setInt(2, excludeId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
            return false;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
    }

    @Override
    public boolean isPhoneExist(String phone, int excludeId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM owner WHERE phone = ? AND id != ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, phone);
            pstmt.setInt(2, excludeId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
            return false;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
    }

    @Override
    public Owner getOwnerByIdCard(String idCard) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM owner WHERE id_card = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, idCard);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToOwner(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return null;
    }

    @Override
    public Owner getOwnerByPhone(String phone) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM owner WHERE phone = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, phone);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToOwner(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return null;
    }

    @Override
    public Owner getOwnerByRoom(String buildingNumber, String roomNumber) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM owner WHERE building_number = ? AND room_number = ? AND status = 1";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, buildingNumber);
            pstmt.setString(2, roomNumber);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToOwner(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return null;
    }

    @Override
    public int countAllOwners() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM owner";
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

    @Override
    public List<Owner> getRecentOwners(int limit) {
        List<Owner> owners = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM owner WHERE status = 1 ORDER BY create_time DESC LIMIT ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, limit);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                owners.add(mapResultSetToOwner(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
        return owners;
    }

    // ========== 辅助方法 ==========

    /**
     * 设置可为空的字符串参数
     */
    private void setNullableString(PreparedStatement pstmt, int index, String value) throws SQLException {
        if (value != null && !value.trim().isEmpty()) {
            pstmt.setString(index, value);
        } else {
            pstmt.setNull(index, Types.VARCHAR);
        }
    }

    /**
     * 将ResultSet映射到Owner对象（包含所有字段）
     */
    private Owner mapResultSetToOwner(ResultSet rs) throws SQLException {
        Owner owner = new Owner();
        owner.setId(rs.getInt("id"));
        owner.setUserId(rs.getInt("user_id"));
        owner.setName(rs.getString("name"));
        owner.setPhone(rs.getString("phone"));
        owner.setAddress(rs.getString("address"));
        owner.setIdCard(rs.getString("id_card"));
        owner.setEmail(rs.getString("email"));
        owner.setGender(rs.getInt("gender"));
        owner.setAge(rs.getInt("age"));
        owner.setRoomNumber(rs.getString("room_number"));
        owner.setBuildingNumber(rs.getString("building_number"));
        owner.setArea(rs.getDouble("area"));
        owner.setPurchaseDate(rs.getDate("purchase_date"));
        owner.setStatus(rs.getInt("status"));
        owner.setCreateTime(rs.getTimestamp("create_time"));
        owner.setUpdateTime(rs.getTimestamp("update_time"));

        // 新增字段
        owner.setWechat(rs.getString("wechat"));
        owner.setEmergencyContact(rs.getString("emergency_contact"));
        owner.setEmergencyPhone(rs.getString("emergency_phone"));
        owner.setNationality(rs.getString("nationality"));
        owner.setMaritalStatus(rs.getString("marital_status"));
        owner.setEducation(rs.getString("education"));
        owner.setOccupation(rs.getString("occupation"));
        owner.setUnitNo(rs.getString("unit_no"));

        int floorNo = rs.getInt("floor_no");
        if (!rs.wasNull()) {
            owner.setFloorNo(floorNo);
        }

        owner.setRoomType(rs.getString("room_type"));
        owner.setRoomStatus(rs.getString("room_status"));
        owner.setMoveInDate(rs.getDate("move_in_date"));
        owner.setContractStartDate(rs.getDate("contract_start_date"));
        owner.setContractEndDate(rs.getDate("contract_end_date"));
        owner.setOwnershipType(rs.getString("ownership_type"));
        owner.setPropertyRightNo(rs.getString("property_right_no"));
        owner.setRemark(rs.getString("remark"));
        owner.setIdCardFront(rs.getString("id_card_front"));
        owner.setIdCardBack(rs.getString("id_card_back"));
        owner.setPropertyCertificate(rs.getString("property_certificate"));
        owner.setContractFile(rs.getString("contract_file"));
        owner.setAvatar(rs.getString("avatar"));
        owner.setBirthDate(rs.getDate("birth_date"));
        owner.setCreateBy(rs.getString("create_by"));
        owner.setLastUpdateBy(rs.getString("last_update_by"));

        int idCardVerified = rs.getInt("id_card_verified");
        if (!rs.wasNull()) {
            owner.setIdCardVerified(idCardVerified);
        }

        return owner;
    }
}