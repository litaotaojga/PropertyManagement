package com.gzsz.entity;

import java.util.Date;

public class ParkingFee {
    private int id;
    private String plateNumber;
    private String parkingArea;
    private String parkingSpaceNumber;
    private Date entryTime;
    private Date exitTime;
    private Integer parkingDuration; // 分钟
    private Double fee;
    private int status; // 0未缴费，1已缴费

    // 构造方法、getter/setter（请使用IDE生成，此处仅列出关键）
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getPlateNumber() { return plateNumber; }
    public void setPlateNumber(String plateNumber) { this.plateNumber = plateNumber; }
    public String getParkingArea() { return parkingArea; }
    public void setParkingArea(String parkingArea) { this.parkingArea = parkingArea; }
    public String getParkingSpaceNumber() { return parkingSpaceNumber; }
    public void setParkingSpaceNumber(String parkingSpaceNumber) { this.parkingSpaceNumber = parkingSpaceNumber; }
    public Date getEntryTime() { return entryTime; }
    public void setEntryTime(Date entryTime) { this.entryTime = entryTime; }
    public Date getExitTime() { return exitTime; }
    public void setExitTime(Date exitTime) { this.exitTime = exitTime; }
    public Integer getParkingDuration() { return parkingDuration; }
    public void setParkingDuration(Integer parkingDuration) { this.parkingDuration = parkingDuration; }
    public Double getFee() { return fee; }
    public void setFee(Double fee) { this.fee = fee; }
    public int getStatus() { return status; }
    public void setStatus(int status) { this.status = status; }
}