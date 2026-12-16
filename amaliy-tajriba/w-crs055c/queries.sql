-- =====================================================================
-- Отчёт ЦБ w_crs055C: раздел 6a (FX_risk) и 6b (Operation_risk)
-- Платформа: StarRocks (lakehouse)
-- Источники: silver.f_posting (проводки), raw.saldo (остатки)
-- Единицы: sum_eqv / saldo_eqv в тийинах; в отчёте тыс. сум (/ 100000)
-- =====================================================================


-- ---------------------------------------------------------------------
-- 0. Справочники
-- ---------------------------------------------------------------------

-- Календарь: одна строка на каждый день
CREATE TABLE IF NOT EXISTS ref.calendar (
    d DATE NOT NULL COMMENT 'календарный день'
)
DUPLICATE KEY (d)
DISTRIBUTED BY HASH (d);

INSERT INTO ref.calendar
SELECT days_add(DATE '2020-01-01', generate_series) AS d
FROM TABLE(generate_series(0, 4017))
ORDER BY d;

-- Соответствие: балансовый счёт (5 знаков) -> строка отчёта
-- sign: +1 доходы / позиции как есть, -1 расходы и строки с обратным знаком
CREATE TABLE IF NOT EXISTS ref.w_crs055c_acc_map (
    part      VARCHAR(4)  NOT NULL COMMENT 'раздел: 6a / 6b',
    line_code VARCHAR(8)  NOT NULL COMMENT 'код строки: l1, 1i, 2k, KD, KX, BOD, BOX, 10a ...',
    bal       VARCHAR(5)  NOT NULL COMMENT 'балансовый счёт = SUBSTR(acc, 8, 5)',
    sign      INT         NOT NULL COMMENT 'знак: 1 или -1'
)
DUPLICATE KEY (part, line_code, bal)
DISTRIBUTED BY HASH (bal);

-- Пример заполнения; полный список счетов берётся из формул эталона
INSERT INTO ref.w_crs055c_acc_map (part, line_code, bal, sign)
SELECT * FROM (
    SELECT '6a' AS part, 'l1'  AS line_code, '17101' AS bal, -1 AS sign   -- l1 = -17101
    UNION ALL SELECT '6b', 'BOD', '45905', 1                               -- проверено по плану счетов
    UNION ALL SELECT '6b', 'BOD', '45909', 1
    UNION ALL SELECT '6b', 'BOD', '45913', 1
) t
ORDER BY part, line_code, bal;

-- Названия и порядок строк 6b (макет эталона)
CREATE TABLE IF NOT EXISTS ref.w_crs055c_line (
    line_no   INT          NOT NULL COMMENT 'порядок строки в макете',
    line_code VARCHAR(8)   NOT NULL COMMENT 'код строки',
    line_name VARCHAR(200) NOT NULL COMMENT 'наименование'
)
DUPLICATE KEY (line_no)
DISTRIBUTED BY HASH (line_no);

INSERT INTO ref.w_crs055c_line (line_no, line_code, line_name)
SELECT * FROM (
    SELECT  1 AS line_no, '1i'   AS line_code, 'Процентные доходы'                        AS line_name
    UNION ALL SELECT  2, '2k',   'Процентные расходы'
    UNION ALL SELECT  3, 'AFD',  'Активы, приносящие процентный доход'
    UNION ALL SELECT  4, 'DIV',  'Дивидендные доходы'
    UNION ALL SELECT  5, 'KD',   'Комиссионные доходы'
    UNION ALL SELECT  6, 'KX',   'Комиссионные расходы'
    UNION ALL SELECT  7, 'BOD',  'Прочие операционные доходы'
    UNION ALL SELECT  8, 'BOX',  'Прочие операционные расходы'
    UNION ALL SELECT  9, '10a',  'Финансовые операции, группа 10: доходы'
    UNION ALL SELECT 10, '10b',  'Финансовые операции, группа 10: расходы'
    UNION ALL SELECT 11, '11a',  'Финансовые операции, группа 11: доходы'
    UNION ALL SELECT 12, '11b',  'Финансовые операции, группа 11: расходы'
    UNION ALL SELECT 13, 'SFDK', 'Компонент чистых процентов и дивидендов'
    UNION ALL SELECT 14, 'XK',   'Компонент услуг'
    UNION ALL SELECT 15, 'MK',   'Финансовый компонент'
    UNION ALL SELECT 16, 'BI',   'Бизнес-индикатор'
    UNION ALL SELECT 17, 'BIK',  'Компонент бизнес-индикатора'
    UNION ALL SELECT 18, 'OT',   'Операционный риск (12.5 x BIK)'
) t
ORDER BY line_no;

