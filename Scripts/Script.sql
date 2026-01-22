--select count(*) as 데이터수
--from read_csv_auto('C:\ce06\00.dataset\wooricard.csv');

select count(*) as 데이터수
from read_csv_auto('C:\ce06\00.dataset\wooricard.csv');

desc wooricard;

select age from wooricard;

select * from wooricard where seq='GP8DQGRYB8B9UXNQEMRN';

select count(DISTINCT(seq)) from wooricard;

/* age 검색
 * 카드 소유 및 소비 관련 데이터
 * 인사이트 도출이 주 목적 - 돈벌려고..
 * 
 * 소비하는 연령대 아이들: 해당 고객 내부의 자식
 * 소비 파악: 결혼 유무, 자녀 유무, 교육비 내역.. 잠정적 고객 유입도 고려
 */
select distinct age from wooricard;
select distinct age from wooricard where age='30';
select distinct age from wooricard order by age asc;

-- 회원 등급: MBR_RK
/* 
21: VVIP
22: VIP
23: 플래티넘
24: 골드
25: 해당없음 
 */
select distinct mbr_rk from wooricard order by mbr_rk asc;

-- vvip 인원수 검색
select count(mbr_rk) as vvip인원수 from wooricard where mbr_rk=21;
 
select count(life_stage) from wooricard group by life_stage;

copy (select * from wooricard) to 'C:\ce06\00.dataset\output-data' 
(format csv, header, partition_by (life_stage));

select count(*) as 데이터수
from read_csv_auto("C:\ce06\00.dataset\output-data\wooricard-lifestage-uni.csv");

select count(age) from 'woori_final_balanced.csv' group by age;

COPY (
    -- 1. 사용자별 '대표 나이' 선정 및 8분기 개근 확인
    WITH UserStats AS (
        SELECT 
            seq,
            -- [핵심 변경] 나이가 변했다면, 그 중 가장 큰 나이(MAX)를 이 사람의 그룹으로 지정
            MAX(age) as rep_age 
        FROM 'wooricard' -- 파일 경로 또는 테이블명 확인
        GROUP BY seq
        HAVING COUNT(DISTINCT bas_yh) = 8 -- 8분기 데이터가 다 있는 사람만 (필요 시 유지)
    ),
    -- 2. 우리가 원하는 나이대(20~65)에 속하는 사람만 필터링
    TargetCandidates AS (
        SELECT seq, rep_age
        FROM UserStats
        WHERE rep_age IN ('20', '25', '30', '35', '40', '45', '50', '55', '60', '65')
    ),
    -- 3. 각 나이 그룹(rep_age)별로 랜덤 순번 매기기
    SampledUsers AS (
        SELECT 
            seq,
            rep_age,
            ROW_NUMBER() OVER (PARTITION BY rep_age ORDER BY RANDOM()) as rn
        FROM TargetCandidates
    ),  
    -- 4. 목표 인원 추출 (그룹당 62,500명 × 8분기 = 500,000건)
    FinalTarget AS (
        SELECT seq
        FROM SampledUsers
        WHERE rn <= 62500 
    )
    -- 5. 최종 데이터 추출
    SELECT * FROM 'wooricard'
    WHERE seq IN (SELECT seq FROM FinalTarget)
)
TO 'C:\ce06\00.dataset\woori_sample.csv' (HEADER, DELIMITER ',');

select count(seq) from 'C:\ce06\00.dataset\woori_sample.csv' 
GROUP BY seq
HAVING count(seq) != 8;

SELECT 
    age, 
    COUNT(*) AS cnt
FROM read_csv('woori_final_balanced.csv', types={'age': 'VARCHAR'}) -- 핵심: age를 문자로 강제 지정
GROUP BY age
ORDER BY age;

select * from wooricard;

select count(*) from 'woori_final_balanced.csv';




