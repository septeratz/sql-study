-- 04. selectGroupFunction_oracle.sql
/* 학습내용
 * - 그룹함수
 * - 여러개의 row로 검색시 결과는 단일 값만 검색되게 하는 함수
 * 
 */

SELECT * FROM emp;

-- 모든 직원수 검색
SELECT count(*) FROM emp;

-- 10번 부서에 속한 사람들의 급여(sal) 합
-- sum()
SELECT sum(sal) FROM emp WHERE deptno=10;
SELECT max(sal) FROM emp WHERE deptno=10;
SELECT avg(sal) FROM emp WHERE deptno=10;

-- 10번 부서에 속한 최고 급여의 직원 이름과 급여 검색
SELECT max(sal), empno FROM emp WHERE deptno=10;

-- 모든 직원명과 직원수 검색
-- SQL Error [937] [42000]: ORA-00937: not a single-group group function
SELECT ename, count(*) FROM emp;

-- 부서멸 커미션 받는 직원 수
SELECT comm FROM emp;
SELECT count(comm) FROM emp;
SELECT deptno, comm FROM emp;

SELECT deptno, count(comm) FROM emp; -- error

-- groupby절의 필요성
SELECT deptno, count(comm) FROM emp GROUP BY DEPTNO;

-- deptno 오름차순 정렬 추가
SELECT deptno, count(comm) FROM emp GROUP BY deptno ORDER BY deptno asc;

-- 부서별 평균 급여 검색
SELECT deptno, avg(sal) FROM emp GROUP BY deptno ORDER BY deptno asc;

-- avg() 반올림
SELECT deptno, round(avg(sal)) FROM emp GROUP BY deptno ORDER BY deptno ASC;

-- ✅ 핵심: sql 실행 엔진별 실행 순서는 동일하지 않음
-- 부서별 급여 평균값이 2000이상인 부서의 평균 급여만 검색
-- oracle에선 오류, mysql에선 정상 실행
-- oracle은 from -> group by -> having -> select
-- mysql은 from -> group by -> select -> having
SELECT deptno, round(avg(sal)) AS 평균급여
FROM emp GROUP BY deptno
having 평균급여 >= 2000;

-- 평균급여 문구 꼭 사용해야 하는 상황에서의 솔루션
SELECT * from 
(SELECT deptno, round(avg(sal)) AS 평균급여 
FROM emp GROUP BY DEPTNO) WHERE 평균급여>=2000;
-- mysql에선 에러. SQL Error [1248] [42000]: Every derived table must have its own alias