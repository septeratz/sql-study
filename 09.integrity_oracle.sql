-- 9.integrity.sql
-- DB 자체적으로 강제적인 제약 사항 설정

/*
1. table 생성시 제약조건을 설정하는 기법 
CREATE TABLE table_name (
    column1 datatype constraint,
    column2 datatype constraint,
    column3 datatype constraint,
    ....
);   

2. Data Dictionary란?
	- 제약 조건등의 정보 확인
	- MySQL Server의 개체에 관한 모든 정보 보유하는 table
		- 일반 사용자가 검색은 가능하나 insert/update/delete 불가
	- information_schema

3. 제약 조건 종류
	emp와 dept의 관계
		- dept 의 deptno가 원조 / emp 의 deptno는 참조
		- dept : 부모 table / emp : 자식 table(dept를 참조하는 구조)
		- dept의 deptno는 중복 불허(not null) - 기본키(pk, primary key)
		- emp의 deptno - 참조키(fk, foreign key, 외래키)
	
	
	2-1. PK[primary key] - 기본키, 중복불가, null불가, 데이터들 구분을 위한 핵심 데이터
		: not null + unique
	2-2. not null - 반드시 데이터 존재
	2-3. unique - 중복 불가, null 허용
	2-4. check - table 생성시 규정한 범위의 데이터만 저장 가능 
	2-5. default - insert시에 특별한 데이터 미저장시에도 자동 저장되는 기본 값
				- 자바 관점에는 멤버 변수 선언 후 객체 생성 직후 멤버 변수 기본값으로 초기화
	* 2-6. FK[foreign key] 
		- 외래키[참조키], 다른 table의 pk를 참조하는 데이터 
		- table간의 주종 관계가 형성
		- pk 보유 table이 부모, 참조하는 table이 자식
	
4. 제약조건 적용 방식
	4-1. table 생성시 적용
		- create table의 마지막 부분에 설정
			방법1 - 제약조건명 없이 설정
			방법2 - constraints 제약조건명 명식
			
		- 참고 : mysql의 pk에 설정한 사용자 정의 제약조건명은 data 사전 table에서 검색 불가
			oracle db는 명확하게 사용자 정의 제약조건명 검색 

	4-2. alter 명령어로 제약조건 추가
	- 이미 존재하는 table의 제약조건 수정(추가, 삭제)명령어
		alter table 테이블명 modify 컬럼명 타입 제약조건;
		
	4-3. 제약조건 삭제(drop)
		- table삭제 
		alter table 테이블명 alter 컬럼명 drop 제약조건;
		
*/

use fisa;


-- 1. table 삭제
drop table emp01; 


-- 2. 사용자 정의 제약 조건명 명시하기
create table emp01(
	empno int not null,
	ename varchar(10)
);

desc emp01;

-- oracle에 사전 table 검색
SELECT * FROM user_constraints;

-- 3. emp table의 제약조건 조회
-- table 생성시 컬럼 선언시에 not null ???
-- mysql에서는 table이 소문자여도 검색 가능
-- oracle db에선 사전 table에 테이블 정보 저장시 대문자명으로 table명 저장
-- 대문자명으로만 검색 필수
select * from user_constraints where TABLE_NAME = 'EMP01';
/* create table emp01(
	empno int not null,
	ename varchar(10)
); */

-- empno : not null / ename : null
insert into emp01 (empno, ename) values (1, '재석');
select * from emp01;

insert into emp01 (empno) values (2);  -- ok
select * from emp01;

-- ? 실행해 보기
insert into emp01 (ename) values ('연아');
select * from emp01;
-- SQL Error [1400] [23000]: ORA-01400: cannot insert NULL into ("SCOTT"."EMP01"."EMPNO")


-- *** not null ***
-- 4. alter 로 ename 컬럼을 not null로 변경
DROP TABLE emp01;
CREATE TABLE emp01 (
	empno number(4) PRIMARY KEY,
	ename varchar2(20) NOT NULL
);

-- emp01의 ename엔 null이 없어야 정상 실행
delete from emp01 where ename is null;
select * from emp01;

-- ? emp01 table의 ename 컬럼을 not null로 제약조건 추가해 보기
-- varchar(10)

SELECT * FROM user_constraints WHERE table_Name='EMP01';
SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP01';


/* *** oracle등의 db에는 제약조건명 불명시에는 자동으로 db 엔진에서 이름 부여
 * not null만 이름 부여를 보편적으로 함
 * 다른 제약조건 table 다양함, 관리 측면 및 이슈 발생을 고려하여 가급적 이름 부여 권장
 * oracle 자체 이름 SYS_XXXX
 * 사용자 정의 이름 부여시: table명, 컬럼명, 제약조건 조합된 약어
 * 
 */
-- SQL Error [1400] [23000]: ORA-01400: cannot insert NULL into ("SCOTT"."EMP01"."ENAME")
INSERT INTO emp01 (empno) values(2);

