/* 사용 계정 - id: scott / pw: tiger
 */

/* 미션
 * 1. id: scott / pw: tiger 계정 생성
 * 2. DML(insert/update/delete), DDL(table create/drop/alter),
 *    TCL(commit/rollback) ... 권한 부여
 * 3. oracle도 일반 user인 scott으로 접속 생성
 * 
-- */
--GRANT CONNECT, resource, dba TO scott;
--GRANT UNLIMITED TABLESPACE TO scott;




-- 해당 database 내에 존재하는 table들 검색
SELECT * FROM tab;

-- emp와 dept라는 table이 혹여 존재할 경우 삭제하는 명령어
-- oracle의 경우 mysql처럼 if exists 문장 실행 불가
--drop table emp;
-- drop table dept;

-- dept table 생성
-- 제약조건은 가급적 이름 부여 권장(DDL 학습 예정)
-- 한부서 표현 속성 : 부서번호(중복불허)/ 부서명 / 지역 
CREATE TABLE dept (
    deptno               number(4)  NOT NULL,
    dname                varchar2(20) NOT NULL,
    loc                  varchar2(20),
    CONSTRAINT pk_dept PRIMARY KEY (deptno)
);


SELECT * FROM dept;
-- table 구조 확인 명령어.
-- DBeaver에서 Oracle에서만 실행 불가능
-- DESC dept; 

/* 사본 중복 불허, 검색 기준 데이터 
 * 	- 기본 데이터(기본키값), primary key
 * 
 * number(7,2) : 숫자 전체 7자리, 단 정수 최대 5자리, 소수점이하 2자리
 * number(4) : 전체 숫자 4자리
 * 
 * deptno : dept table의 deptno에 종속적인 데이터 
 * 
 * empno: 사번/ ename: 사원명/ job: 직무 / 
 * mgr: 상사의 사번/ hiredate: 입사일
 * sal: 월급여 / comm: 보너스 , 단 존재 여부 확인 
 * 불가능한 직무 존재 / deptno: 부서번호
 * 
 * 7369 사원의 상사명? 
 *  7369 사원의 상사 번호를 emp table에서 확인 후
 *  상사번호와 상사 이름 검색
 * 상사 사번과 상사 사번이 emp table에 존재
 * 7369 사원의 사원번호도 emp table에 존재
 * - 7369 사원의 mgr 상사번호를 확인 후 다시 empno가
 * mgr 번호와 동일한지 확인 후 empno가 mgr과 동일한 직원의 ename 검색
 * - 하나의 emp table 내부에서 join 존재: self join
 * 
 * 7369 사원의 근무 지역?
 *  - 사원번호는 emp table에 존재, 근무 지역(loc)은 dept에 존재
 *  - 서로 다른 테이블간의 join
 * 
 * 실시간으로 엄청나게 양산되는 데이터는 RDBMS에 저장 및 관리를 하는 것이 좋은지?
 * JSON 포맷의 데이터 저장하는 NoSQL DB(ES, MongoDB..)를 할 것인지?
 * 
 * 현업자들 왈
 *  - table간 join 관계 남발 금지. SQL 느려짐
 * 
 */
CREATE TABLE emp (
    empno                number(4),
    ename                varchar2(20),
    job                  varchar2(20),
    mgr                  number(4),
    hiredate             date,
    sal                  number(7,2),
    comm                 number(7,2),
    deptno               number(4),
    CONSTRAINT pk_emp PRIMARY KEY (empno)
);
 
SELECT * FROM emp;


ALTER TABLE emp ADD CONSTRAINT fk_emp_dept 
FOREIGN KEY (deptno) REFERENCES dept(deptno);


-- 존재하는 table에 데이터 저장
insert into dept values(10, 'ACCOUNTING', 'NEW YORK');
insert into dept values(20, 'RESEARCH', 'DALLAS');
insert into dept values(30, 'SALES', 'CHICAGO');
insert into dept values(40, 'OPERATIONS', 'BOSTON');
  
-- dept table의 모든 데이터 검색
SELECT * FROM dept;


-- db는 자체적으로 데이터를 쉽게 가공가능하게 다양한 내장 함수들 제공
INSERT INTO emp VALUES (7839, 'KING', 'PRESIDENT', NULL, TO_DATE('1981-11-17', 'YYYY-MM-DD'), 5000, NULL, 10);
INSERT INTO emp VALUES (7698, 'BLAKE', 'MANAGER', 7839, TO_DATE('01-05-1981', 'DD-MM-YYYY'), 2850, NULL, 30);
INSERT INTO emp VALUES (7782, 'CLARK', 'MANAGER', 7839, TO_DATE('09-06-1981', 'DD-MM-YYYY'), 2450, NULL, 10);
INSERT INTO emp VALUES (7566, 'JONES', 'MANAGER', 7839, TO_DATE('02-04-1981', 'DD-MM-YYYY'), 2975, NULL, 20);
INSERT INTO emp VALUES (7788, 'SCOTT', 'ANALYST', 7566, TO_DATE('13-07-1987', 'DD-MM-YYYY'), 3000, NULL, 20);
INSERT INTO emp VALUES (7902, 'FORD', 'ANALYST', 7566, TO_DATE('03-12-1981', 'DD-MM-YYYY'), 3000, NULL, 20);
INSERT INTO emp VALUES (7369, 'SMITH', 'CLERK', 7902, TO_DATE('17-12-1980', 'DD-MM-YYYY'), 800, NULL, 20);
INSERT INTO emp VALUES (7499, 'ALLEN', 'SALESMAN', 7698, TO_DATE('20-02-1981', 'DD-MM-YYYY'), 1600, 300, 30);
INSERT INTO emp VALUES (7521, 'WARD', 'SALESMAN', 7698, TO_DATE('22-02-1981', 'DD-MM-YYYY'), 1250, 500, 30);
INSERT INTO emp VALUES (7654, 'MARTIN', 'SALESMAN', 7698, TO_DATE('28-09-1981', 'DD-MM-YYYY'), 1250, 1400, 30);
INSERT INTO emp VALUES (7844, 'TURNER', 'SALESMAN', 7698, TO_DATE('08-09-1981', 'DD-MM-YYYY'), 1500, 0, 30);
INSERT INTO emp VALUES (7876, 'ADAMS', 'CLERK', 7788, TO_DATE('13-07-1987', 'DD-MM-YYYY'), 1100, NULL, 20);
INSERT INTO emp VALUES (7900, 'JAMES', 'CLERK', 7698, TO_DATE('03-12-1981', 'DD-MM-YYYY'), 950, NULL, 30);
INSERT INTO emp VALUES (7934, 'MILLER', 'CLERK', 7782, TO_DATE('23-01-1982', 'DD-MM-YYYY'), 1300, NULL, 10);


-- 영구 저장
commit;

SELECT * from emp;

select * from dept;
