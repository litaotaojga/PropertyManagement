package com.gzsz.entity;

import java.util.Date;

public class Notice {
    private int id;
    private String title;
    private String content;
    private String noticeType;      // general, important, emergency
    private int publishBy;           // 发布人ID
    private Date publishTime;
    private Date expireDate;
    private String status;           // published, draft, expired

    // 无参构造
    public Notice() {}

    // Getter 和 Setter
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public String getNoticeType() { return noticeType; }
    public void setNoticeType(String noticeType) { this.noticeType = noticeType; }

    public int getPublishBy() { return publishBy; }
    public void setPublishBy(int publishBy) { this.publishBy = publishBy; }

    public Date getPublishTime() { return publishTime; }
    public void setPublishTime(Date publishTime) { this.publishTime = publishTime; }

    public Date getExpireDate() { return expireDate; }
    public void setExpireDate(Date expireDate) { this.expireDate = expireDate; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    @Override
    public String toString() {
        return "Notice{" +
                "id=" + id +
                ", title='" + title + '\'' +
                ", noticeType='" + noticeType + '\'' +
                ", status='" + status + '\'' +
                '}';
    }
}