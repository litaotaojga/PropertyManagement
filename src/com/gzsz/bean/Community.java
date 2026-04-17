package com.gzsz.bean;

import java.util.Date;

public class Community {
    private int id;
    private String communityName;
    private String address;
    private String city;
    private String district;
    private String propertyCompany;
    private double propertyFee;
    private int totalBuildings;
    private int totalRooms;
    private int totalResidents;
    private double totalArea;
    private int status;
    private Date createTime;
    private Date updateTime;
    private int adminId;
    private String description;
    private String contactPhone;
    private String contactPerson;

    // 构造方法
    public Community() {}

    public Community(String communityName, String address, String city, String district,
                     String propertyCompany, double propertyFee, int adminId) {
        this.communityName = communityName;
        this.address = address;
        this.city = city;
        this.district = district;
        this.propertyCompany = propertyCompany;
        this.propertyFee = propertyFee;
        this.adminId = adminId;
        this.status = 1;
        this.createTime = new Date();
        this.updateTime = new Date();
    }

    // Getter和Setter方法
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getCommunityName() { return communityName; }
    public void setCommunityName(String communityName) { this.communityName = communityName; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }

    public String getDistrict() { return district; }
    public void setDistrict(String district) { this.district = district; }

    public String getPropertyCompany() { return propertyCompany; }
    public void setPropertyCompany(String propertyCompany) { this.propertyCompany = propertyCompany; }

    public double getPropertyFee() { return propertyFee; }
    public void setPropertyFee(double propertyFee) { this.propertyFee = propertyFee; }

    public int getTotalBuildings() { return totalBuildings; }
    public void setTotalBuildings(int totalBuildings) { this.totalBuildings = totalBuildings; }

    public int getTotalRooms() { return totalRooms; }
    public void setTotalRooms(int totalRooms) { this.totalRooms = totalRooms; }

    public int getTotalResidents() { return totalResidents; }
    public void setTotalResidents(int totalResidents) { this.totalResidents = totalResidents; }

    public double getTotalArea() { return totalArea; }
    public void setTotalArea(double totalArea) { this.totalArea = totalArea; }

    public int getStatus() { return status; }
    public void setStatus(int status) { this.status = status; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }

    public int getAdminId() { return adminId; }
    public void setAdminId(int adminId) { this.adminId = adminId; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getContactPhone() { return contactPhone; }
    public void setContactPhone(String contactPhone) { this.contactPhone = contactPhone; }

    public String getContactPerson() { return contactPerson; }
    public void setContactPerson(String contactPerson) { this.contactPerson = contactPerson; }
}