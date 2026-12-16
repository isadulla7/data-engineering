# 04 — Yakuniy SQL

> ⏱️ O'qish: 1 soat · 📊 Daraja: o'rta · 🧩 SQL: `INSERT … WITH … SELECT … ORDER BY`, ko'p bosqichli CTE

Kun oxirida uchta tayyor SQL qoldi. Bu darsda ular to'liq, har bir bo'lagi qaysi oldingi darsdan kelgani ko'rsatilgan. Hammasi bitta faylda: [`queries.sql`](queries.sql) (u yerda moslik jadvallari va hisobot jadvallarining `CREATE TABLE` lari ham bor).

## 🎯 Bu darsdan keyin siz

- [ ] uzun SQL'ni CTE bosqichlariga bo'lib o'qiysiz;
- [ ] `INSERT … SELECT` ni xavfsiz qayta ishga tushirishni bilasiz;
- [ ] nega har bir `INSERT` ichida `ORDER BY` borligini tushunasiz.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **`INSERT INTO … SELECT`** | `SELECT` natijasini jadvalga yozish | Hisoblangan javobni daftarga ko'chirish |
| **Formula asosidagi hisob** | Natija oldindan tayyor raqamlardan emas, formulalar zanjiridan quriladi: provodka → yillik qator → komponent → BI → BIK → OT | Retsept bo'yicha ovqat: har bosqich oldingisidan foydalanadi |
| **Maket** (layout) | Hisobot ko'rinishi: qatorlar tartibi, nomlari, ustunlari | Blankaning bo'sh shakli |
| **Idempotentlik** | So'rovni necha marta ishga tushirsangiz ham natija bir xil bo'lishi | Lift tugmasini 5 marta bossangiz ham lift bitta keladi |
| **`ROUND(x, 0)`** | Sonni butun songa yaxlitlash | 1 234.6 → 1 235 |

> [!IMPORTANT]
> **Ish qoidalari, ular har bir SQL'da bajarilgan:**
>
> 1. **SQL izohlari rus tilida** — jamoa kelishuvi: hisobotni boshqa hamkasblar ham o'qiydi.
> 2. **Har bir `INSERT` ichida `ORDER BY`** — jadvalga yozilish tartibi har doim bir xil bo'ladi, natijani etalon bilan va oldingi ishga tushirish bilan solishtirish oson.
> 3. **Hisob ro'yxatlari, stavka chegaralari va qator nomlari kodda emas, `ref.*` jadvallarida.**

---

## 1. 6b Operation_risk: formula asosidagi INSERT

Bosqichlar (har biri bitta CTE):

| CTE | Nima qiladi | Qaysi darsdan |
|---|---|---|
| `years` | 3 ta yil va har yilning oxirgi kuni | [02 §3](02-operatsion-risk.md) |
| `p` | Provodkalar: `state_id = 41`, debet/kredit almashishi, tiyin → ming so'm | [Kirish](README.md), [02 §2.1](02-operatsion-risk.md) |
| `legs` | 312xx ni chiqarish, har provodka → 2 qator | [02 §2.2–2.3](02-operatsion-risk.md) |
| `yearly_turn` | Hisob → qator, yil bo'yicha yig'indi | [02 §2.4](02-operatsion-risk.md) |
| `afd_saldo`, `yearly_afd` | AFD qoldig'i yil oxiriga, `LEAD` bilan | [01 §3](01-valyuta-riski.md) |
| `y` | Pivot: bitta yil = bitta qator, bo'sh yil = 0 | [02 §3](02-operatsion-risk.md) |
| `comp`, `bi` | SFDK, XK, MK, BI | [02 §4](02-operatsion-risk.md) |
| `bik` | Pog'onali 12/15/18% | [02 §5](02-operatsion-risk.md) |
| `input_rows`, `comp_rows` | Natijani maket qatorlariga yoyish | — |

```sql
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
```

> [!TIP]
> **Qayta ishga tushirish.** `INSERT` jadvalga **qo'shadi**. Xuddi shu sana uchun ikkinchi marta ishga tushirsangiz, qatorlar ikki marta bo'lib qoladi. Shuning uchun oldin o'sha sanani o'chirish kerak:
>
> ```sql
> -- Перед повторным запуском удаляем данные за ту же отчётную дату
> DELETE FROM report.w_crs055c_oper_risk WHERE report_date = DATE '2026-01-01';
> ```
>
> Bu **idempotentlik**: necha marta ishga tushirsangiz ham natija bir xil. Bu mavzu Airflow bo'limida chuqur o'rganiladi.

## 2. Ko'rsatkichlar etalon maketida

Bu `SELECT` jadvalga hech narsa yozmaydi. U natijani etalon Excel'dagi kabi ko'rinishda chiqaradi: qatorlar tartibi, nomlari, 3 yil ustunlari, o'rtacha va natija. Tekshiruvchi ikki oynani yonma-yon qo'yib, qatorma-qator solishtiradi. Qator raqamlari (`line_no`) bizning maketimizniki, etalonning qator raqamlari bilan bir xil bo'lishi shart emas.

```sql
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
```

## 3. 6a valyuta riski: INSERT

Har bir kun uchun l1…l5. Bo'sh kunlar ham bor (kalendar + `LEFT JOIN`), qoldiq oralig'i `LEAD` bilan.

```sql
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
```

## ✅ Ishga tushirishdan oldingi checklist

- [ ] `ref.w_crs055c_acc_map` to'liq: har qator uchun barcha hisoblar etalon formulalaridan kiritilgan, bitta hisob ikki joyda emas (03-darsdagi `HAVING COUNT(*) > 1` so'rovi bo'sh).
- [ ] `ref.w_crs055c_bik_tier` da 3 ta pog'ona va normativ chegaralar bor.
- [ ] Davr sanalari (`2023-01-01 … 2025-12-31`, hisobot sanasi, 6a oyi) to'g'ri.
- [ ] Shu sana uchun eski qatorlar o'chirilgan (`DELETE`).
- [ ] Natija etalon maketi `SELECT` i bilan chiqarilib, etalon bilan qatorma-qator solishtirilgan.

## 🧠 Butun ish bo'yicha xulosa

| Mavzu | Saboq |
|---|---|
| Ma'lumot | Ustunlarning ma'nosini bilish (`op_dc`, `state_id`, tiyin) SQL'ni bilishdan kam emas |
| Ishonch | Tayyor ustunlarga (`next_date`) va hatto etalonga ko'r-ko'rona ishonmang — tekshiring |
| Tuzilish | Uzun SQL = kichik CTE bosqichlari; konfiguratsiya = alohida jadval |
| Tekshiruv | Oddiy qatordan murakkabga, yil → oy → kun → provodka |
| Hujjat | Topilgan har bir farq tushuntirilishi va yozib qo'yilishi kerak |

➡️ Keyingi: [05 — W_CRS055O, Income: ikki tuzatish](05-income-w-crs055o.md)