-- Ступени BIK: границы в тыс. сум берутся из нормативного документа
CREATE TABLE IF NOT EXISTS ref.w_crs055c_bik_tier (
    tier_no  INT            NOT NULL COMMENT 'номер ступени',
    lower_th DECIMAL(20, 2) NOT NULL COMMENT 'нижняя граница, тыс. сум',
    upper_th DECIMAL(20, 2)          COMMENT 'верхняя граница, тыс. сум (NULL = без ограничения)',
    rate     DECIMAL(6, 4)  NOT NULL COMMENT 'ставка: 0.12 / 0.15 / 0.18'
)
DUPLICATE KEY (tier_no)
DISTRIBUTED BY HASH (tier_no);


-- ---------------------------------------------------------------------
-- 1. Таблицы отчёта
-- ---------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS report.w_crs055c_oper_risk (
    report_date DATE           NOT NULL COMMENT 'отчётная дата',
    line_no     INT            NOT NULL COMMENT 'порядок строки',
    line_code   VARCHAR(8)     NOT NULL COMMENT 'код строки',
    line_name   VARCHAR(200)            COMMENT 'наименование',
    y3          DECIMAL(24, 2)          COMMENT 'значение за Y-3, тыс. сум',
    y2          DECIMAL(24, 2)          COMMENT 'значение за Y-2, тыс. сум',
    y1          DECIMAL(24, 2)          COMMENT 'значение за Y-1, тыс. сум',
    avg3        DECIMAL(24, 2)          COMMENT 'среднее за 3 года',
    value       DECIMAL(24, 2)          COMMENT 'итоговое значение компонента'
)
DUPLICATE KEY (report_date, line_no)
DISTRIBUTED BY HASH (report_date);

CREATE TABLE IF NOT EXISTS report.w_crs055c_fx_risk (
    report_date DATE           NOT NULL COMMENT 'день',
    l1          DECIMAL(24, 2)          COMMENT '-17101, тыс. сум',
    l2          DECIMAL(24, 2)          COMMENT 'счета валютной позиции, группа 1',
    l3          DECIMAL(24, 2)          COMMENT 'счета валютной позиции, группа 2',
    l4          DECIMAL(24, 2)          COMMENT 'l1 + (l2 - l3)',
    l5          DECIMAL(24, 2)          COMMENT '|l4| x 0.08'
)
DUPLICATE KEY (report_date)
DISTRIBUTED BY HASH (report_date);


-- ---------------------------------------------------------------------
-- 2. 6b Operation_risk: расчёт по формулам (3 полных года: 2023-2025)
-- ---------------------------------------------------------------------

INSERT INTO report.w_crs055c_oper_risk
    (report_date, line_no, line_code, line_name, y3, y2, y1, avg3, value)