WITH ValidUsers AS (
    SELECT seq
    FROM 'wooricard'
    GROUP BY seq
    HAVING COUNT(DISTINCT age) = 1       -- 나이 변동 없음
       AND COUNT(DISTINCT bas_yh) = 8 -- 8분기 개근
)
SELECT 
    w.age, 
    COUNT(DISTINCT w.seq) AS user_count -- 후보자 수
FROM ValidUsers u
JOIN 'wooricard' w ON u.seq = w.seq
WHERE w.age IN ('20', '25', '30', '35', '40', '45', '50', '55', '60', '65')
GROUP BY w.age
ORDER BY w.age;

COPY (
    WITH RankedRows AS (
        SELECT 
            *,
            -- 1. 모든 행에 대해 나이별로 무작위 번호표를 붙임
            ROW_NUMBER() OVER (PARTITION BY age ORDER BY RANDOM()) as rn
        FROM 'wooricard' -- 파일 경로 또는 테이블명 확인하세요
        WHERE age IN ('20', '25', '30', '35', '40', '45', '50', '55', '60', '65')
    )
    -- 2. 번호표가 500,000 이하인 것만 골라냄 (rn 컬럼은 저장 안 함)
    SELECT * EXCLUDE (rn) 
    FROM RankedRows
    WHERE rn <= 500000
)
TO 'C:\ce06\00.dataset\woori_sample_500k.csv' (HEADER, DELIMITER ',');

COPY (
    WITH SortedRows AS (
        SELECT 
            *,
            -- [핵심 원리] 
            -- PARTITION BY age: 데이터를 나이대별(20방, 25방, ... 기타방)로 칸막이를 칩니다.
            -- ROW_NUMBER(): 각 방 안에서만 따로따로 1번부터 번호를 매깁니다.
            ROW_NUMBER() OVER (
                PARTITION BY age 
                ORDER BY bas_yh ASC, seq ASC 
            ) as rn
        FROM 'wooricard' 
        WHERE age IN ('20', '25', '30', '35', '40', '45', '50', '55', '60', '65')
    )
    -- 각 방(나이대)마다 번호표가 500,000번 이하인 사람만 입장
    SELECT * EXCLUDE (rn) 
    FROM SortedRows
    WHERE rn <= 500000
)
TO 'woori_final_balanced.csv' (HEADER, DELIMITER ',');

COPY (
    SELECT 
        -- 1. [핵심] 2023Q1 형식을 날짜(2023-01-01)로 변환하고 이름을 @timestamp로 지정
        MAKE_DATE(
            CAST(SUBSTR("기준시점(분기)" , 1, 4) AS INT),              -- 연도 (앞 4자리)
            (CAST(SUBSTR("기준시점(분기)", 6, 1) AS INT) - 1) * 3 + 1, -- 분기(Q1=1월, Q2=4월...)
            1                                               -- 1일
        ) AS "@timestamp",
                -- 2. 기존 BAS_YH 컬럼은 제외하고 나머지 모든 컬럼 가져오기
        * EXCLUDE ("기준시점(분기)")
        FROM read_csv("C:\ce06\00.dataset\woori_final_balanced.csv", header=true) -- 수정된 파일 읽기
) 
TO 'woori_final_balnaced.csv';

