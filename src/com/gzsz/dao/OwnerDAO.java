// OwnerDAO.java - 扩展版本（在原有基础上添加办理入住所需方法）
package com.gzsz.dao;

import com.gzsz.model.Owner;
import java.util.List;

public interface OwnerDAO {
    // ========== 原有方法保持不变 ==========
    // 获取所有业主（分页）
    List<Owner> getAllOwners(int page, int pageSize);

    // 根据ID获取业主
    Owner getOwnerById(int id);

    // 添加业主
    boolean addOwner(Owner owner);

    // 更新业主信息
    boolean updateOwner(Owner owner);

    // 删除业主（软删除）
    boolean deleteOwner(int id);

    // 根据姓名、电话、身份证等搜索业主
    List<Owner> searchOwners(String keyword, String searchType, int page, int pageSize);

    // 获取总记录数
    int getTotalCount();

    // 根据性别统计
    int countByGender(int gender);

    // 统计本月新增
    int countNewThisMonth();

    // 根据用户ID获取业主
    Owner getOwnerByUserId(int userId);

    // 检查身份证号是否存在
    boolean isIdCardExist(String idCard);

    // 检查手机号是否存在
    boolean isPhoneExist(String phone);

    // ========== 办理入住新增方法 ==========

    /**
     * 检查身份证号是否存在（排除指定ID）
     * @param idCard 身份证号
     * @param excludeId 排除的业主ID（用于更新时检查）
     * @return 是否存在
     */
    boolean isIdCardExist(String idCard, int excludeId);

    /**
     * 检查手机号是否存在（排除指定ID）
     * @param phone 手机号
     * @param excludeId 排除的业主ID（用于更新时检查）
     * @return 是否存在
     */
    boolean isPhoneExist(String phone, int excludeId);

    /**
     * 根据身份证号获取业主
     * @param idCard 身份证号
     * @return 业主对象
     */
    Owner getOwnerByIdCard(String idCard);

    /**
     * 根据手机号获取业主
     * @param phone 手机号
     * @return 业主对象
     */
    Owner getOwnerByPhone(String phone);

    /**
     * 获取指定房间的业主
     * @param buildingNumber 楼栋号
     * @param roomNumber 房间号
     * @return 业主对象
     */
    Owner getOwnerByRoom(String buildingNumber, String roomNumber);

    /**
     * 统计所有业主数量（包括已禁用的）
     */
    int countAllOwners();

    /**
     * 获取最近添加的业主
     * @param limit 限制数量
     * @return 业主列表
     */
    List<Owner> getRecentOwners(int limit);
}