/* 주의 사항
 * 단일 line 주석 작성시 -- 와 내용 사이에 blank 필수
 */

insert into dept values(10, '인사과', '마포');
insert into dept values(70, '인사과', '마포');
select * from dept;
UPDATE DEPT SET loc='마포' WHERE deptno=80;
-- 1. 해당 계정이 사용 가능한 모든 table 검색
SELECT * FROM tab;

-- 2. emp table의 모든 내용(모든 사원(row), 속성(컬럼)) 검색
SELECT * FROM emp;

-- 3. emp의 구조 검색
-- DESC emp; 

-- 4. emp의 사번(empno)만 검색
SELECT empno FROM emp;
SELECT empno AS "사번"  FROM emp;


-- 5. emp의 사번(empno), 이름(ename)만 검색
SELECT empno, ename FROM emp;

-- 6. emp의 사번(empno), 이름(ename)만 검색(별칭 적용)
SELECT empno AS "사번", ename AS "이름" FROM emp;

-- 7. 부서 번호(deptno) 검색
SELECT deptno FROM emp;
SELECT deptno FROM DEPT;

-- 8. 중복 제거된 부서 번호 검색 : emp
-- 주의사항: order by를 사용하지 않고 검색할 경우 순서 보장 불가
SELECT DISTINCT deptno FROM EMP;

-- 9. 8 + 오름차순 정렬(order by)해서 검색
-- 오름 차순 : asc  / 내림차순 : desc
-- 실행 순서: from -> select -> order by
SELECT DISTINCT deptno FROM emp ORDER BY deptno ASC;
SELECT DISTINCT deptno FROM emp ORDER BY deptno DESC;

-- 10. ? 사번(empno)과 이름(ename) 검색 단 사번은 내림차순(order by desc) 정렬
SELECT empno, ename FROM emp ORDER BY empno DESC;

-- 11. ? dept table의 deptno 값만 검색 단 오름차순(asc)으로 검색
SELECT deptno FROM dept ORDER BY deptno ASC;

-- 12. ? 입사일(hiredate) 검색, 
-- 입사일이 오래된 직원부터 검색되게 해 주세요
-- 고려사항 : date 타입도 정렬(order by) 가능 여부 확인
SELECT hiredate FROM emp ORDER BY EMP.HIREDATE ASC;



-- 13. ?모든 사원의 이름과 월급여(sal)와 연봉(sal*12) 검색
SELECT ename, sal, sal*12 AS "연봉" FROM emp;

/* 결측치 - 데이터가 없음을 의미
 * 이상치 - 과하게 적거나 과하게 많은, 즉 기준 데이터와 너무 동떨어진 이상 데이터
 *  
 */

-- 모든 사원의 이름과 월급여(sal)와 연봉(sal*12)+comm 검색
-- comm이 null인 경우 검색시 null값으로 전부 치환시켜버림
-- 해결책: nul값은 0값으로 치환 후 검색
-- nvl() 함수: oracleDB 자체 내장 함수 (필요 데이터 = NULL값 보유 컬럼, 치환 데이터 / 반환값)
SELECT ename, sal, sal*12+comm, sal*12+NVL(comm, 0) AS "연봉" FROM emp;
SELECT comm, NVL(comm, 0) FROM emp;

-- *** 조건식 ***
-- 15. comm이 null인 사원들의 이름과 comm만 검색
-- where 절 : 조건식 의미
-- select, from, where
SELECT ename, comm FROM emp;
-- null 값을 보유한 컬럼의 오름차순 정렬의 경우 null이 아닌 값 우선 검색
SELECT ename, comm FROM emp ORDER BY comm ASC;

-- 내림차순의 경우 null이 우선 검색
SELECT ename, comm FROM emp ORDER BY comm DESC;

-- null사원만 검색: is null
SELECT ename, comm FROM emp WHERE comm IS NULL;
SELECT ename, comm FROM emp WHERE comm IS NOT NULL;