COPY (
    WITH BaseData AS (
        -- 먼저 데이터를 읽어옵니다. (날짜 변환 등이 되어있는 상태면 더 좋습니다)
        SELECT * FROM read_csv('woori_kibana_final.csv', auto_detect=true)
    )    
    SELECT 
        -- 1. 유지할 기준 컬럼들 (고객정보, 날짜 등)
        DID_SEQ, "@timestamp", "고객번호","연령대","성별","회원등급","입회년월", "거주지역_1","소비지역_1",
        -- 2. Unpivot 수행 (가로로 긴 금액 컬럼들을 세로로 돌림)
        category_name, -- 업종명 (새로 생길 컬럼)
        amount         -- 금액 (새로 생길 컬럼)
    FROM BaseData
    UNPIVOT (
        amount FOR category_name IN (
            -- 여기에 금액이 들어있는 컬럼명을 전부 적어주세요.
            -- (팁: DBeaver에서 컬럼명 긁어오면 편합니다)
"가전/가구/주방용품","보험/병원","사무통신/서적/학원","여행/레져/문화","요식업","용역/수리/건축자재","유통","보건위생","의류/신변잡화","자동차/연료/정비","가구","가전제품","건강식품","건물및시설관리","건축/자재","광학제품","농업","레져업소","레져용품","문화/취미","보건/위생","보험","사무/통신기기","서적/문구","수리서비스","숙박업","신변잡화","여행업","연료판매","용역서비스","유통업비영리","유통업영리","음식료품","의료기관","의류","일반/휴게음식","자동차정비/유지","자동차판매","주방용품","직물","학원","회원제형태업소"
        )
    )
    -- 3. (옵션) 금액이 0원인 데이터는 굳이 쌓을 필요 없으니 제거 (용량 절약)
    WHERE amount > 0 
) 
TO 'woori_unpivoted.csv' (HEADER, DELIMITER ',');

COPY (
    WITH RankedData AS (
        SELECT 
            DID_SEQ, 
            category_name, 
            amount,
            -- 1. 사용자별로 시간 순서대로 1~8등 번호를 매깁니다 (분기 순서)
            DENSE_RANK() OVER (PARTITION BY DID_SEQ ORDER BY "@timestamp" ASC) as q_rank
        FROM read_csv('woori_unpivoted.csv', auto_detect=true)
    ),
        CalculatedData AS (
        SELECT 
            DID_SEQ,
            category_name,
            -- 2. 전반기(1~4등) 합계 계산
            SUM(CASE WHEN q_rank <= 4 THEN amount ELSE 0 END) as sum_first_half,
            -- 3. 후반기(5~8등) 합계 계산
            SUM(CASE WHEN q_rank >= 5 THEN amount ELSE 0 END) as sum_second_half
        FROM RankedData
        GROUP BY DID_SEQ, category_name
    )
        SELECT 
        DID_SEQ,
        category_name,
        sum_first_half,
        sum_second_half,
        -- 4. [핵심] 차이(변화량) 계산: (+)면 증가, (-)면 감소
        (sum_second_half - sum_first_half) AS amount_diff
    FROM CalculatedData
) 
TO 'woori_spending_diff.csv' (HEADER, DELIMITER ',');

SELECT 
    -- 1. 전체 데이터에 들어있는 '분기' 종류가 몇 개인지 확인
    COUNT(DISTINCT "@timestamp") as quarter_count,
    -- 2. 실제로 들어있는 분기 이름들을 나열 (예: 2023Q1, 2023Q2...)
    LIST(DISTINCT "@timestamp") as quarter_list,
    -- 3. 순위(Rank)가 최대 몇 등까지 매겨졌는지 확인 (8이 나와야 정상)
    MAX(q_rank) as max_rank
FROM (
    SELECT 
        "@timestamp",
        DENSE_RANK() OVER (PARTITION BY DID_SEQ ORDER BY "@timestamp" ASC) as q_rank
    FROM read_csv('woori_unpivoted.csv', auto_detect=true) -- 사용하신 파일명
 );

