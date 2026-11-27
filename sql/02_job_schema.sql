-- 채용정보 테이블 스키마 (Oracle XE)
-- 출처: 잡알리오(공공데이터포털) API, 고용24 공채속보 API
--
-- 이 DB가 US7ASCII 문자셋인 경우 VARCHAR2/CLOB 에 한글을 넣으면 깨집니다.
-- 한글이 들어가는 컬럼은 NVARCHAR2 / NCLOB (national charset, 보통 AL16UTF16) 를 사용하세요.
-- 데이터소스에 oracle.jdbc.defaultNChar=true 를 넣거나, MyBatis 파라미터에 jdbcType=NVARCHAR 를 지정하세요.
-- DB 전체 문자셋과 tbl_board / tbl_member 는 변경하지 않습니다.

-- 시퀀스
CREATE SEQUENCE seq_tbl_job START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_tbl_job_file START WITH 1 INCREMENT BY 1 NOCACHE;

-- 채용공고 테이블
CREATE TABLE tbl_job (
    job_id          NUMBER          PRIMARY KEY,
    source          VARCHAR2(20)    DEFAULT 'ALIO' NOT NULL,
    source_job_id   VARCHAR2(50)    NOT NULL,
    title           NVARCHAR2(500)  NOT NULL,
    org_name        NVARCHAR2(200),
    inst_cd         VARCHAR2(50),
    region          NVARCHAR2(100),
    job_type        NVARCHAR2(200),
    employment_type NVARCHAR2(100),
    career          NVARCHAR2(100),
    education       NVARCHAR2(200),
    ncs_cd          VARCHAR2(500),
    ncs_nm          NVARCHAR2(1000),
    hire_type_cd    VARCHAR2(200),
    hire_type_nm    NVARCHAR2(500),
    work_rgn_cd     VARCHAR2(100),
    work_rgn_nm     NVARCHAR2(200),
    recrut_se       VARCHAR2(20),
    recrut_se_nm    NVARCHAR2(200),
    acbg_cond_cd    VARCHAR2(200),
    acbg_cond_nm    NVARCHAR2(500),
    company_type    NVARCHAR2(50),
    hire_cnt        NUMBER,
    subst_yn        CHAR(1),
    start_date      DATE,
    end_date        DATE,
    url             NVARCHAR2(1000),
    qualify_cn      NCLOB,
    pref_cn         NCLOB,
    procedure_cn    NCLOB,
    fetched_at      TIMESTAMP       DEFAULT SYSTIMESTAMP,
    detail_fetched  CHAR(1)         DEFAULT 'N',
    CONSTRAINT uk_job_source UNIQUE (source, source_job_id)
);

CREATE INDEX idx_job_end_date ON tbl_job(end_date);
CREATE INDEX idx_job_org_name ON tbl_job(org_name);
CREATE INDEX idx_job_title ON tbl_job(title);
CREATE INDEX idx_job_source ON tbl_job(source);

-- 첨부파일 테이블
CREATE TABLE tbl_job_file (
    file_id         NUMBER          PRIMARY KEY,
    job_id          NUMBER          NOT NULL,
    file_no         NUMBER,
    sort_no         NUMBER,
    file_name       NVARCHAR2(500),
    file_type       VARCHAR2(20),
    file_url        NVARCHAR2(1000),
    CONSTRAINT fk_job_file FOREIGN KEY (job_id) REFERENCES tbl_job(job_id) ON DELETE CASCADE
);

CREATE INDEX idx_job_file_job_id ON tbl_job_file(job_id);

COMMENT ON TABLE tbl_job IS '채용공고 정보 (잡알리오, 고용24)';
COMMENT ON COLUMN tbl_job.source IS '데이터 출처 (ALIO, WORK24)';
COMMENT ON COLUMN tbl_job.source_job_id IS '출처별 고유 ID (잡알리오 recrutPblntSn, 고용24 empSeqno)';
COMMENT ON COLUMN tbl_job.company_type IS '기업 구분명 (공공기관, 대기업, 중견기업 등)';
COMMENT ON COLUMN tbl_job.detail_fetched IS '상세 정보 조회 여부 (Y/N)';
COMMENT ON COLUMN tbl_job.subst_yn IS '대체인력 여부';

COMMENT ON TABLE tbl_job_file IS '채용공고 첨부파일';
COMMENT ON COLUMN tbl_job_file.file_type IS '파일 유형 (A:공고문, B:입사지원서, C:직무기술서)';

-- ---------------------------------------------------------------------------
-- 이미 VARCHAR2 로 만들어진 테이블이 있을 때 (US7ASCII DB 마이그레이션)
-- 한 문장씩 실행하세요. 이미 NVARCHAR2 인 컬럼은 ORA-01463 등이 날 수 있습니다.
-- ---------------------------------------------------------------------------
-- ALTER TABLE tbl_job MODIFY (title NVARCHAR2(500));
-- ALTER TABLE tbl_job MODIFY (org_name NVARCHAR2(200));
-- ALTER TABLE tbl_job MODIFY (region NVARCHAR2(100));
-- ALTER TABLE tbl_job MODIFY (job_type NVARCHAR2(200));
-- ALTER TABLE tbl_job MODIFY (employment_type NVARCHAR2(100));
-- ALTER TABLE tbl_job MODIFY (career NVARCHAR2(100));
-- ALTER TABLE tbl_job MODIFY (education NVARCHAR2(200));
-- ALTER TABLE tbl_job MODIFY (ncs_nm NVARCHAR2(1000));
-- ALTER TABLE tbl_job MODIFY (hire_type_nm NVARCHAR2(500));
-- ALTER TABLE tbl_job MODIFY (work_rgn_nm NVARCHAR2(200));
-- ALTER TABLE tbl_job MODIFY (recrut_se_nm NVARCHAR2(200));
-- ALTER TABLE tbl_job MODIFY (acbg_cond_nm NVARCHAR2(500));
-- ALTER TABLE tbl_job MODIFY (url NVARCHAR2(1000));
-- ALTER TABLE tbl_job MODIFY (qualify_cn NCLOB);
-- ALTER TABLE tbl_job MODIFY (pref_cn NCLOB);
-- ALTER TABLE tbl_job MODIFY (procedure_cn NCLOB);
-- ALTER TABLE tbl_job_file MODIFY (file_name NVARCHAR2(500));
-- ALTER TABLE tbl_job_file MODIFY (file_url NVARCHAR2(1000));
--
-- company_type 컬럼이 없을 때:
-- ALTER TABLE tbl_job ADD (company_type NVARCHAR2(50));
-- UPDATE tbl_job SET company_type = N'공공기관' WHERE source = 'ALIO' AND company_type IS NULL;
-- COMMIT;