INSERT INTO emp01 values(1, '재석');
-- SQL Error [1] [23000]: ORA-00001: unique constraint (SCOTT.SYS_C007009) violated
INSERT INTO emp01 values(1, '지은');




-- 5. drop 후 dictionary table 검색
drop table emp01;

-- emp01에 대한 정보가 소멸된 상태 확인을 위한 명령어
-- table 삭제시 제약조건도 자동 삭제
select * from user_CONSTRAINTS 
where table_name='emp01';


-- 6. 제약 조건 설정후 insert 
create table emp01(
	empno int not null,
	ename varchar(10)
);

insert into emp01 values(1, 'tester');
select * from emp01;
insert into emp01 (empno, ename) values(2, 'tester');
insert into emp01 (empno) values(3);
select * from emp01;



-- *** unique ***
-- 7. unique : 고유한 값만 저장 가능, null 허용
drop table emp02;
CREATE TABLE emp02(
	empno number(4) PRIMARY KEY,
	ename varchar(20) UNIQUE
);

-- unique: U로 표현
SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP02';

insert into emp02 values(1, 'tester');
select * from emp02;

insert into emp02 (empno, ename) values(2, 'master');  -- ok 즉 null 허용
select * from emp02;


insert into emp02 (empno) values(3);  -- ok 즉 null 허용
select * from emp02;

-- ?
insert into emp02 (empno) values(2);  
select * from emp02;



-- 8. alter 명령어로 ename에 unique 적용
desc emp02;
select * from emp02;

-- ename이 null인 사람 삭제
delete from emp02 where ename is null;
desc emp02;
select * from emp02;

-- ? ename 컬럼에 unique 설정 추가


desc emp02;

select * from information_schema.TABLE_CONSTRAINTS tc 
where table_name='emp02';


-- *** Primary key ***

-- 9. pk설정 : 데이터 구분을 위한 기준 컬럼, 중복과 null 불허
/* 제약조건 설정방법
 * 1. table 생성 시
 * 	1) 컬럼 선언 시에 직접 반영
 * 	2) 컬럼 선언 완료 후 table 문장 종료 직전에 설정
 * 
 */
-- pk_empno_emp03이라는 이름의 제약조건 명시
DROP TABLE emp03;
CREATE TABLE emp03(
	empno number(4),
	ename varchar(20) NOT NULL,
	CONSTRAINT pk_empno_emp03 PRIMARY KEY (empno)
);


SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP03';





select * from information_schema.TABLE_CONSTRAINTS tc 
where table_name='emp03';

desc emp03;

-- ? 동일한 1값 insert 시도해 보기
insert into emp03 values (1, 'tester');
insert into emp03 values (1, 'master'); 

select * from emp03;



-- 11. alter & pk 명령어 적용
drop table emp03;

CREATE TABLE emp03(
	empno NUMBER(4),
	ename varchar2(10) NOT null
);

SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP03';

-- ? alter 명령어로 empno 칼럼을 pk로 설정하기
ALTER TABLE emp03 ADD CONSTRAINT emp03_pk_empno PRIMARY KEY (empno);


SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP03';


-- ?
insert into emp03 values (1, 'tester');
insert into emp03 values (1, 'master'); 

select * from emp03;


-- 12. 제약 조건 삭제

SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP03';

ALTER TABLE emp03 DROP PRIMARY KEY;

SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP03';



-- *** foreign key ***

-- 13. 외래키[참조키]
-- emp table 기반으로 emp04 복제 단 제약조건은 적용되지 않음
-- alter 명령어로 table의 제약조건 추가 

drop table emp04;
create table emp04 as select * from emp;


SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP04';


-- dept table의 deptno를 emp04의 deptno에 참조 관계 형성
-- 생성시 fk 설정
DROP TABLE emp04;
-- step01: table 생성시 pk, fk 설정
-- empno는 pk, deptno는 dept의 deptno를 참조하는 fk
CREATE TABLE emp04(
	empno number(4),
	ename varchar2(20) NOT NULL,
	deptno number(4),
	CONSTRAINTS emp04_empno_pk PRIMARY KEY (empno),
	CONSTRAINTS emp04_empno_ename FOREIGN KEY (deptno) REFERENCES dept(deptno)
);

SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP04';

insert into emp04 values (1, '연아', 10);
insert into emp04 values (2, '재석', 10);
-- dept의 deptno에 없는 데이터 저장 시도
-- SQL Error [2291] [23000]: ORA-02291: 
-- integrity constraint (SCOTT.EMP04_EMPNO_ENAME) violated - parent key not found
insert into emp04 values (3, '구씨', 77);  

select * from emp04;

-- 14. alter & fk drop : dict table에서 이름 확인후 삭제 
ALTER TABLE emp04 DROP CONSTRAINTS emp04_empno_ename;

SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP04';

-- 이름으로 제약조건 삭제