WITH
-- Три полных года перед отчётной датой и конец каждого года
years AS (
    SELECT 2023 + g.generate_series AS yr,
           str_to_date(CONCAT(CAST(2023 + g.generate_series AS VARCHAR), '-12-31'), '%Y-%m-%d') AS ye
    FROM TABLE(generate_series(0, 2)) g
),
-- Проводки: только проведённые (state_id = 41); при op_dc = 4 дебет и кредит меняются местами
p AS (
    SELECT
        YEAR(f.oper_day) AS yr,
        CASE WHEN f.op_dc = 4 THEN SUBSTR(f.co_acc, 8, 5) ELSE SUBSTR(f.cl_acc, 8, 5) END AS dt_bal,
        CASE WHEN f.op_dc = 4 THEN SUBSTR(f.cl_acc, 8, 5) ELSE SUBSTR(f.co_acc, 8, 5) END AS ct_bal,
        f.sum_eqv / 100000 AS amount_th                       -- тийины -> тыс. сум
    FROM silver.f_posting f
    WHERE f.state_id = 41
      AND f.oper_day BETWEEN DATE '2023-01-01' AND DATE '2025-12-31'
),
-- Исключаем закрытие года (корреспонденция с 312xx); каждая проводка -> две строки
legs AS (
    SELECT yr, dt_bal AS bal, -amount_th AS amt
    FROM p
    WHERE dt_bal NOT LIKE '312%' AND ct_bal NOT LIKE '312%'
    UNION ALL
    SELECT yr, ct_bal AS bal,  amount_th AS amt
    FROM p
    WHERE dt_bal NOT LIKE '312%' AND ct_bal NOT LIKE '312%'
),
-- Годовые обороты по строкам отчёта
yearly_turn AS (
    SELECT l.yr, m.line_code, SUM(m.sign * l.amt) AS val
    FROM legs l
    JOIN ref.w_crs055c_acc_map m
      ON m.part = '6b' AND m.bal = l.bal
    GROUP BY l.yr, m.line_code
),
-- AFD: остаток на конец года; период действия остатка через LEAD (next_date ненадёжен)
afd_saldo AS (
    SELECT
        SUBSTR(s.acc, 8, 5) AS bal,
        s.oper_day AS valid_from,
        LEAD(s.oper_day) OVER (PARTITION BY s.acc ORDER BY s.oper_day) AS valid_to,
        s.saldo_eqv / 100000 AS saldo_th
    FROM raw.saldo s
    WHERE SUBSTR(s.acc, 8, 5) IN (
        SELECT bal FROM ref.w_crs055c_acc_map WHERE part = '6b' AND line_code = 'AFD'
    )
),
yearly_afd AS (
    SELECT y.yr, 'AFD' AS line_code, SUM(m.sign * a.saldo_th) AS val
    FROM years y
    JOIN afd_saldo a
      ON a.valid_from <= y.ye
     AND (a.valid_to IS NULL OR y.ye < a.valid_to)
    JOIN ref.w_crs055c_acc_map m
      ON m.part = '6b' AND m.line_code = 'AFD' AND m.bal = a.bal
    GROUP BY y.yr
),
yearly AS (
    SELECT yr, line_code, val FROM yearly_turn
    UNION ALL
    SELECT yr, line_code, val FROM yearly_afd
),
-- Пивот по годам: одна строка на год, ноль если оборотов не было
y AS (
    SELECT
        yy.yr,
        COALESCE(SUM(CASE WHEN v.line_code = '1i'  THEN v.val END), 0) AS i1,
        COALESCE(SUM(CASE WHEN v.line_code = '2k'  THEN v.val END), 0) AS k2,
        COALESCE(SUM(CASE WHEN v.line_code = 'AFD' THEN v.val END), 0) AS afd,
        COALESCE(SUM(CASE WHEN v.line_code = 'DIV' THEN v.val END), 0) AS dvd,
        COALESCE(SUM(CASE WHEN v.line_code = 'KD'  THEN v.val END), 0) AS kd,
        COALESCE(SUM(CASE WHEN v.line_code = 'KX'  THEN v.val END), 0) AS kx,
        COALESCE(SUM(CASE WHEN v.line_code = 'BOD' THEN v.val END), 0) AS bod,
        COALESCE(SUM(CASE WHEN v.line_code = 'BOX' THEN v.val END), 0) AS box,
        COALESCE(SUM(CASE WHEN v.line_code = '10a' THEN v.val END), 0) AS a10,
        COALESCE(SUM(CASE WHEN v.line_code = '10b' THEN v.val END), 0) AS b10,
        COALESCE(SUM(CASE WHEN v.line_code = '11a' THEN v.val END), 0) AS a11,
        COALESCE(SUM(CASE WHEN v.line_code = '11b' THEN v.val END), 0) AS b11
    FROM years yy
    LEFT JOIN yearly v ON v.yr = yy.yr
    GROUP BY yy.yr
),
-- Компоненты: средние считаем как SUM / 3 (год без оборотов = 0, а не пропуск)
comp AS (
    SELECT
        LEAST(SUM(ABS(i1 - k2)) / 3, 0.0225 * SUM(afd) / 3) + SUM(dvd) / 3           AS sfdk,
        GREATEST(SUM(kd) / 3, SUM(kx) / 3) + GREATEST(SUM(bod) / 3, SUM(box) / 3)     AS xk,
        SUM(ABS(a10 - b10) + ABS(a11 - b11)) / 3                                      AS mk
    FROM y
),
bi AS (
    SELECT sfdk, xk, mk, sfdk + xk + mk AS bi FROM comp
),
-- BIK по ступеням 12% / 15% / 18%: часть BI внутри ступени x ставка
bik AS (
    SELECT SUM(t.rate * GREATEST(LEAST(b.bi, COALESCE(t.upper_th, b.bi)) - t.lower_th, 0)) AS bik
    FROM bi b
    CROSS JOIN ref.w_crs055c_bik_tier t
),
-- Входные строки: значения по годам и среднее
input_rows AS (
    SELECT
        v.line_code,
        SUM(CASE WHEN v.yr = 2023 THEN v.val ELSE 0 END)     AS y3,
        SUM(CASE WHEN v.yr = 2024 THEN v.val ELSE 0 END)     AS y2,
        SUM(CASE WHEN v.yr = 2025 THEN v.val ELSE 0 END)     AS y1,
        SUM(v.val) / 3                                       AS avg3,
        CAST(NULL AS DECIMAL(24, 2))                         AS value
    FROM yearly v
    GROUP BY v.line_code
),
-- Итоговые компоненты
comp_rows AS (
    SELECT 'SFDK' AS line_code, sfdk AS value FROM bi
    UNION ALL SELECT 'XK', xk FROM bi
    UNION ALL SELECT 'MK', mk FROM bi
    UNION ALL SELECT 'BI', bi FROM bi
    UNION ALL SELECT 'BIK', bik FROM bik
    UNION ALL SELECT 'OT', 12.5 * bik FROM bik
)
SELECT DATE '2026-01-01', l.line_no, l.line_code, l.line_name,
       i.y3, i.y2, i.y1, i.avg3, c.value
