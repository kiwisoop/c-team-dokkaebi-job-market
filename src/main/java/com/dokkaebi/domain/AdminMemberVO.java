package com.dokkaebi.domain;

import java.util.Date;

/** 관리자 화면 회원 목록용 */
public class AdminMemberVO {

    private String userid;
    private String username;
    private String email;
    private String enabled;
    private String adminYn;
    private Date regdate;

    public String getUserid() { return userid; }
    public void setUserid(String userid) { this.userid = userid; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getEnabled() { return enabled; }
    public void setEnabled(String enabled) { this.enabled = enabled; }
    public String getAdminYn() { return adminYn; }
    public void setAdminYn(String adminYn) { this.adminYn = adminYn; }
    public Date getRegdate() { return regdate; }
    public void setRegdate(Date regdate) { this.regdate = regdate; }

    public boolean isAdmin() { return "Y".equals(adminYn); }
}