select * from information_schema.TABLE_CONSTRAINTS where table_name='emp04';



-- alter & fk add
drop TABLE  emp04;

create table emp04(
	empno int,
	ename varchar(10) not null,
	deptno int
);

SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP04';


-- 실기 시험문제
ALTER TABLE emp04 ADD CONSTRAINTS fk_emp04_empno FOREIGN KEY (empno) REFERENCES emp(empno);

SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP04';



-- ? dept의 deptno를 참조하는 fk 설정하기



select * from information_schema.TABLE_CONSTRAINTS where table_name='emp04';

-- ? 제약조건 이름 검색해서 삭제하기
alter table emp04 drop foreign key ?;


select * from information_schema.TABLE_CONSTRAINTS where table_name='emp04';

-- alter & fk & 제약조건명 명시




	
select * from information_schema.TABLE_CONSTRAINTS where table_name='emp04';

-- ? 사용자 정의 제약 조건명으로 fk 설정 삭제
alter table emp04 drop foreign key fk_deptno_emp04;
select * from information_schema.TABLE_CONSTRAINTS where table_name='emp04';


-- *** check ***	
-- 15. check : if 조건식과 같이 저장 직전의 데이터의 유효 유무 검증하는 제약조건 

drop TABLE emp05;
CREATE TABLE emp05 (
	empno number(4) PRIMARY KEY,
	ename varchar2(20) NOT NULL,
	age number(2),
	CHECK (age BETWEEN 0 AND 99)
);

-- 0초과 데이터만 저장 가능한 check

SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP05';

-- ?
insert into emp05 values(1, 'master', 10);
-- SQL Error [2290] [23000]: ORA-02290: check constraint (SCOTT.SYS_C007023) violated
insert into emp05 values(2, 'master', -10);  -- error

select * from emp05;


-- 18. ? gender라는 컬럼에는 데이터가 M 또는(or) F만 저장되어야 함
-- java: 문자열 string, 문자 char
-- RDBMS: 동적 크기의 문자열 varchar2 / 고정 크기 문자열 char
drop table if exists emp06;

create table emp06(
	empno int,
	ename varchar(10) not null,
	gender char(1),
	CHECK (gender IN('F', 'M'))
);

SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP06';

select * from information_schema.TABLE_CONSTRAINTS where table_name='emp06';
 
insert into emp06 values(1, 'master', 'F');
insert into emp06 values(2, 'master', 'T');  -- 에러
insert into emp06 values(2, 'master', 'M');  
select * from emp06;




-- 19. alter & check
/* client가 브라우저로 저장 시도
 * - M, F만 선택 가능하게 js로 처리 -> back에서 검증 -> sql문장으로 검증
 * - M 또는 F 입력 등 서버에 전송할 경우 백엔드에서 철저하게 검증...?
 */
drop table emp06;

-- char(3) -  무조건 3byte 메모리 점유(고정 문자열 크기 타입)
-- varchar(10) - 가변적인 문자열 메모리 즉 최대 10byte 의미 (가변적 문자열 크기 타입)
create table emp06(
	empno int,
	ename varchar(10) not null,
	gender char(1)
);
SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP06';

alter table emp06 add check ( gender in ('F', 'M') );
SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP06';

-- ?
insert into emp06 values(1, 'master', 'F');
insert into emp01 values(2, 'master', 'T'); -- error
select * from emp06;


-- *** default ***
-- 20. 컬럼에 기본값 설정
-- insert시에 데이터를 저장하지 않아도 자동으로 기본값으로 초기화(저장)
drop table emp06;

create table emp06(
	empno int,
	ename varchar(10) not null,
	age number(3) DEFAULT 1
);


SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP06';

insert into emp06 values(1, 'master', 10);
select * from emp06;

-- age 컬럼에 데이터 저장 생략임에도 1이라는 값 자동 저장
insert into emp06 (empno, ename) values(2, 'master');  
select * from emp06;


-- 21. alter & default

drop table emp06;

create table emp06(
	empno int,
	ename varchar(10) not null,
	age NUMBER(3) 
);


SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP06';


insert into emp06 values(1, 'master', 10);
select * from emp06;

insert into emp06 (empno, ename) values(2, 'use02');
select * from emp06;

ALTER TABLE emp06 MODIFY (age DEFAULT 1);

SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP06';


-- 22. default drop 
-- defalut 제약조건 삭제
-- age 컬럼은 존재만 하는 상황

-- mysql용
alter table emp06 alter age drop default;
select * from information_schema.TABLE_CONSTRAINTS where table_name='emp06';
desc emp06;

-- oracle용
ALTER TABLE emp06 MODIFY (age DEFAULT 1);

SELECT constraint_name, constraint_type, table_name 
FROM user_constraints WHERE table_Name='EMP06';

-- ?
insert into emp06 (empno, ename) values(4, 'use04');
SELECT * FROM emp06;