package com.gzsz.model;

import java.util.Date;

public class House {
    private int id;
    private String houseNo;
    private String buildingNo;
    private String unitNo;
    private String roomNo;
    private String address;
    private Double area;
    private String houseType;
    private String direction;
    private String status;
    private Double monthlyFee;
    private Integer ownerId;
    // [MODIFIED] 新增小区ID字段，用于数据隔离
    private Integer communityId;
    private Date createTime;
    private Date updateTime;

    public House() {
        this.status = "vacant";
        this.monthlyFee = 0.00;
    }

    public House(String houseNo, String address) {
        this();
        this.houseNo = houseNo;
        this.address = address;
    }

    // ========== Getters and Setters ==========
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getHouseNo() { return houseNo; }
    public void setHouseNo(String houseNo) { this.houseNo = houseNo; }

    public String getBuildingNo() { return buildingNo; }
    public void setBuildingNo(String buildingNo) { this.buildingNo = buildingNo; }

    public String getUnitNo() { return unitNo; }
    public void setUnitNo(String unitNo) { this.unitNo = unitNo; }

    public String getRoomNo() { return roomNo; }
    public void setRoomNo(String roomNo) { this.roomNo = roomNo; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public Double getArea() { return area; }
    public void setArea(Double area) { this.area = area; }

    public String getHouseType() { return houseType; }
    public void setHouseType(String houseType) { this.houseType = houseType; }

    public String getDirection() { return direction; }
    public void setDirection(String direction) { this.direction = direction; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Double getMonthlyFee() { return monthlyFee; }
    public void setMonthlyFee(Double monthlyFee) { this.monthlyFee = monthlyFee; }

    public Integer getOwnerId() { return ownerId; }
    public void setOwnerId(Integer ownerId) { this.ownerId = ownerId; }

    // [MODIFIED] 小区ID的getter/setter
    public Integer getCommunityId() { return communityId; }
    public void setCommunityId(Integer communityId) { this.communityId = communityId; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }

    // 状态显示文本
    public String getStatusText() {
        switch (status) {
            case "vacant": return "空置";
            case "occupied": return "已入住";
            case "rented": return "出租";
            case "for_sale": return "出售中";
            default: return status;
        }
    }

    // 状态颜色
    public String getStatusColor() {
        switch (status) {
            case "vacant": return "secondary";
            case "occupied": return "success";
            case "rented": return "primary";
            case "for_sale": return "danger";
            default: return "secondary";
        }
    }
}