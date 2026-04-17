package com.gzsz.entity;

import java.math.BigDecimal;
import java.util.Date;

/**
 * 设施维保记录表实体类
 * 对应数据库表 facility_maintenance
 */
public class FacilityMaintenance {
    private int id;                      // 主键ID
    private int facilityId;               // 设施ID
    private Date maintenanceDate;         // 维保日期
    private String maintenanceType;        // 维保类型：regular-例行维护 repair-维修 inspection-检查 overhaul-大修 status_change-状态变更
    private String description;            // 维保内容描述
    private BigDecimal cost;               // 费用
    private String operator;               // 操作人/维保公司
    private String result;                 // 维保结果：completed-完成 pending-待处理 failed-失败
    private Date nextMaintenanceDate;      // 建议下次维保日期
    private String attachments;            // 附件路径（图片/文档）
    private String remarks;                 // 备注
    private Date createTime;                // 记录创建时间
    private int createBy;                   // 记录人ID

    // 无参构造
    public FacilityMaintenance() {}

    // Getter 和 Setter
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getFacilityId() {
        return facilityId;
    }

    public void setFacilityId(int facilityId) {
        this.facilityId = facilityId;
    }

    public Date getMaintenanceDate() {
        return maintenanceDate;
    }

    public void setMaintenanceDate(Date maintenanceDate) {
        this.maintenanceDate = maintenanceDate;
    }

    public String getMaintenanceType() {
        return maintenanceType;
    }

    public void setMaintenanceType(String maintenanceType) {
        this.maintenanceType = maintenanceType;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public BigDecimal getCost() {
        return cost;
    }

    public void setCost(BigDecimal cost) {
        this.cost = cost;
    }

    public String getOperator() {
        return operator;
    }

    public void setOperator(String operator) {
        this.operator = operator;
    }

    public String getResult() {
        return result;
    }

    public void setResult(String result) {
        this.result = result;
    }

    public Date getNextMaintenanceDate() {
        return nextMaintenanceDate;
    }

    public void setNextMaintenanceDate(Date nextMaintenanceDate) {
        this.nextMaintenanceDate = nextMaintenanceDate;
    }

    public String getAttachments() {
        return attachments;
    }

    public void setAttachments(String attachments) {
        this.attachments = attachments;
    }

    public String getRemarks() {
        return remarks;
    }

    public void setRemarks(String remarks) {
        this.remarks = remarks;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public int getCreateBy() {
        return createBy;
    }

    public void setCreateBy(int createBy) {
        this.createBy = createBy;
    }

    @Override
    public String toString() {
        return "FacilityMaintenance{" +
                "id=" + id +
                ", facilityId=" + facilityId +
                ", maintenanceDate=" + maintenanceDate +
                ", maintenanceType='" + maintenanceType + '\'' +
                '}';
    }
}