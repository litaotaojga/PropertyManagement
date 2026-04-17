package com.gzsz.entity;

import java.math.BigDecimal;
import java.util.Date;

/**
 * 小区信息表实体类
 * 对应数据库表 community
 */
public class Community {
    private int id;                     // 小区ID
    private String communityName;        // 小区名称
    private String address;              // 详细地址
    private String city;                 // 所在城市
    private String district;             // 区/县
    private String propertyCompany;      // 物业公司
    private BigDecimal propertyFee;       // 物业费(元/㎡/月)
    private int totalBuildings;           // 总楼栋数
    private int totalRooms;               // 总房间数
    private int totalResidents;            // 总住户数
    private BigDecimal totalArea;          // 总面积(㎡)
    private int status;                    // 状态: 1-启用, 0-停用
    private Date createTime;               // 创建时间
    private Date updateTime;               // 更新时间
    private Integer adminId;                // 创建管理员ID
    private String description;             // 小区描述
    private String contactPhone;            // 联系电话
    private String contactPerson;           // 联系人

    // 无参构造
    public Community() {}

    // Getter 和 Setter
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getCommunityName() {
        return communityName;
    }

    public void setCommunityName(String communityName) {
        this.communityName = communityName;
    }

    public String getAddress() {
        return address;
    }

    public void setAddress(String address) {
        this.address = address;
    }

    public String getCity() {
        return city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getDistrict() {
        return district;
    }

    public void setDistrict(String district) {
        this.district = district;
    }

    public String getPropertyCompany() {
        return propertyCompany;
    }

    public void setPropertyCompany(String propertyCompany) {
        this.propertyCompany = propertyCompany;
    }

    public BigDecimal getPropertyFee() {
        return propertyFee;
    }

    public void setPropertyFee(BigDecimal propertyFee) {
        this.propertyFee = propertyFee;
    }

    public int getTotalBuildings() {
        return totalBuildings;
    }

    public void setTotalBuildings(int totalBuildings) {
        this.totalBuildings = totalBuildings;
    }

    public int getTotalRooms() {
        return totalRooms;
    }

    public void setTotalRooms(int totalRooms) {
        this.totalRooms = totalRooms;
    }

    public int getTotalResidents() {
        return totalResidents;
    }

    public void setTotalResidents(int totalResidents) {
        this.totalResidents = totalResidents;
    }

    public BigDecimal getTotalArea() {
        return totalArea;
    }

    public void setTotalArea(BigDecimal totalArea) {
        this.totalArea = totalArea;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public Date getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(Date updateTime) {
        this.updateTime = updateTime;
    }

    public Integer getAdminId() {
        return adminId;
    }

    public void setAdminId(Integer adminId) {
        this.adminId = adminId;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getContactPhone() {
        return contactPhone;
    }

    public void setContactPhone(String contactPhone) {
        this.contactPhone = contactPhone;
    }

    public String getContactPerson() {
        return contactPerson;
    }

    public void setContactPerson(String contactPerson) {
        this.contactPerson = contactPerson;
    }

    @Override
    public String toString() {
        return "Community{" +
                "id=" + id +
                ", communityName='" + communityName + '\'' +
                ", city='" + city + '\'' +
                '}';
    }
}