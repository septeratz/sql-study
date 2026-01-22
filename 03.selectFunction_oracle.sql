-- 3.selectFunction_oracle.sql
/*
   내장 함수 종류
      1. 단일행 함수 - 입력한 행수(row) 만큼 결과 반환
      2. 집계(다중행, 그룹) 함수 - 입력한 행수와 달리 결과값 하나만 반환 
*/

use fisa;

-- 단일행 함수 : 입력 데이터 수만큼 출력 데이터
/* Mysql Db 자체적인 지원 함수 다수 존재
1. 숫자 함수 MySQL Numeric Functions
2. 문자 함수
3. 날짜 함수 

**/


-- *** [숫자함수] ***
-- 1. 절대값 구하는 함수 : abs()
select 3.5, -3.5, +3.5, abs(-3.5) FROM dual;


-- 2. 반올림 구하는 함수 : round(데이터 [, 반올림자릿수])
-- 반올림자릿수 : 소수점을 기준으로 양수는 소수점 이하 자리수 의미
         -- 음수인 경우 정수자릿수 의미
select 3.5, -3.5, +3.5, abs(-3.5), round(3.5) FROM dual;



-- 3. 지정한 자리수 이하 버리는 함수 : trunc()
-- 반올림 미적용
-- truncate(데이터, 소수자릿수)
-- 자릿수 : +(소수점 이하), -(정수 의미)
-- 참고 : 존재하는 table의 데이터만 삭제시 방법 : delete[복원]/truncate[복원불가]
select 3.5, -3.5, +3.5, abs(-3.5), round(3.5), trunc(2.45563, 2) FROM dual;

  
-- 4. 나누고 난 나머지 값 연산 함수 : mod()
-- 모듈러스 연산자, % 표기로 연산, 오라클에선 mod() 함수명 사용
SELECT mod(10, 3) FROM dual;

-- 5. ? emp table에서 사번(empno)이 홀수인 사원의 이름(ename), 
-- 사번(empno) 검색 
SELECT ename AS "이름", empno AS "사번" FROM emp WHERE mod(empno, 2) = 1;


-- *** [문자함수] ***
/* tip : 영어 대소문자 의미하는 단어들
대문자 : upper
소문자 : lower
철자 : case 
*/
-- oracle db
-- 1. 대문자로 변화시키는 함수
-- upper() : 대문자[uppercase]
-- lower() : 소문자[lowercase]
SELECT job FROM emp;

-- 2. ? manager로 job 칼럼과 뜻이 일치되는 사원의 사원명 검색하기 
-- mysql은 데이터값의 대소문자 구분없이 검색 가능
-- 해결책 1 : binary()  대소문자 구분을 위한 함수
-- 해결책 2 : alter 명령어로 처리
-- * oracle DB의 기본 기질은 대소문자 구분 명확
SELECT job FROM emp WHERE job='manager'; -- 검색 안됨

-- 대소문자 구분
SELECT job FROM emp WHERE job=upper('manager'); -- 검색 성공

-- 3. 문자열 길이 체크함수 : length()
-- 문자열의 길이를 byte 단위로 반환
SELECT length(ename) FROM emp;
select length(dname), dname from dept;
select lengthb(dname), dname from dept;



-- 4. 문자열 일부 추출 함수 : substr()
-- 서브스트링 : 하나의 문자열에서 일부 언어 발췌하는 로직의 표현

-- substr(데이터, 시작위치, 추출할 개수)
-- 시작위치 : 1부터 시작
SELECT dname, substr(dname, 1, 2) FROM dept;


-- 5. ? 년도 구분없이 2월에 입사한 사원(mm = 02)이름, 입사일 검색
-- date 타입에도 substr() 함수 사용 가능
-- 문자열 index 시작 - 1 
select substr(HIREDATE, 0, 9) from emp;
SELECT ename AS "이름", hiredate AS "입사일" FROM emp WHERE substr(HIREDATE, 4, 3)='FEB';

-- 년도만 검색
SELECT hiredate, TO_char(hiredate, 'yy') FROM emp;
SELECT hiredate, TO_char(hiredate, 'yyyy') FROM emp;
-- 월만 검색
SELECT hiredate, TO_char(hiredate, 'mm') FROM emp;
-- 일만 검색
SELECT hiredate, TO_char(hiredate, 'dd') FROM emp;
SELECT hiredate, TO_char(hiredate, 'DD') FROM emp;


SELECT ename AS "이름", hiredate AS "입사일" FROM emp WHERE to_char(hiredate, 'MM')= '02';




--7. 문자열 앞뒤의 잉여 여백 제거 함수 : trim()
/*length(trim(' abc ')) 실행 순서
   ' abc ' 문자열에 디비에 생성
   trim() 호출해서 잉여 여백제거
   trim() 결과값으로 length() 실행 */

SELECT ' abc ', LENGTH('  abc  '), trim(LENGTH('  abc   ')), LENGTH(trim('  abc  ')) FROM dual;



-- *** [날짜 함수] ***
-- 1. ?어제, 오늘, 내일 날짜 검색 
-- 현재 시스템 날짜에 대한 정보 제공 함수
SELECT sysdate FROM duAL;
SELECT sysdate-1 AS "어제", sysdate AS "오늘", sysdate+1 AS "내일" FROM duAL;


-- decode (조건컬럼, 조건, 맞을 경우 값, 조건, 맞을 경우 값, ... , 아무것도 아닐 경우 값)
SELECT deptno, decode(deptno, 10, 'A', 
	'무') FROM emp;

