-- fisa 실습
-- MySQL 8.x 접속, USER 생성 및 USER 삭제 명령어
-- mysql 특징 : 생성되는 user의 활용 범위를 별도로 추가
-- local에서만 접속? 전역에서 접속?

-- 1단계 : root로 접속
-- 2단계 : 일반 USER 생성 및 권한 부여 및 USER list 확인
-- 3단계 : dbeaver 등으로 접속 및 test


-- CREATE USER 'root'@'%' IDENTIFIED BY 'root';
-- GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
-- FLUSH PRIVILEGES;


-- 1. mysql 접속
-- mysql -u root -p


-- 2. 접속 종료
-- quit;

-- 이미 존재하는 mysql database로 진입 및 user 리스트 검색
use mysql;
select user, host from user;

-- mysql database 내에 user table 검색
select user, host from mysql.`user`;


-- 3-1. 로컬 user 생성
-- CREATE USER 'user_name'@'localhost' identified BY 'password'
CREATE USER 'user01'@'localhost' identified BY 'user01';
select user, host from mysql.`user`;

-- 3-2. 외부 접속 user 생성
CREATE USER 'user01'@'%' identified BY 'user01';
select user, host from mysql.`user`;

-- fisa라는 database 생성
create database fisa;

-- 4.user 목록 확인
-- mysql 접속 -> user list 확인

use mysql;
select user, host from user;


-- 5. user 생성 및 권한 부여
-- root로 mysql database 접속 후 user 생성 후 권한 부여 해야만 해당 database 접속 및 crud 가능
-- 권한 미여시 database 접속 자체가 불가 
-- GRANT ALL PRIVILEGES ON DB이름.* TO '사용자'@'localhost'

-- 모든 데이터베이스에 권한 부여
-- grant all privileges on *.* to 'user01'@'%';

GRANT ALL PRIVILEGES ON fisa.* TO 'user01'@'%';
-- fisa 데이터베이스에 권한 부여
grant all privileges on fisa.* to 'user01'@'localhost';

flush privileges;


-- 6. user 삭제
-- 삭제 후 다른 tool등으로도 접속 불가
-- DROP USER '사용자'@'localhost'
DROP USER 'user01'@'localhost';
DROP USER 'user01'@'%';

-- 7. user 사용자 권한 조회
-- root로 접속
-- SHOW GRANTS FOR '사용자계정'@'호스트';
show grants  for 'user01'@'localhost';
+--------------------------------------------------------------+
| Grants for user01@localhost                                  |
+--------------------------------------------------------------+
| GRANT USAGE ON *.* TO `user01`@`localhost`                   |
| GRANT ALL PRIVILEGES ON `fisa`.* TO `user01`@`localhost` |
+--------------------------------------------------------------+









