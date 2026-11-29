# SQL 실행 순서

로컬 Oracle에서 **book_ex** 계정으로 SQL Developer의 **스크립트 실행(F5)** 으로 실행합니다.
이미 만들어진 테이블이 있으면 `ORA-00955`(이미 사용 중인 이름)가 나므로 그 파일은 건너뜁니다.

| 순서 | 파일 | 역할 | 실행 계정 | 먼저 필요한 것 |
|---|---|---|---|---|
| 1 | `00_create_user.sql` | DB 사용자 book_ex 생성 (최초 1회) | SYSTEM (PDB에서 실행) | - |
| 2 | `01_board_schema.sql` | 게시판 `tbl_board` + 샘플 글 | book_ex | - |
| 3 | `02_member_schema.sql` | 회원 `tbl_member`, 권한 `tbl_member_auth`, 테스트 계정 admin/user1 | book_ex | - |
| 4 | `02_job_schema.sql` | 채용공고 `tbl_job`, 첨부 `tbl_job_file` | book_ex | - |
| 5 | `03_admin_schema.sql` | 알림 `tbl_notification`, 관심 분야 `tbl_member_interest` | book_ex | **3번 (회원 테이블)** |

- 파일 번호는 만든 순서이며, `02_member`와 `02_job`은 서로 의존하지 않아 순서는 상관없습니다.
- 위 표의 "순서" 열이 실제 실행 순서입니다.
- 테스트 계정 `admin` / `user1` 의 비밀번호는 모두 `1234` 입니다. 배포 전에 반드시 바꾸세요.
- 한글이 들어가는 채용공고·알림 컬럼은 `NVARCHAR2`(DB 문자셋과 무관)로 만들어져 있습니다.
