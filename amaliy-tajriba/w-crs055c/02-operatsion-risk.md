# 02 — 6b. Operatsion risk (Operation_risk)

> ⏱️ O'qish: 2–3 soat · 📊 Daraja: o'rta · 🧩 SQL: `CASE`, `UNION ALL`, `GROUP BY` yil bo'yicha, 3 yillik o'rtacha, `LEAST` / `GREATEST`, pog'onali stavka

## 🎯 Bu darsdan keyin siz

- [ ] operatsion risk va "biznes indikator" nima ekanini tushunasiz;
- [ ] provodkalardan har bir hisob bo'yicha **yillik** daromad/xarajatni to'g'ri olasiz;
- [ ] 3 yillik o'rtachani xavfsiz hisoblaysiz (yo'qolgan yil tuzog'i);
- [ ] SFDK, XK, MK, BI, BIK, OT formulalarini SQL'ga aylantirasiz;
- [ ] pog'onali (12/15/18%) stavkani SQL bilan hisoblaysiz.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Operatsion risk** | Bank ichidagi xato, firibgarlik, tizim nosozligi yoki tashqi hodisa (yong'in, kiberhujum) tufayli yo'qotish xavfi. | Kassir pulni noto'g'ri sanadi, server ishdan chiqdi. |
| **Biznes indikator** (BI) | Bank faoliyati hajmining o'lchovi: bank qancha katta "aylanma" qilsa, operatsion xato ehtimoli shuncha katta. | Do'kon qancha ko'p sotsa, kassada xato shuncha ko'p bo'lishi mumkin. |
| **SFDK** | **S**of **f**oiz va **d**ividend **k**omponenti: kreditlardan olingan foiz minus depozitlarga to'langan foiz, ustiga dividendlar. | Qarz berib olgan foizingiz minus qarz olib to'lagan foizingiz. |
| **XK** | **X**izmatlar **k**omponenti: komissiyalar va boshqa operatsion daromad/xarajatlar. | Pul o'tkazma uchun olingan komissiya. |
| **MK** | **M**oliyaviy **k**omponent: moliyaviy operatsiyalardan (qimmatli qog'oz, valyuta savdosi) foyda/zarar. | Dollarni arzon olib qimmat sotishdan foyda. |
| **BIK** | **B**iznes **i**ndikator **k**omponenti: BI dan pog'onali stavka bilan hisoblangan kapital talabi. | Soliq shkalasi: daromadning har bo'lagi o'z stavkasi bilan. |
| **OT** | Operatsion risk bo'yicha **tavakkalchilik bilan o'lchangan** summa: `12.5 × BIK`. | |
| **AFD** | **F**oiz **d**aromadi keltiruvchi **a**ktivlar: bank foiz oladigan narsalar (kreditlar, obligatsiyalar) qoldig'i. | Ijaraga berilgan uylaringiz soni. |
| **KD / KX** | **K**omissiya **d**aromadlari / **K**omissiya **x**arajatlari | |
| **BOD / BOX** | **B**oshqa **o**peratsion **d**aromadlar / **B**oshqa **o**peratsion **x**arajatlar | |
| **3 yillik o'rtacha** | Oxirgi 3 to'liq yil qiymatlari yig'indisi / 3. Bitta "omadli" yoki "omadsiz" yil natijani buzmasligi uchun. | 3 yillik o'rtacha baho. |
| **`LEAST(a, b)` / `GREATEST(a, b)`** | Bir nechta qiymatdan eng kichigi / eng kattasi. `MIN`/`MAX` ustun bo'yicha (qatorlar orasida), bular esa **bitta qator ichida**. | `LEAST(5, 3) = 3`. |
| **Pog'onali stavka** | Summaning har bir bo'lagiga o'z stavkasi qo'llanadi. | Taksi: birinchi 3 km bir narx, keyingisi boshqa narx. |
| **`UNION ALL`** | Ikki `SELECT` natijasini ustma-ust qo'shish (takrorlarni o'chirmasdan). | Ikki ro'yxatni bitta qog'ozga ketma-ket yozish. |

