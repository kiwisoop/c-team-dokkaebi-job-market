package com.dokkaebi.domain;

import java.util.Date;

/** 알림 (관리자 메시지 / 신규 공고) */
public class NotificationVO {

    private Long notiId;
    private String userid;
    private String notiType;
    private String title;
    private String field;
    private String link;
    private String isRead;
    private Date createdAt;

    public Long getNotiId() { return notiId; }
    public void setNotiId(Long notiId) { this.notiId = notiId; }
    public String getUserid() { return userid; }
    public void setUserid(String userid) { this.userid = userid; }
    public String getNotiType() { return notiType; }
    public void setNotiType(String notiType) { this.notiType = notiType; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getField() { return field; }
    public void setField(String field) { this.field = field; }
    public String getLink() { return link; }
    public void setLink(String link) { this.link = link; }
    public String getIsRead() { return isRead; }
    public void setIsRead(String isRead) { this.isRead = isRead; }
    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { this.createdAt = createdAt; }

    public String getTypeText() {
        return "ADMIN".equals(notiType) ? "관리자 메시지" : "신규 공고";
    }
}
