package com.gzsz.entity;

import java.util.Date;

public class Facility {
    private int id;
    private int communityId;
    private String facilityCode;
    private String facilityName;
    private String facilityType;
    private String brand;
    private String model;
    private String location;
    private Date installDate;
    private int status;          // 1正常 2维护中 3故障 4停用 5已拆除
    private Date warrantyPeriod;
    private String supplier;
    private String supplierPhone;
    private Date lastMaintainDate;
    private Date nextMaintainDate;
    private String remarks;
    private Date createTime;
    private Date updateTime;
    private Integer createBy;

    // 无参构造
    public Facility() {}

    // Getter 和 Setter（必须完整）
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getCommunityId() { return communityId; }
    public void setCommunityId(int communityId) { this.communityId = communityId; }

    public String getFacilityCode() { return facilityCode; }
    public void setFacilityCode(String facilityCode) { this.facilityCode = facilityCode; }

    public String getFacilityName() { return facilityName; }
    public void setFacilityName(String facilityName) { this.facilityName = facilityName; }

    public String getFacilityType() { return facilityType; }
    public void setFacilityType(String facilityType) { this.facilityType = facilityType; }

    public String getBrand() { return brand; }
    public void setBrand(String brand) { this.brand = brand; }

    public String getModel() { return model; }
    public void setModel(String model) { this.model = model; }

    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }

    public Date getInstallDate() { return installDate; }
    public void setInstallDate(Date installDate) { this.installDate = installDate; }

    public int getStatus() { return status; }
    public void setStatus(int status) { this.status = status; }

    public Date getWarrantyPeriod() { return warrantyPeriod; }
    public void setWarrantyPeriod(Date warrantyPeriod) { this.warrantyPeriod = warrantyPeriod; }

    public String getSupplier() { return supplier; }
    public void setSupplier(String supplier) { this.supplier = supplier; }

    public String getSupplierPhone() { return supplierPhone; }
    public void setSupplierPhone(String supplierPhone) { this.supplierPhone = supplierPhone; }

    public Date getLastMaintainDate() { return lastMaintainDate; }
    public void setLastMaintainDate(Date lastMaintainDate) { this.lastMaintainDate = lastMaintainDate; }

    public Date getNextMaintainDate() { return nextMaintainDate; }
    public void setNextMaintainDate(Date nextMaintainDate) { this.nextMaintainDate = nextMaintainDate; }

    public String getRemarks() { return remarks; }
    public void setRemarks(String remarks) { this.remarks = remarks; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }

    public Integer getCreateBy() { return createBy; }
    public void setCreateBy(Integer createBy) { this.createBy = createBy; }

    @Override
    public String toString() {
        return "Facility{" +
                "id=" + id +
                ", facilityCode='" + facilityCode + '\'' +
                ", facilityName='" + facilityName + '\'' +
                ", facilityType='" + facilityType + '\'' +
                ", status=" + status +
                '}';
    }
}