> [!NOTE]
> Bu formulalar xalqaro **Bazel III** standartidagi operatsion risk uchun "standartlashtirilgan yondashuv"ga asoslangan. Bazel — banklar uchun xalqaro qoidalar to'plami. MB qoidalari uni milliy sharoitga moslaydi.

---

## 1. Formulalar xaritasi 🗺️

```mermaid
flowchart TD
    subgraph "3 yil: Y-3, Y-2, Y-1"
      A["1i foiz daromadlari<br/>2k foiz xarajatlari<br/>AFD, dividendlar"]
      B["KD, KX<br/>BOD, BOX"]
      C["10a, 10b<br/>11a, 11b"]
    end
    A --> S["SFDK = MIN(o'rt ABS(1i − 2k), 2.25% × o'rt AFD) + o'rt dividend"]
    B --> X["XK = MAX(o'rt KD, o'rt KX) + MAX(o'rt BOD, o'rt BOX)"]
    C --> M["MK = o'rt(ABS(10a − 10b) + ABS(11a − 11b))"]
    S --> BI["BI = SFDK + XK + MK"]
    X --> BI
    M --> BI
    BI --> BIK["BIK = 12% / 15% / 18% pog'onalar"]
    BIK --> OT["OT = 12.5 × BIK"]
```

| Belgi | Formula | Izoh |
|---|---|---|
| **SFDK** | `MIN(o'rt ABS(1i − 2k), 0.0225 × o'rt AFD) + o'rt dividend` | Sof foiz daromadi juda katta bo'lsa, aktivlarning 2.25% i bilan **cheklanadi** |
| **XK** | `MAX(o'rt KD, o'rt KX) + MAX(o'rt BOD, o'rt BOX)` | Daromad yoki xarajat — qaysi biri katta bo'lsa shu olinadi |
| **MK** | `o'rt(ABS(10a − 10b) + ABS(11a − 11b))` | Modul **har yil ichida** olinadi, keyin o'rtacha |
| **BI** | `SFDK + XK + MK` | |
| **BIK** | 12% / 15% / 18% pog'onalar | Pastda batafsil |
| **OT** | `12.5 × BIK` | `12.5 = 1 / 0.08`: kapital talabini "aktivlar" o'lchoviga o'giradi |

> [!WARNING]
> **Modul qayerda olinishi muhim.** SFDK da `o'rt |1i − 2k|` — avval har yil uchun `|1i − 2k|`, keyin 3 yil o'rtachasi. "Avval o'rtacha, keyin modul" boshqa son beradi, agar biror yil manfiy bo'lsa. MK da ham xuddi shunday. XK da esa aksincha: avval o'rtacha, keyin `MAX`.
>
> | Yil | 1i − 2k |
> |---|---|
> | Y-3 | 100 |
> | Y-2 | −40 |
> | Y-1 | 60 |
> | o'rt \|…\| (to'g'ri) | (100 + 40 + 60) / 3 = **66.7** |
> | \|o'rt …\| (noto'g'ri) | \|(100 − 40 + 60) / 3\| = **40** |

### XK formulasini o'qish

XK etalonda bitta uzun Excel formulasi edi. Uni o'qishda xato qilish oson: qavslar ichida `MAX` lar qayerda yopilishini kuzatish kerak. To'g'ri o'qilishi:

```text
XK = MAX( o'rt(KD), o'rt(KX) )   +   MAX( o'rt(BOD), o'rt(BOX) )
     └── komissiyalar juftligi ──┘     └── boshqa operatsion juftlik ──┘
```

