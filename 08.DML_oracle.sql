-- 8.DML_oracle.sql
/* 
- DML : Data Mainpulation Language
            데이터 조작 언어
	   (select(DQL)/insert/update/delete 모두 다 DML)
	   - 이미 존재하는 table에 데이터 저장, 수정, 삭제, 검색 
	   - commit과 rollback(트랜젝션)이 적용되는 명령어
	   	insert/update/delete에만 적용

* DBeaver 사용시 주의사항
1. DML에만 반영(트랜잭션 관련 내용)
2. DBeaver의 기본 기질: auto commit;
	- UI상에서 개발자가 수작업 명령어로 제어하겠다고 설정 가능함
3. 순수 DB 관점
	1) mysql: 기본 기질 auto commit;
	2) oracle: 기본 기질이 commit과 rollback은 개발자가 명령어로 직접 제어
	   	   
   
1. insert sql문법
	1-1. 모든 칼럼에 데이터 저장시 
		insert into table명 values(데이터값1, ...)

	1-2.  특정 칼럼에만 데이터 저장시,
		명확하게 칼럼명 기술해야 할 경우 
		insert into table명 (칼럼명1, ...) values(칼럼과매핑될데이터1...)


2. update 
	2-1. 모든 table(다수의 row)의 데이터 한번에 수정
		- where조건문 없는 문장
		- update table명 set 칼럼명=수정데이타;

	2-2. 특정 row값만 수정하는 방법
		- where조건문으로 처리하는 문장
		- update table명 set 칼럼명=수정데이타[, 컬럼명2=수정데이터2,..] where 조건sql;
		
		
3. delete		
	- 존재하는 데이터 삭제

*/
 
/* 원본 table 수정 없이 연습용 table을 새로 생성해서 crud 실습
 * emp, dept 원본 테이블엔 dml 금지
 */
-- *** insert ****
-- 1. 칼럼명 기술없이 데이터 입력
-- table 자체가 생성시에 컬럼 순으로 데이터 값들도 설정해서 저장
drop table emp01;
drop table emp02;

-- 데이터 구조와 데이터만 복제해서 새로 생성
SELECT * FROM emp;

-- 원본 table의 제약 조건을 제외한 table 구조와 데이터 복제
CREATE TABLE emp01 AS SELECT * FROM emp;
SELECT * FROM emp01;

CREATE TABLE emp02 AS SELECT empno, ename, sal FROM emp;
SELECT * FROM emp02;

-- 거짓 조건 적용시 table 구조만 복제(단, primal key와 같은 제약조건 제외)
CREATE TABLE emp03 AS SELect * FROM emp WHERE 1=0;
SELECT * FROM emp03;

DROP TABLE emp01;
DROP TABLE emp02;
DROP TABLE emp03;

CREATE TABLE emp01 AS SELECT empno, ename FROM emp;
SELECT * FROM emp01;
-- 컬럼명 기술 후 순서 맞게 데이터 저장
INSERT INTO emp01 (empno, ename) VALUES (1, '사재헌');
SELECT * FROM emp01;

-- 컬럼명 기술 없이 데이터 저장
INSERT INTO emp01 VALUES (2, '이채유');
DELETE FROM emp01 WHERE empno = 2;



-- 2. 칼럼명 기술후 데이터 입력 
-- 저장하고자 하는 데이터의 순서를 컬럼명 명시하면서 변경 가능
-- null을 허용하는 컬럼에 값 미저장시 특정 컬럼만 명시해서 값 저장 가능



select * from emp01;

-- 0으로 검색하는 현 sql문장은 사번이 0인 사람은 없기 때문에 가치없는 문장
select * from emp01 where empno=0;

insert into emp01 (empno, ename, deptno ) values (5, '재석2', 70);
select * from emp01;


-- 3. 하나의 table에 한번에 데이터 insert하기 
-- , 구분자로 () 표현을 적용해서 저장
drop table if exists emp01;
drop table if exists emp02;
create table emp01 as select empno, ename, deptno from emp where 1=0;
create table emp02 as select empno, ename, deptno from emp where 1=0;
select * from emp01;
select * from emp02;




select * from emp01;



-- 4. 데이터만 삭제 - rollback으로 복구 불가능한 데이터 삭제 명령어
truncate table emp01;
truncate table emp02;

rollback;  -- 의미 없음
select * from emp01;

DROP TABLE emp01;
CREATE TABLE emp01 AS SELECT * FROM emp;
SELECT * FROM emp01;

DELETE FROM emp01;
SELECT * FROM emp01;
ROLLBACK; -- commit 목록을 되돌리는 명령어
SELECT * FROM emp01;








-- *** update ***
-- 1. 테이블의 모든 행 변경
drop table emp01;
create table emp01 as select * from emp;
select deptno from emp01;

-- deptno값을 50으로 변경
UPDATE emp01 SET deptno=50;
select deptno from emp01;
rollback;

