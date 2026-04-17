package com.gzsz.bean;

import java.util.Date;

public class Building {
    private int id;
    private int communityId;
    private String buildingNo;
    private String buildingName;
    private int totalFloors;
    private int totalUnits;
    private int totalRooms;
    private int status;
    private Date createTime;
    private Date updateTime;
    private int coordX;
    private int coordY;
    private String color;

    // 新增字段用于矢量地图
    private String polygonCoords; // JSON格式的多边形坐标
    private String buildingType;  // 楼栋类型：residential-住宅，commercial-商业，office-办公
    private Double areaSize;      // 占地面积（平方米）

    // 小区信息（关联查询）
    private String communityName;

    // 构造方法
    public Building() {
        this.color = "#3498db";
        this.buildingType = "residential";
        this.areaSize = 0.0;
    }

    public Building(int communityId, String buildingNo, String buildingName) {
        this.communityId = communityId;
        this.buildingNo = buildingNo;
        this.buildingName = buildingName;
        this.status = 1;
        this.createTime = new Date();
        this.updateTime = new Date();
        this.totalFloors = 0;
        this.totalUnits = 0;
        this.totalRooms = 0;
        this.coordX = 0;
        this.coordY = 0;
        this.color = "#3498db";
        this.buildingType = "residential";
        this.areaSize = 0.0;
    }

    // Getter和Setter方法
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getCommunityId() { return communityId; }
    public void setCommunityId(int communityId) { this.communityId = communityId; }

    public String getBuildingNo() { return buildingNo; }
    public void setBuildingNo(String buildingNo) { this.buildingNo = buildingNo; }

    public String getBuildingName() { return buildingName; }
    public void setBuildingName(String buildingName) { this.buildingName = buildingName; }

    public int getTotalFloors() { return totalFloors; }
    public void setTotalFloors(int totalFloors) { this.totalFloors = totalFloors; }

    public int getTotalUnits() { return totalUnits; }
    public void setTotalUnits(int totalUnits) { this.totalUnits = totalUnits; }

    public int getTotalRooms() { return totalRooms; }
    public void setTotalRooms(int totalRooms) { this.totalRooms = totalRooms; }

    public int getStatus() { return status; }
    public void setStatus(int status) { this.status = status; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }

    public int getCoordX() { return coordX; }
    public void setCoordX(int coordX) { this.coordX = coordX; }

    public int getCoordY() { return coordY; }
    public void setCoordY(int coordY) { this.coordY = coordY; }

    public String getColor() { return color; }
    public void setColor(String color) { this.color = color; }

    // 新增字段的getter和setter
    public String getPolygonCoords() { return polygonCoords; }
    public void setPolygonCoords(String polygonCoords) { this.polygonCoords = polygonCoords; }

    public String getBuildingType() { return buildingType; }
    public void setBuildingType(String buildingType) { this.buildingType = buildingType; }

    public Double getAreaSize() { return areaSize; }
    public void setAreaSize(Double areaSize) { this.areaSize = areaSize; }

    public String getCommunityName() { return communityName; }
    public void setCommunityName(String communityName) { this.communityName = communityName; }

    // 便捷方法（增加空值保护）
    public String getDisplayName() {
        // buildingNo 在数据库中为 NOT NULL，但为安全起见也做保护
        if (buildingNo == null) return "未知楼栋";
        if (buildingName != null && !buildingName.trim().isEmpty()) {
            return buildingNo + " - " + buildingName;
        }
        return buildingNo;
    }

    public String getTypeName() {
        if (buildingType == null) return "其他";
        switch (buildingType) {
            case "residential": return "住宅";
            case "commercial": return "商业";
            case "office": return "办公";
            default: return "其他";
        }
    }

    public String getStatusText() {
        return status == 1 ? "启用" : "停用";
    }
}