FROM ref.w_crs055c_line l
LEFT JOIN input_rows i ON i.line_code = l.line_code
LEFT JOIN comp_rows  c ON c.line_code = l.line_code
ORDER BY l.line_no;


-- ---------------------------------------------------------------------
-- 3. Показатели 6b в макете эталона
-- ---------------------------------------------------------------------

SELECT
    line_no                      AS nn,
    line_name                    AS indicator,
    ROUND(y3, 0)                 AS y_2023,
    ROUND(y2, 0)                 AS y_2024,
    ROUND(y1, 0)                 AS y_2025,
    ROUND(avg3, 0)               AS avg_3y,
    ROUND(value, 0)              AS result
FROM report.w_crs055c_oper_risk
WHERE report_date = DATE '2026-01-01'
ORDER BY line_no;


-- ---------------------------------------------------------------------
-- 4. 6a FX_risk: по дням месяца
-- ---------------------------------------------------------------------

INSERT INTO report.w_crs055c_fx_risk (report_date, l1, l2, l3, l4, l5)
WITH
-- Остатки по счетам 6a; период действия через LEAD (next_date ненадёжен)
s AS (
    SELECT
        SUBSTR(acc, 8, 5) AS bal,
        oper_day AS valid_from,
        LEAD(oper_day) OVER (PARTITION BY acc ORDER BY oper_day) AS valid_to,
        saldo_eqv / 100000 AS saldo_th                         -- тийины -> тыс. сум
    FROM raw.saldo
    WHERE SUBSTR(acc, 8, 5) IN (SELECT bal FROM ref.w_crs055c_acc_map WHERE part = '6a')
),
-- Остаток, действующий в каждый календарный день, по строкам l1..l3
daily AS (
    SELECT
        c.d,
        COALESCE(SUM(CASE WHEN m.line_code = 'l1' THEN m.sign * s.saldo_th END), 0) AS l1,
        COALESCE(SUM(CASE WHEN m.line_code = 'l2' THEN m.sign * s.saldo_th END), 0) AS l2,
        COALESCE(SUM(CASE WHEN m.line_code = 'l3' THEN m.sign * s.saldo_th END), 0) AS l3
    FROM ref.calendar c
    LEFT JOIN s
           ON s.valid_from <= c.d
          AND (s.valid_to IS NULL OR c.d < s.valid_to)
    LEFT JOIN ref.w_crs055c_acc_map m
           ON m.part = '6a' AND m.bal = s.bal
    WHERE c.d BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
    GROUP BY c.d
)
SELECT
    d,
    l1, l2, l3,
    l1 + (l2 - l3)              AS l4,
    ABS(l1 + (l2 - l3)) * 0.08  AS l5
FROM daily
ORDER BY d;