-- 16. comm이 null이 아닌 사원들의 이름과 comm만 검색
-- where 절 : 조건식 의미
-- 아니다 라는 부정 연산자 : not

-- 17. ? 사원명이 스미스인 사원의 이름과 사번만 검색
-- = : db에선 동등비교 연산자
-- 참고 : 자바에선  == 동등비교 연산자 / = 대입연산자
SELECT ename, empno FROM emp WHERE emp.ENAME = 'SMITH';

-- 18. 부서번호가 10번 부서의 직원들 이름, 사번, 부서번호 검색
-- 단, 사번은 내림차순 검색
SELECT ename, empno, deptno FROM emp WHERE emp.DEPTNO = 10 ORDER BY empno DESC;



-- 19. ? 기본 syntax를 기반으로 
-- emp  table 사용하면서 문제 만들기
-- 이름이 5글자 이상이 사원의 이름과 부서번호 출력하기
SELECT ename AS "이름", deptno AS "부서번호" FROM emp WHERE LENGTH(ename) >= 5;


-- 20. 급여가 900이상인 사원들 이름, 사번, 급여 검색 
SELECT ename, empno, deptno FROM emp WHERE sal >= 900;

-- 21. deptno 10, job 은 manager(대문자로) 이름, 사번, deptno, job 검색
SELECT ename, empno, deptno, job FROM emp WHERE LOWER(JOB)='manager';
SELECT ename, empno, deptno, job FROM emp WHERE JOB=upper('manager'); -- 추천
-- IT 용어: 대문자 표현(upper, uppercase) / 소문자 표현 (lower, lowercase)
-- 소문자 manager는 미존재 따라서 검색 안됨
-- 대소문자 구분 없이 검색을 위한 해결책(대소문자 호환 함수)
-- upper() : 소문자 -> 대문자 / lower() : 대문자 -> 소문자
/* 실 데이터를 보유하고 있진 않으나 test 검색시 활용되는 table 존재:
 * 잉여 table, 또는 더미 table = dual
 * 
 */
SELECT 'fisa', upper('fisa'), lower('fisa') FROM dual;
-- oracle은  mysql과 달리 from절 필수
--select 'fisa';
--select upper('fisa');


-- 22.? deptno가 10 아닌 직원들 사번, 부서번호만 검색
-- 부정연산자 not / != / <>
SELECT empno, deptno FROM emp WHERE deptno != 10;
SELECT empno, deptno FROM emp WHERE deptno <> 10;
SELECT empno, deptno FROM emp WHERE NOT deptno = 10;


-- 23. sal이 2000이하(sal <= 2000) 이거나(or) 3000이상(sal >= 3000)인 사원명, 급여 검색
SELECT ename, sal FROM emp WHERE sal <= 2000 OR sal >= 3000;


-- 24.  comm이 300 or 500 or 1400인
SELECT * FROM emp WHERE comm = 300 OR comm = 500 OR comm = 1400;
-- in 연산식 사용해서 좀더 개선된 코드
SELECT * FROM emp WHERE comm IN (300, 500, 1400);
-- 25. ?  comm이 300 or 500 or 1400이 아닌 사원명 검색
SELECT * FROM emp WHERE comm NOT IN (300, 500, 1400);

/* 정렬된 데이터 검색 - end user 요청
 * 방법 1. SQL의 orderby절로 처리?
 * 방법 2. java backend단에서 검색된 데이터를 java 로직으로 처리?
 * 방법 3. client 브라우저에서 정렬 전 데이터 응답 후 JS로 client 브라우저에서 처리?
 * 		js react, vue
 * 
 * db 상에서의 date 타입: 년월일
 * yyyy-mm-dd, yyyy/mm/dd, yy/mm/dd ...
 * client 응답하는 날짜 형식의 가공은 어디서?
 * 
 * db의 타입
 * - 숫자 (정수 number, int / 실수  number(전체자릿수, 소수점자릿수), double)
 * - 날짜 (date)
 * - 문자열 (varchar(크기): oracle에선 varchar2, mysql에선 varchar)
 * 
 * db의 타입 <-> 프로그래밍 단타입
 * - 날짜 타입: String타입, java.sql.Date, java.util.Date등
 * 			  선호하는 처리 타입은 String
 */