-- job이 ANALYST면 sal 5%  인상, SALESMAN은 10% 인상, 
-- MANAGER는 15% 인상, CLERK면 20% 인상해서 검색
SELECT ename, job, sal, decode(job, 'ANALYST', sal*1.05, 'SALESMAN', sal*1.1,
'MANAGER', sal*1.15, 'CLERK', sal*1.2) FROM emp;


-- MANAGER인 직군은 '갑', ANALYST 직군은 '을', 나머지는 병으로 검색
SELECT ename, job, DECODE(job, 'MAANGER', '갑', 'ANALYST', '을', '병') FROM emp;



-- 2.?emp table에서 근무일수 계산하기, 사번과 근무일수 검색
SELECT empno AS "사번", trunc(sysdate - hiredate, 0) AS "근무일수" FROM emp;

-- 확인 측면에서 간단한 table 생성 후 검증
CREATE TABLE customer(
	id varchar2(20) PRIMARY KEY,
	add_date date
);
SELECT * FROM customer;
INSERT INTO customer VALUES ('fisaman', sysdate);
INSERT INTO customer VALUES ('fisaman2', sysdate-1);
INSERT INTO customer VALUES ('fisaman3', sysdate-2);
COMMIT;
SELECT * FROM customer;
SELECT add_date, sysdate-add_date, trunc(sysdate-add_date), round(sysdate-add_date) FROM customer;
-- 3. ? 교육시작 경과일수
-- 순수 문자열을 날짜 형식으로 변환해서 검색
/* 
	yy/mm/dd 포멧으로 연산시에는 반드시 to_date() 라는 날짜 포멧으로
	변경하는 함수 필수 
	단순 숫자 형식으로 문자 데이터 연산시 정상 연산 
*/
-- 아래 문장들은 전부 오류. date 포맷 자체가 이미 yyyy mm dd 형태
-- SELECT TO_Date(hiredate, 'yyyy/mm/dd') FROM emp;
-- SELECT TO_Date(hiredate, 'yy/mm/dd') FROM emp;
-- SELECT TO_Date(hiredate, 'mm/dd/yy') FROM emp;
-- SELECT TO_Date(hiredate, 'yy-mm-dd') FROM emp;

-- 날짜 형식을 문자열 포맷으로 가공(date -> 문자열)
 SELECT TO_CHar(hiredate, 'YYYY-MM-DD') FROM emp;


-- 4. 문자열 날짜로 변경


-- 5. 특정 일수 및 개월수 더하는 함수 : ADDATE()
-- 10일 이후 검색 


-- 15분 이후


-- 6. ? emp table에서 입사일 이후 3개월 지난 일자 검색



-- 7. 두 날짜 사이의 개월수 검색 : months_between()
-- 오늘(sysdate) 기준으로 2021-09-19

-- 특정 기준일로 오늘은 며칠차?(기준일 포함할 경우 +1)

-- 8. 오늘을 기준으로 100일은?(오늘이 1일로 계산할 경우 기준일 포함)


-- emp 직원들의 입사일 기준으로 5개월 후의 일자는?

-- 9. ?근무 연차(입사하자마자 1년 차로 계산될 경우)


-- 10. 1년 365일중 오늘은 몇일차?


-- 11. 주어진 날짜를 기준으로 해당 달의 가장 마지막 날짜 : last_day()






-- *** [형변환 함수] ***
-- Data type
-- DATETIME : 'YYYY-MM-DD HH:MM:SS'
-- DATE : 'YYYY-MM-DD'
-- TIME : 'HH:MM:SS'
-- CHAR : String
-- SIGNED : Integer(64bit), 부호 사용 가능
-- UNSIGNED : Integer(64bit), 부호 사용 불가
-- BINARY : binary String


-- 1. cast() - 특정 type으로 형변환

-- 숫자를 문자로 변환

-- 문자를 숫자로 변환





-- 2. STR_TO_DATE() : 날짜로 변경 시키는 함수

--  올해 며칠이 지났는지 검색(포멧 yyyy/mm/dd)
-- select sysdate - 20200719; 오류
-- select sysdate - '20200719'; 오류



-- 3. 문자열로 date타입 검색 가능[데이터값 표현이 유연함]
-- 1980년 12월 17일 입사한 직원명 검색


-- 4. to_number(문자열, 변환포멧) : 문자열을 숫자로 변환
-- 어떤 숫자 형식으로 변환가능한지에 대한 명확성 필요한 함수 
-- 1. '20,000'의 데이터에서 '10,000' 산술 연산하기 
-- 힌트 - 9 : 실제 데이터의 유효한 자릿수 숫자 의미(자릿수 채우지 않음)
-- ?



-- *** 조건식 함수 ***
-- decode()-if or switch문과 같은 함수 ***
-- decode(조건칼럼, 조건값1,  출력데이터1,
--			   조건값2,  출력데이터2,
--				...,
--			   default값) from table명;

--1. deptno 에 따른 출력 데이터
-- 10번 부서는 A로 검색/20번 부서는 B로 검색/그외 무로 검색



--2. emp table의 연봉(sal) 인상계산
-- job이 ANALYST 5%인상(sal*1.05), SALESMAN 은 10%(sal*1.1) 인상, 
-- MANAGER는 15%(sal*1.15), CLERK 20%(sal*1.2) 인상
    


--3. 'MANAGER'인 직군은 '갑', 'ANALYST' 직군은 '을', 
-- 나머지는 '병'으로 검색