Ya'ni **ikkita alohida** `MAX` va ularning yig'indisi. "Barcha to'rttasining MAX'i" yoki "daromadlar yig'indisi minus xarajatlar" emas. Biz avval formulani shu ko'rinishda qog'ozga yozib, keyin SQL'ga o'tkazdik. Bu haqda [Tekshiruv](03-tekshiruv.md#xk-formulasini-oqish) darsida ham.

---

## 2. Provodkalardan yillik summalar 🧾

Barcha komponentlar (AFD dan tashqari) **daromad va xarajat hisoblari aylanmasi**dan olinadi. Daromad va xarajatlar `silver.f_posting` da.

### 2.1. Har bir provodkaning debet va kredit tomoni

```sql
SELECT
    YEAR(oper_day) AS yr,
    -- при op_dc = 4 дебет и кредит меняются местами
    CASE WHEN op_dc = 4 THEN SUBSTR(co_acc, 8, 5) ELSE SUBSTR(cl_acc, 8, 5) END AS dt_bal,
    CASE WHEN op_dc = 4 THEN SUBSTR(cl_acc, 8, 5) ELSE SUBSTR(co_acc, 8, 5) END AS ct_bal,
    sum_eqv / 100000 AS amount_th                                  -- тийины -> тыс. сум
FROM silver.f_posting
WHERE state_id = 41                                                -- только проведённые
  AND oper_day BETWEEN DATE '2023-01-01' AND DATE '2025-12-31';    -- три полных года
```

### 2.2. Yilni yopish provodkalarini chiqarish

Yil oxirida har bir daromad hisobi (4xxxx) va xarajat hisobi (5xxxx) 312xx hisobiga yopiladi. Misol: 31-dekabr, "debet 4xxxx, kredit 312xx". Agar buni qoldirsak, daromad hisobi bo'yicha yil yig'indisi **nolga** yaqin bo'lib chiqadi (yil davomidagi kredit aylanma yil oxiridagi debet bilan "yeyiladi").

```sql
  AND dt_bal NOT LIKE '312%'
  AND ct_bal NOT LIKE '312%'
```

`LIKE '312%'` — "312 bilan boshlanadi" (SQL bo'limi, 1-dars).

### 2.3. Debet va kreditni bitta ustunga: `UNION ALL`

Bitta provodka ikki hisobga ta'sir qiladi. Har bir hisob bo'yicha **sof kredit aylanma** (kredit − debet) kerak. Buning uchun har provodkani ikki qatorga "yoyamiz":

```sql
-- Каждая проводка даёт две строки: дебет со знаком минус, кредит со знаком плюс
SELECT yr, dt_bal AS bal, -amount_th AS amt FROM p
UNION ALL
SELECT yr, ct_bal AS bal,  amount_th AS amt FROM p
```

| Provodka | → | bal | amt |
|---|---|---|---|
| Dt 10101, Ct 40100, 500 | | 10101 | −500 |
| | | 40100 | +500 |

Daromad hisobi (4xxxx) uchun natija musbat chiqadi — bu daromad. Xarajat hisobi (5xxxx) uchun manfiy — shuning uchun moslik jadvalida xarajat qatorlari `sign = −1` bilan saqlanadi va musbat songa aylanadi.

### 2.4. Hisob → hisobot qatori

Avval to'liq ro'yxat. "459 qolgani" degani: boshqa qatorga aniq yozilmagan 459xx schotlar.

| Qator | Nima | Schotlar |
|---|---|---|
| **1i** foiz daromadlari | MB dan, investitsiya, banklardan | 402xx, 404xx, 448xx |
| | sotish uchun qog'oz, veksel, aksept foizi | 410xx, 412xx |
| | **kredit foizlari** | 414xx–447xx, 451xx |
| | chegirma va mukofot, boshqa foiz | 450xx, 449xx |
| **2k** foiz xarajatlari | talab qilinadigan, jamg'arma, muddatli depozit | 501xx, 506xx, 511xx, 516xx |
| | MB va banklarga foiz | 521xx |
| | olingan kredit, REPO, bank qog'ozi | 531xx, 541xx, 543xx, 54202–54222, 549xx, 526xx |
| **AFD** (qoldiq, yil oxiri) | MB va banklardagi pul | 103xx, 105xx |
| | qimmatli qog'ozlar, REPO | 107xx, 108xx, 158xx, 159xx, 118xx |
| | kredit, lizing, aksept, faktoring | 111xx, 119xx–157xx, 115xx, 117xx |
| **DIV** | dividendlar | 457xx qismi |
| **KD** | komissiya daromadlari | 452xx, 454xx, 456xx, 457xx / 458xx qismi, 45921, 45924, 45994 qismi, 459 qolgani |
| **KX** | komissiya xarajatlari | 551xx, 553xx, 556xx, 557xx / 558xx, 559xx |
| **BOD** | boshqa operatsion daromad (ijara) | 45909, 45994 qismi |
| **BOX** | boshqa operatsion xarajat | 55902, 55906 |
| **10a / 10b** | savdo portfeli: daromad / xarajat | 406xx, 45405, 456xx / 55306, 556xx |
| **11a / 11b** | bank portfeli: daromad / xarajat | 458xx / 55306, 556xx |

"Qismi" deganda schotning hammasi emas, oxirgi 3 raqami (suffiksi) yoki alohida ro'yxat bo'yicha ajratilgan bo'lagi olinadi: bu usul [Daromad va foiz darsida](../mb-hisobotlari/02-daromad-va-foiz.md) batafsil.

> [!NOTE]
> Ro'yxatda 456xx, 55306, 556xx ikki joyda uchraydi. Etalon formulasi shuni aniq talab qiladi: komissiya va savdo natijasi bir schot guruhidan turli bo'laklar bilan olinadi. Bunday joylar tekshiruvda alohida belgilanadi, chunki bir xil bo'lak ikki marta kirib qolish xavfi bor.

Endi shu ro'yxat bazada qanday saqlanadi.

Qaysi 5 xonali hisob qaysi qatorga (1i, 2k, KD, KX, BOD, BOX, 10a, 10b, 11a, 11b, dividend) kirishi etalon Excel'dagi har bir qatorning formulasidan olindi va `ref.w_crs055c_acc_map` jadvaliga yozildi:

| `part` | `line_code` | `bal` | `sign` | Izoh |
|---|---|---|---|---|
| 6b | `1i` | 41401 va boshqalar | 1 | daromad |
| 6b | `2k` | 50100 va boshqalar | −1 | xarajat |
| 6b | `BOD` | 45909 | 1 | qaysi 459xx kirishi hisoblar rejasidan tekshirildi |
| … | … | … | … | |

```sql
SELECT l.yr, m.line_code, SUM(m.sign * l.amt) AS val
FROM legs l
JOIN ref.w_crs055c_acc_map m
  ON m.part = '6b' AND m.bal = l.bal
GROUP BY l.yr, m.line_code;
```

Natija: har yil × har qator uchun bitta son.

> [!IMPORTANT]
> Bitta hisob **ikki qatorga** kirib qolmasligi kerak (agar qoida aniq shuni talab qilmasa). Etalonda aynan shunday xato topildi: 45994 bitta qatorda ikki marta yozilgan edi. Batafsil: [Tekshiruv](03-tekshiruv.md#etalondagi-ikki-marta-sanash).

---

## 3. 3 yillik o'rtacha: yo'qolgan yil tuzog'i ⚠️

Birinchi fikr: `AVG(val)`. Lekin agar biror yilda bu qator bo'yicha **bitta ham provodka bo'lmasa**, `GROUP BY` natijasida o'sha yil qatori umuman bo'lmaydi va `AVG` 3 ga emas, **2 ga** bo'ladi.

| Yil | KD |
|---|---|
| 2023 | 300 |
| 2024 | *(qator yo'q)* |
| 2025 | 600 |
| `AVG` | 450 ❌ |
| `SUM / 3` | **300** ✅ |

Yechim: yillarni alohida ro'yxat qilib, ularga `LEFT JOIN` qilish **va** o'rtachani aniq `SUM(...) / 3` deb yozish.

```sql
-- Пивот по годам: одна строка на год, ноль если оборотов не было
SELECT
    y.yr,
    COALESCE(SUM(CASE WHEN v.line_code = '1i'  THEN v.val END), 0) AS i1,
    COALESCE(SUM(CASE WHEN v.line_code = '2k'  THEN v.val END), 0) AS k2,
    COALESCE(SUM(CASE WHEN v.line_code = 'DIV' THEN v.val END), 0) AS dvd,
    COALESCE(SUM(CASE WHEN v.line_code = 'KD'  THEN v.val END), 0) AS kd,
    COALESCE(SUM(CASE WHEN v.line_code = 'KX'  THEN v.val END), 0) AS kx,
    COALESCE(SUM(CASE WHEN v.line_code = 'BOD' THEN v.val END), 0) AS bod,
    COALESCE(SUM(CASE WHEN v.line_code = 'BOX' THEN v.val END), 0) AS box,
    COALESCE(SUM(CASE WHEN v.line_code = '10a' THEN v.val END), 0) AS a10,
    COALESCE(SUM(CASE WHEN v.line_code = '10b' THEN v.val END), 0) AS b10,
    COALESCE(SUM(CASE WHEN v.line_code = '11a' THEN v.val END), 0) AS a11,
    COALESCE(SUM(CASE WHEN v.line_code = '11b' THEN v.val END), 0) AS b11
FROM years y
LEFT JOIN yearly v ON v.yr = y.yr
GROUP BY y.yr
```

Bu yerda `CASE` + `SUM` — SQL bo'limi 3-darsdagi **pivot** usuli: qatorlarni ustunlarga aylantirish.

### AFD — qoldiq ko'rsatkichi

AFD aylanma emas, **qoldiq** (yil oxirida bankda qancha foizli aktiv bor). U `raw.saldo` dan har yil oxirgi kuniga olinadi — [01-darsdagi](01-valyuta-riski.md) `LEAD` oralig'i usuli bilan, faqat kalendar o'rniga 3 ta sana (`2023-12-31`, `2024-12-31`, `2025-12-31`).

---

## 4. Komponentlar SQL'da 🧮

```sql
SELECT
    -- SFDK: модуль по каждому году, затем среднее; ограничение 2.25% от среднего AFD
    LEAST(SUM(ABS(i1 - k2)) / 3, 0.0225 * SUM(afd) / 3) + SUM(dvd) / 3  AS sfdk,
    -- XK: сначала средние, затем MAX внутри каждой пары
    GREATEST(SUM(kd) / 3, SUM(kx) / 3) + GREATEST(SUM(bod) / 3, SUM(box) / 3) AS xk,
    -- MK: модули внутри года, затем среднее
    SUM(ABS(a10 - b10) + ABS(a11 - b11)) / 3                             AS mk
FROM y;
```

`SUM(x) / 3` — `AVG` o'rniga, yuqoridagi tuzoq sababli. `years` jadvali har doim 3 qator berishiga ishonch hosil qilganimiz uchun bu xavfsiz.

---

## 5. BIK: pog'onali stavka 🪜

BI uch bo'lakka bo'linadi va har bo'lak o'z stavkasi bilan olinadi:

| Pog'ona | BI bo'lagi | Stavka |
|---|---|---|
| 1 | 0 dan 1-chegaragacha | **12%** |
| 2 | 1-chegaradan 2-chegaragacha | **15%** |
| 3 | 2-chegaradan yuqori | **18%** |

Hozirgi chegaralar:

| BI (so'mda) | BIK formulasi |
|---|---|
| 10 trln gacha | 12% × BI |
| 10 trln dan 300 trln gacha | 1,2 trln + 15% × (BI − 10 trln) |
| 300 trln dan yuqori | 44,7 trln + 18% × (BI − 300 trln) |

Tekshiring: 1,2 trln = 10 trln × 12%; 44,7 trln = 1,2 trln + 290 trln × 15% (43,5 trln). Ya'ni oldindagi son avvalgi pog'onalarning tayyor yig'indisi.

**IYM** (ichki yo'qotish multiplikatori): to'liq formula `OT = 12.5 × BIK × IYM`. Etalon shaklida bu ko'paytuvchi yozilmagan, ya'ni 1 deb olingan. Bankning o'z yo'qotishlari tarixi hisobga olinsa, u 1 dan farq qilishi mumkin.

> [!WARNING]
> **Birlik tuzog'i.** Hisobot ming so'mda, chegaralar esa trillion so'mda aytilgan. 10 trln so'm = 10 000 000 000 **ming so'm** (o'nta nol). Bitta nolni kam yozsangiz, 10 trln o'rniga 1 trln chegara chiqadi va kichik bank ham 15% li pog'onaga tushib qoladi. Etalon Excel formulasidagi nollarni ham sanab ko'ring, ko'r-ko'rona ko'chirmang.

Chegaralar (ming so'mda) normativ hujjatdan olinadi va kodga yozilmaydi — alohida jadvalda turadi:

```sql
-- Ступени BIK: границы в тыс. сум берутся из нормативного документа
CREATE TABLE IF NOT EXISTS ref.w_crs055c_bik_tier (
    tier_no  INT            NOT NULL COMMENT 'номер ступени',
    lower_th DECIMAL(20, 2) NOT NULL COMMENT 'нижняя граница, тыс. сум',
    upper_th DECIMAL(20, 2)          COMMENT 'верхняя граница, тыс. сум (NULL = без ограничения)',
    rate     DECIMAL(6, 4)  NOT NULL COMMENT 'ставка: 0.12 / 0.15 / 0.18'
)
DUPLICATE KEY (tier_no)
DISTRIBUTED BY HASH (tier_no);
```

Har pog'onaga tushadigan bo'lak = `GREATEST(LEAST(BI, upper) − lower, 0)`:

```sql
-- BIK = сумма по ступеням: часть BI внутри ступени × ставка
SELECT SUM(t.rate * GREATEST(LEAST(b.bi, COALESCE(t.upper_th, b.bi)) - t.lower_th, 0)) AS bik
FROM bi b
CROSS JOIN ref.w_crs055c_bik_tier t;
```

**Misol uchun** (o'ylab topilgan chegaralar: 1 000 va 3 000), BI = 4 000:

| Pog'ona | Bo'lak | × stavka | = |
|---|---|---|---|
| 1 | `LEAST(4000, 1000) − 0` = 1 000 | 12% | 120 |
| 2 | `LEAST(4000, 3000) − 1000` = 2 000 | 15% | 300 |
| 3 | `4000 − 3000` = 1 000 | 18% | 180 |
| **BIK** | | | **600** |
| **OT** | `12.5 × 600` | | **7 500** |

> [!WARNING]
> Ko'p uchraydigan xato: butun BI ni **bitta** stavkaga ko'paytirish (BI = 4 000 → 18% × 4 000 = 720). Pog'onali stavkada har bo'lak o'z stavkasi bilan olinadi.

`CROSS JOIN` — har bir qatorni har bir qator bilan juftlash. Bu yerda BI bitta qator, pog'onalar 3 ta: natija 3 qator, keyin `SUM`.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| `op_dc = 4` da debet/kredit almashadi | Aks holda daromad xarajatga aylanadi |
| `state_id = 41` | Faqat o'tkazilgan provodkalar |
| 312xx ni chiqarish | Yilni yopish daromadni "nollaydi" |
| `SUBSTR(acc, 8, 5)` | Balans hisobi kodi |
| `sum_eqv / 100000` | Tiyin → ming so'm |
| `SUM / 3`, `AVG` emas + yillar ro'yxati | Yo'qolgan yil o'rtachani buzmasin |
| Modul: SFDK va MK da **yil ichida**, XK da `MAX` **o'rtachadan keyin** | Formulani so'zma-so'z o'qish |
| BIK — pog'onali, chegaralar jadvalda | Bitta stavka emas |
| `OT = 12.5 × BIK` | 12.5 = 1 / 8% |

## ✍️ O'zingizni tekshiring

1. Yillik `1i − 2k`: 200, −50, 80. o'rt AFD = 4 000. Dividendlar o'rtachasi 10. SFDK = ?
2. o'rt KD = 70, o'rt KX = 90, o'rt BOD = 40, o'rt BOX = 25. XK = ?
3. Nega `AVG` o'rniga `SUM / 3` yozdik, va bu qachon xato beradi?

<details markdown="1">
<summary>Javoblar</summary>

1. o'rt |1i − 2k| = (200 + 50 + 80) / 3 = 110. 2.25% × 4 000 = 90. `MIN(110, 90) = 90`. SFDK = 90 + 10 = **100**.
2. `MAX(70, 90) + MAX(40, 25) = 90 + 40 = ` **130**.
3. Qatori yo'q yil `AVG` da hisobga olinmaydi va 2 ga bo'linadi. `SUM / 3` faqat har doim aniq 3 yil bo'lganda to'g'ri — shuning uchun `years` ro'yxati va `LEFT JOIN` kerak.

</details>

⬅️ [01 — 6a. Valyuta riski](01-valyuta-riski.md) · ➡️ Bozor riski davomi: [6в, 6г, 6д](../mb-hisobotlari/06-bozor-riski.md) · ➡️ Keyingi: [03 — Tekshiruv va topilgan xatolar](03-tekshiruv.md)