-- 주의사항: db별 date 타입값 처리시 함수 호출 여부가 달라짐

-- 26. 81/09/28 날 입사한 사원 이름.사번 검색
-- date 타입 비교 학습
-- date 타입은 '' 표현식 가능
-- yy/mm/dd 포멧은 차후에 변경 예정(함수)
SELECT hiredate FROM emp;
-- 아래 문장들은 전부 에러
--SELECT ename, empno FROM emp WHERE HIREDATE = '1981/09/28';
--SELECT ename, empno FROM emp WHERE HIREDATE = '81/09/28';
--SELECT ename, empno FROM emp WHERE HIREDATE = 81/09/28;
--SELECT ename, empno FROM emp WHERE HIREDATE = '1981-09-28';
--SELECT ename, empno FROM emp WHERE HIREDATE = 1981-09-28; 

-- 정상 실행 및 유효 데이터 검색 완료
SELECT ename, empno FROM emp WHERE HIREDATE = TO_DATE('1981/09/28', 'yyyy/mm/dd');
SELECT ename, empno FROM emp WHERE HIREDATE = TO_DATE('1981/09/28', 'yy/mm/dd');
SELECT ename, empno FROM emp WHERE HIREDATE = TO_DATE('1981/09/28', 'yy-mm-dd');
-- 문법은 정상이나 논리적으로 무의미한 데이터값으로 간주, 검색 데이터는 없음
SELECT ename, empno FROM emp WHERE HIREDATE = TO_DATE('81/09/28', 'yy-mm-dd');



-- 27. 날짜 타입의 범위를 기준으로 검색
-- 범위비교시 연산자 : between~and(포함관계)
SELECT ename, sal FROM emp WHERE sal BETWEEN 3000 AND 5000;

-- 1981-06-09 ~ 1982-01-23 사이에 입사한 직원명, 입사일 검색 
SELECT ename, hiredate FROM emp WHERE HIREDATE 
BETWEEN to_date('1981/06/09', 'yyyy-mm-dd') AND to_date('1982/01/23', 'yyyy-mm-dd');


-- 28. 검색시 포함된 모든 데이터 검색하는 기술
-- like 연산자 사용
-- % : 철자 개수 무관하게 검색 / _ : 철자 개수 의미
SELECT ename, empno FROM emp WHERE  ename LIKE 'S%';
SELECT ename, empno FROM emp WHERE  ename LIKE '_S%';
SELECT ename, empno FROM emp WHERE  ename LIKE '_L%';
SELECT ename, empno FROM emp WHERE  ename LIKE '_L%';

/* 빠른 검색을 위한 로직 처리는 어떻게 할 것인가?
 * 사고 1. 검색 방법론적 기숧
 * 	- 어떤 데이터? 데이터 양? 검색시 단어? 문장으로?
 * 사고 2. 구축
 * 	방법 1) RDBMS 관점으로 SQL 문법으로 처리(LIKE)
 * 	방법 2) 검색엔진이 탑재된 솔루션을 DB처럼 사용(ElasticSearch)
 * 	방법 3) 개발 관점에서 backend단에서 java 코드로 데이터 정제 검색
 * 		- DB로부터 사전에 이미 검색을 완료한 뒤 자바 객체화해서 select 문장 실행 최소화
 * 	방법 4) client 시스템으로 전송 후 클라이언트의 잦은 action별 검색 데이터를
 * 		js가 필터링해서 ui 출력
 * 
 * 
 */

-- 29. 두번째 음절의 단어가 M인 모든 사원명 검색 
SELECT ename FROM emp WHERE  ename LIKE '_M%';

-- 30. 단어가 M을 포함한 모든 사원명 검색 
SELECT ename FROM emp WHERE  ename LIKE '%M%';