-- 2. emp01 table의 모든 사원의 급여를 10% 인상
DROP TABLE emp01;
CREATE TABLE emp01 AS SELECT empno, sal, hiredate, ename FROM emp;
SELECT * FROM emp01;
SELECT sal*1.1 FROM emp01;
UPDATE emp01 SET sal=sal*1.1;


-- 3. emp01의 모든 사원이 입사일을 오늘로 변경

-- 10번 부서 번호를 50으로 변경


select * from emp01;
commit;

 


-- 2. ? emp01 table의 모든 사원의 급여를 10%(sal*1.1) 인상하기
-- ? emp table로 부터 empno, sal, hiredate, ename 순으로 table 생성
desc emp01;
drop table if exists emp01;

create table emp01 as select empno, sal, hiredate, ename from emp;
desc emp01;
select * from emp01;

select sal from emp01;



select sal from emp01;
commit;



-- ? 3. emp01의 모든 사원의 입사일을 오늘로 바꿔주세요
select now();
SELECT sysdate FROM dual;
UPDATE emp01 SET hiredate = sysdate;
SELECT * FROM emp01;
COMMIT;

select * from emp01;




select * from emp01;
commit;



-- ? 4. 급여가 3000이상(where sal >= 3000)인 사원의 급여만 10%인상
select sal from emp01;
UPDATE emp01 SET sal = sal * 1.1 WHERE sal >= 3000;
SELECT * FROM emp01;
commit;


-- 5. ?emp01 table 사원의 급여가 1000이상인 사원들의 급여만 500원씩 삭감 
-- insert/update/delete 문장에 한해서만 commit과 rollback 영향을 받음
select sal from emp01;
UPDATE emp01 SET sal = sal - 500 WHERE sal >= 500;
SELECT * FROM emp01;




select sal from emp01;
commit;



-- 6. ? emp01 table에 DALLAS(dept의 loc)에 위치한 부서의 소속 사원들의 급여를 1000인상
-- 서브쿼리(쿼리 내부에 또 다른 쿼리(질의, query, select)) 사용
drop table emp01; 
create table emp01 as select * from emp;
select * from emp01;

/* select 검색 컬럼
 * from table명
 * where 서브쿼리
 * 
 * inline 서브쿼리
 * select 검색컬럼
 * from 서브쿼리
 * 
 */
SELECT * FROM emp01
WHERE deptno = (
	SELECT deptno FROM dept 
	WHERE loc = 'DALLAS'
);


select * from dept;
UPDATE emp01 SET sal = sal + 1000
WHERE deptno = (
	SELECT deptno FROM dept 
	WHERE loc = 'DALLAS'
);





select sal from emp01;
SELECT sal FROM emp;

select sal from emp01;
commit;

-- emp01 table, inline view(from절 subquery)
CREATE TABLE emp02 AS SELECT empno, ename, sal, comm FROM emp01;
SELECT * FROM emp02;
COMMIT;

SELECT empno, ename FROM emp02;
-- 오류: from절에는 sal 컬럼 미존재
/* from 절의 전제 조건은 table 구조의 데이터가 이미 사전에 존재한다고 여김
 * inline view의 경우 select empno, ename from emp02가 실제로 존재하지 않고
 * 이미 존재하는 emp02 table로부터 검색된 결과물
 * 임시로 생성된 논리적 table (View)
 */
SELECT sal FROM (SELECT empno, ename FROM emp02);



-- 7. ? emp01 table의 SMITH 사원의 부서 번호를 30으로, 직급은 MANAGER 수정
-- 두개 이상의 칼럼값 동시 수정
select deptno, job from emp01 where ename='SMITH';

UPDATE emp01 SET deptno = 30, job = 'MANAGER' WHERE ename='SMITH';
SELECT * FROM emp01;
COMMIT;



select deptno, job from emp01 where ename='SMITH';
commit;


-- *** delete ***
-- 8. 하나의 table의 모든 데이터 삭제
select * from emp01;
DELETE FROM emp01;


select * from emp01;
rollback;
select * from emp01;


-- 9. 특정 row 삭제(where 조건식 기준)
-- deptno가 30번 부서의 모든 사원들 사제
delete from emp01 where deptno=30;
select * from emp01;

rollback;

-- 10. emp01 table에서 comm 존재 자체가 없는(null) 사원 모두 삭제
select sal, comm from emp01;
DELETE FROM emp01 WHERE comm IS NULL;
ROLLBACK;


select sal, comm from emp01;
rollback;

-- 11. emp01 table에서 comm이 null이 아닌 사원 모두 삭제
select * from emp01;
DELETE FROM emp01 WHERE comm IS NOT NULL;


select * from emp01;
rollback;


-- 12. emp01 table에서 부서명이 RESEARCH 부서(dept table의 dname)에 소속된 사원 삭제 
-- 서브쿼리 활용
select * from emp01;
DELETE FROM emp01 WHERE comm IS NOT NULL;


select * from dept;
select deptno from dept where dname='RESEARCH';


select * from emp01;
rollback;



-- 13. table 전체 내용 삭제
select * from emp01;


select * from emp01;

rollback;
select * from emp01;



