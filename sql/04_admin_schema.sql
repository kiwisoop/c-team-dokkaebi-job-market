-- ============================================
-- 관리자 기능용 스키마 (알림 / 관심분야)
-- book_ex 계정으로 실행 (02_member_schema.sql, 03_job_schema.sql 이후)
-- ============================================

-- 알림 번호 시퀀스
CREATE SEQUENCE seq_tbl_notification START WITH 1 INCREMENT BY 1 NOCACHE;

-- 알림 테이블 (관리자 메시지 / 신규 공고 알림)
CREATE TABLE tbl_notification (
    noti_id     NUMBER          PRIMARY KEY,
    userid      VARCHAR2(20)    NOT NULL,
    noti_type   VARCHAR2(10)    NOT NULL,      -- ADMIN: 관리자 메시지, JOB: 신규 공고
    title       NVARCHAR2(200)  NOT NULL,
    field       NVARCHAR2(100),                -- JOB 알림의 분야
    link        VARCHAR2(500),                 -- 확인 경로 (http/https 또는 사이트 내 경로)
    is_read     CHAR(1)         DEFAULT 'N' NOT NULL,
    created_at  TIMESTAMP       DEFAULT SYSTIMESTAMP,
    CONSTRAINT fk_noti_member FOREIGN KEY (userid) REFERENCES tbl_member(userid) ON DELETE CASCADE
);

CREATE INDEX idx_noti_userid ON tbl_notification(userid, is_read);
CREATE INDEX idx_noti_created ON tbl_notification(created_at);

-- 회원 관심 분야 (신규 공고 알림 대상 선정에 사용)
CREATE TABLE tbl_member_interest (
    userid  VARCHAR2(20)    NOT NULL,
    field   NVARCHAR2(100)  NOT NULL,
    CONSTRAINT pk_member_interest PRIMARY KEY (userid, field),
    CONSTRAINT fk_interest_member FOREIGN KEY (userid) REFERENCES tbl_member(userid) ON DELETE CASCADE
);

COMMENT ON TABLE tbl_notification IS '사용자 알림 (관리자 메시지, 신규 공고)';
COMMENT ON COLUMN tbl_notification.noti_type IS 'ADMIN 또는 JOB';
COMMENT ON TABLE tbl_member_interest IS '회원 관심 분야';