COPY (
  WITH p AS (
    SELECT
      SEQ,
      -- 전반 4분기 (23Q3 ~ 24Q2)
      SUM(CASE WHEN LOWER(TRIM(BAS_YH))='2023q3' THEN TOT_USE_AM END) AS q3_23,
      SUM(CASE WHEN LOWER(TRIM(BAS_YH))='2023q4' THEN TOT_USE_AM END) AS q4_23,
      SUM(CASE WHEN LOWER(TRIM(BAS_YH))='2024q1' THEN TOT_USE_AM END) AS q1_24,
      SUM(CASE WHEN LOWER(TRIM(BAS_YH))='2024q2' THEN TOT_USE_AM END) AS q2_24,
      -- 후반 4분기 (24Q3 ~ 25Q2)
      SUM(CASE WHEN LOWER(TRIM(BAS_YH))='2024q3' THEN TOT_USE_AM END) AS q3_24,
      SUM(CASE WHEN LOWER(TRIM(BAS_YH))='2024q4' THEN TOT_USE_AM END) AS q4_24,
      SUM(CASE WHEN LOWER(TRIM(BAS_YH))='2025q1' THEN TOT_USE_AM END) AS q1_25,
      SUM(CASE WHEN LOWER(TRIM(BAS_YH))='2025q2' THEN TOT_USE_AM END) AS q2_25
    FROM wooricard
    GROUP BY SEQ
  ),
  delta_calculation AS (
    SELECT
      SEQ,
      (COALESCE(q3_23,0) + COALESCE(q4_23,0) + COALESCE(q1_24,0) + COALESCE(q2_24,0)) AS first_half_total,
      (COALESCE(q3_24,0) + COALESCE(q4_24,0) + COALESCE(q1_25,0) + COALESCE(q2_25,0)) AS second_half_total
    FROM p
    -- 8분기 데이터가 모두 존재하는 유저만 대상으로 함 (신뢰도 유지)
    WHERE q3_23 IS NOT NULL AND q4_23 IS NOT NULL AND q1_24 IS NOT NULL AND q2_24 IS NOT NULL
      AND q3_24 IS NOT NULL AND q4_24 IS NOT NULL AND q1_25 IS NOT NULL AND q2_25 IS NOT NULL
  )
  SELECT
    SEQ,
    first_half_total,
    second_half_total,
    (second_half_total - first_half_total) AS delta_value,
    CASE
      WHEN (second_half_total - first_half_total) > 0 THEN 'Increase (+)'
      WHEN (second_half_total - first_half_total) < 0 THEN 'Decrease (-)'
      ELSE 'No Change'
    END AS growth_category
  FROM delta_calculation
) TO 'C:/ce06/00.dataset/wooricard-partition-by-lifestage/all_growth_delta.csv' (HEADER, DELIMITER ',');

COPY (
    SELECT 
        -- 1. 분석에 필요한 기준 컬럼들은 그대로 유지
        DID_SEQ, 
        "@timestamp", -- 이미 만들어둔 날짜 컬럼
        AGE,          -- 연령대
        SEX_CD,       -- 성별
        HOUS_SIDO_NM, -- 거주지
        -- 2. Unpivot 결과로 생길 컬럼
        category_name, -- 업종명
        amount         -- 금액
     FROM read_csv('woori_childteen_plus.csv', auto_detect=true) -- 방금 만든 파일
    UNPIVOT (
        amount FOR category_name IN (
            -- 금액 컬럼 리스트 (복사해서 쓰세요)
            CRDSL_USE_AM, CNF_USE_AM, INTERIOR_AM, INSUHOS_AM, 
            OFFEDU_AM, TRVLEC_AM, FSBZ_AM, SVCARC_AM, DIST_AM, 
            PLSANIT_AM, CLOTHGDS_AM, AUTO_AM, FUNITR_AM, APPLNC_AM, 
            HLTHFS_AM, BLDMNG_AM, ARCHIT_AM, OPTIC_AM, AGRICTR_AM, 
            LEISURE_S_AM, LEISURE_P_AM, CULTURE_AM, SANIT_AM, INSU_AM, 
            OFFCOM_AM, BOOK_AM, RPR_AM, HOTEL_AM, GOODS_AM, TRVL_AM, 
            FUEL_AM, SVC_AM, DISTBNP_AM, DISTBP_AM, GROCERY_AM, 
            HOS_AM, CLOTH_AM, RESTRNT_AM, AUTOMNT_AM, AUTOSL_AM, 
            KITWR_AM, FABRIC_AM, ACDM_AM, MBRSHOP_AM
        )
    )
    -- (선택사항) 금액이 0원인 건 제외해서 용량 줄이기
    WHERE amount > 0
) TO 'woori_positive_unpivoted.csv' (HEADER, DELIMITER ',');
