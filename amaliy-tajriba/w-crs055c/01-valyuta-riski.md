# 01 — 6a. Valyuta riski (FX_risk)

> ⏱️ O'qish: 1,5–2 soat · 📊 Daraja: o'rta · 🧩 SQL: kalendar jadvali, `LEAD`, intervalli `JOIN`, `CASE`, `ABS`

## 🎯 Bu darsdan keyin siz

- [ ] valyuta pozitsiyasi va valyuta riski nima ekanini oddiy so'zlar bilan tushuntirasiz;
- [ ] "har kun uchun qoldiq" hisobini **kalendar jadvali** bilan qurasiz;
- [ ] qoldiq qaysi kungacha amal qilishini `LEAD` bilan aniqlaysiz;
- [ ] nega tayyor `next_date` ustuniga ishonmaslik kerakligini bilasiz;
- [ ] 6a bo'limining 5 qatorini (l1…l5) SQL bilan hisoblaysiz.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Valyuta riski** (FX risk) | Valyuta kursi o'zgarganda bankning yo'qotishi mumkin bo'lgan pul. FX = foreign exchange, chet el valyutasi. | Dollarda qarzingiz bor, dollar qimmatlashdi: qarz so'mda kattalashdi. |
| **Valyuta pozitsiyasi** | Bankdagi valyutadagi aktivlar va majburiyatlar farqi. Farq qanchalik katta bo'lsa, risk shunchalik katta. | Cho'ntagingizda 100 $ bor, 30 $ qarzingiz bor: pozitsiya +70 $. |
| **Ochiq pozitsiya** | Aktiv va majburiyat teng bo'lmagan qism. Kurs o'zgarsa aynan shu qism foyda yoki zarar keltiradi. | Yuqoridagi 70 $: kurs tushsa, shu 70 $ qadrsizlanadi. |
| **Kapital talabi** | Riskni qoplash uchun bank ushlab turishi kerak bo'lgan o'z puli. 6a da pozitsiyaning 8 foizi. | Ehtiyot uchun chetga qo'yilgan pul. |
| **`ABS(x)`** | Sonning **moduli**: ishorasiz qiymati. `ABS(-5) = 5`. | Masofa: oldinga ham, orqaga ham 5 km — 5 km. |
| **Kalendar jadvali** | Har bir kun uchun bitta qator. | Devordagi kalendar. |
| **Amal qilish oralig'i** (validity interval) | Qoldiq qaysi kundan qaysi kungacha to'g'ri. | Narx yorlig'i: yangi yorliq osilguncha eski narx amal qiladi. |
| **`LEAD(ustun)`** | Window funksiya: shu guruhdagi **keyingi** qatorning qiymatini beradi. | Navbatda orqangizdagi odam kim. |
| **`PARTITION BY`** | Window funksiyada guruhlarga ajratish: `LEAD` faqat o'z guruhi ichida qaraydi. | Har bir kassaning o'z navbati. |

---

## 1. 6a nimani hisoblaydi? 💱

6a bo'limi **har bir kun** uchun 5 ta qatordan iborat:

| Qator | Ma'nosi | Formula |
|---|---|---|
| **l1** | Balansdagi valyuta pozitsiyasi: **17101** hisobining so'm ekvivalentidagi qismi, teskari ishora bilan | `l1 = −(17101 qoldig'i)` |
| **l2** | Balansdan tashqari: valyuta bitimlari bo'yicha **olinadigan** valyuta (talab) | 925xx, 927xx ning talab hisoblari yig'indisi |
| **l3** | Balansdan tashqari: valyuta bitimlari bo'yicha **beriladigan** valyuta (majburiyat) | 925xx, 927xx ning majburiyat hisoblari yig'indisi |
| **l4** | Umumiy ochiq pozitsiya | `l4 = l1 + (l2 − l3)` |
| **l5** | Kapital talabi | `l5 = ABS(l4) × 0.08` |

**Misol uchun** (o'ylab topilgan sonlar, ming so'm):

| | Qiymat | Hisob |
|---|---|---|
| l1 | −1 200 | 17101 qoldig'i 1 200, ishora teskari |
| l2 | 5 000 | |
| l3 | 4 300 | |
| l4 | −500 | −1 200 + (5 000 − 4 300) |
| l5 | **40** | `ABS(−500) × 0.08 = 500 × 0.08` |

> [!TIP]
> **Nega `ABS`?** Pozitsiya musbat (valyuta ko'p) yoki manfiy (valyuta kam) bo'lishi mumkin. Ikkalasida ham kurs "noto'g'ri" tomonga yursa zarar bor. Shuning uchun risk ishoraga qaramaydi, faqat **kattalikka** qaraydi.

### Qaysi schotlardan olinadi?

| Qator | Schotlar | Bu nima |
|---|---|---|
| **l1** | **17101**, so'm qismi | Bank valyuta sotib olsa yoki sotsa, valyuta tomoni 17101 ning valyuta hisobida, so'm tomoni esa 17101 ning so'm hisobida turadi. So'm tomoni "bank valyutaga qancha so'm bog'lagan"ini ko'rsatadi. |
| **l2** | **92503, 92705, 92716, 92717, 92728, 92736** | Spot, forvard, svop, opsion, fyuchers bitimlarida bankka **kelishi kerak** bo'lgan valyuta. Hali kelmagan, shuning uchun balansdan tashqarida (9-sinf). |
| **l3** | **92501, 92701, 92709, 92710, 92724, 92732** | Shu bitimlar bo'yicha bank **berishi kerak** bo'lgan valyuta. |
| l4, l5 | — | formula |

**Nega 9-sinf ham kerak?** Bank bugun "bir oydan keyin 1 mln $ sotib olaman" deb forvard tuzsa, balansda hech narsa o'zgarmaydi. Lekin kurs riski **bugundan** bor. Shuning uchun balans (l1) va balansdan tashqari (l2 − l3) pozitsiyalar qo'shiladi. Derivativ turlari haqida: [Derivativlar darsi](../mb-hisobotlari/10-derivativlar.md).

**Nega aynan 17101 ning so'm qismi?** Valyutadagi hamma aktiv va majburiyatni alohida yig'ish shart emas: bank valyutani har konvertatsiya qilganida farq shu schotda yig'iladi. Bitta schot butun balans pozitsiyasini beradi.

### Qatorlar uchun hisoblar qanday tanlandi?

Har bir qatorga qaysi balans hisoblari kirishi etalon Excel'dagi formulalardan olindi: etalonda har bir katak qaysi hisoblar yig'indisidan iboratligi yozilgan. Biz bu bog'lanishni SQL ichiga qattiq yozib qo'ymasdan, alohida **moslik jadvali**ga (`ref.w_crs055c_acc_map`) chiqardik:

| `part` | `line_code` | `bal` (5 xonali hisob) | `sign` |
|---|---|---|---|
| 6a | l1 | 17101 | −1 |
| 6a | l2 | 92503, 92705, 92716, 92717, 92728, 92736 (har biri alohida qator) | 1 |
| 6a | l3 | 92501, 92701, 92709, 92710, 92724, 92732 (har biri alohida qator) | 1 |

> [!NOTE]
> **Nega moslik jadvali?** Hisoblar ro'yxati MB qoidasi o'zgarsa o'zgaradi. SQL'ni o'zgartirmasdan faqat jadvaldagi qatorni almashtirish yetarli bo'ladi. Data engineeringda bu **konfiguratsiyani koddan ajratish** deyiladi.

---

## 2. Muammo: qoldiq har kuni yozilmaydi 📅

6a **har kun** uchun kerak, dam olish kunlari ham. Lekin `raw.saldo` jadvalida qoldiq faqat **o'zgargan** kuni yoziladi:

| acc | oper_day | saldo_eqv |
|---|---|---|
| …17101… | 2026-11-03 | 120 000 000 |
| …17101… | 2026-11-07 | 135 000 000 |
| …17101… | 2026-11-12 | 98 000 000 |

Savol: **2026-11-09** dagi qoldiq qancha? Bu kunda qator yo'q. Javob: 7-noyabrdagi qator **12-noyabrgacha** amal qiladi, demak 135 000 000.

Ya'ni har bir qator "**shu kundan boshlab, keyingi qatorgacha**" degan oraliqni bildiradi:

```mermaid
gantt
    dateFormat YYYY-MM-DD
    axisFormat %d
    title 17101 qoldig'i: har qator qaysi kunlarni qoplaydi
    section Qoldiq
    120 mln :a1, 2026-11-03, 2026-11-07
    135 mln :a2, 2026-11-07, 2026-11-12
    98 mln  :a3, 2026-11-12, 2026-11-16
```

## 3. raw.saldo: qoldiq qaysi kungacha amal qiladi? {#raw-saldo-qoldiq-qaysi-kungacha-amal-qiladi}

Jadvalda `next_date` ("keyingi o'zgarish sanasi") degan tayyor ustun bor. Birinchi fikr: shuni ishlatamiz. Lekin tekshiruvda `next_date` har doim ham **keyingi haqiqiy qatorning `oper_day`'iga** teng emasligi chiqdi: ba'zi qatorlarda u keyingi qatorga mos kelmadi. Natijada ayrim kunlar ikki qatorga tushadi (qoldiq ikki marta qo'shiladi) yoki birortasiga ham tushmaydi (qoldiq yo'qoladi).

> [!WARNING]
> **Saboq:** manba tizim to'ldirgan "hisoblangan" ustunlarga ko'r-ko'rona ishonmang. Agar qiymatni jadvalning o'zidan **qayta hisoblash** mumkin bo'lsa, o'zingiz hisoblang. Bu holda `next_date` o'rniga `LEAD(oper_day)` ishlatildi.

### `LEAD` bilan oraliq

```sql
SELECT
    acc,
    SUBSTR(acc, 8, 5)                                                 AS bal,
    oper_day                                                          AS valid_from,
    -- следующая дата изменения остатка по тому же счёту
    LEAD(oper_day) OVER (PARTITION BY acc ORDER BY oper_day)          AS valid_to,
    saldo_eqv / 100000                                                AS saldo_th
FROM raw.saldo
WHERE SUBSTR(acc, 8, 5) = '17101';
```

Natija (yuqoridagi misol):

| acc | valid_from | valid_to | saldo_th |
|---|---|---|---|
| …17101… | 2026-11-03 | 2026-11-07 | 1 200 |
| …17101… | 2026-11-07 | 2026-11-12 | 1 350 |
| …17101… | 2026-11-12 | `NULL` | 980 |

O'qish qoidasi:

- `PARTITION BY acc` — har bir hisob alohida ko'riladi. Busiz `LEAD` boshqa hisobning sanasini olib qo'yishi mumkin.
- `ORDER BY oper_day` — "keyingi" so'zi sana bo'yicha.
- Oxirgi qatorda `valid_to = NULL`: keyingi o'zgarish hali bo'lmagan, qoldiq **bugungacha** amal qiladi.

Kun `d` uchun to'g'ri qator sharti:

```sql
valid_from <= d AND (valid_to IS NULL OR d < valid_to)
```

> [!IMPORTANT]
> `d < valid_to` — **qat'iy kichik**. Agar `<=` yozsangiz, 7-noyabr ham 1-qatorga, ham 2-qatorga tushadi va qoldiq ikki marta qo'shiladi. Oraliqlar "boshi kiradi, oxiri kirmaydi" qoidasi bilan yoziladi: `[valid_from, valid_to)`.

---

## 4. Kalendar jadvali 🗓️

Kunlik hisobot uchun "barcha kunlar ro'yxati" kerak. Uni bir marta yaratib qo'yamiz:

```sql
CREATE TABLE IF NOT EXISTS ref.calendar (
    d DATE NOT NULL COMMENT 'календарный день'
)
DUPLICATE KEY (d)
DISTRIBUTED BY HASH (d);

-- Заполняем календарь: по одной строке на каждый день с 2020-01-01
INSERT INTO ref.calendar
SELECT days_add(DATE '2020-01-01', generate_series) AS d
FROM TABLE(generate_series(0, 4017))
ORDER BY d;
```

- `generate_series(0, 4017)` — 0 dan 4017 gacha sonlar (StarRocks'da `TABLE(...)` ichida jadval kabi ishlatiladi).
- `days_add(sana, n)` — sanaga `n` kun qo'shadi. 0 → 2020-01-01, 1 → 2020-01-02, …
- `DUPLICATE KEY`, `DISTRIBUTED BY` — StarRocks'ning jadval saqlash sozlamalari. Hozircha "jadval shunday yaratiladi" deb qabul qiling.

Endi kalendar bilan oraliqlarni birlashtiramiz (`JOIN` — SQL bo'limi, 4-dars): har bir kun uchun shu kunda amal qilayotgan qoldiq topiladi.

```sql
WITH s AS (
    SELECT acc, SUBSTR(acc, 8, 5) AS bal, oper_day AS valid_from,
           LEAD(oper_day) OVER (PARTITION BY acc ORDER BY oper_day) AS valid_to,
           saldo_eqv / 100000 AS saldo_th
    FROM raw.saldo
    WHERE SUBSTR(acc, 8, 5) = '17101'
)
SELECT c.d, SUM(s.saldo_th) AS saldo_17101
FROM ref.calendar c
JOIN s
  ON s.valid_from <= c.d
 AND (s.valid_to IS NULL OR c.d < s.valid_to)
WHERE c.d BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
GROUP BY c.d
ORDER BY c.d;
```

Bu "intervalli JOIN": tenglik (`=`) emas, **oraliq sharti** bo'yicha birlashtirish.

---

## 5. Hammasini yig'amiz: 6a qatorlari

Mantiq 4 qadam:

```mermaid
flowchart TD
    A["raw.saldo"] -->|"LEAD: valid_from / valid_to"| B["s: qoldiq oraliqlari"]
    B -->|"+ ref.w_crs055c_acc_map<br/>(qaysi hisob qaysi qatorga)"| C["har kun × har qator"]
    K["ref.calendar"] --> C
    C -->|"CASE bilan ustunlarga"| D["l1, l2, l3"]
    D -->|"formula"| E["l4 = l1 + (l2 − l3)<br/>l5 = ABS(l4) × 0.08"]
```

To'liq `INSERT` [Yakuniy SQL](04-yakuniy-sql.md#3-6a-valyuta-riski-insert) darsida. Asosiy qism:

```sql
-- Строки l1..l3 по дням, затем l4 и l5
SELECT
    d,
    l1, l2, l3,
    l1 + (l2 - l3)              AS l4,
    ABS(l1 + (l2 - l3)) * 0.08  AS l5
FROM (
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
) t;
```

E'tibor bering:

- **`LEFT JOIN`** — qoldig'i yo'q kun ham natijada qoladi (0 bilan). Oddiy `JOIN` bunday kunni tashlab yuboradi va hisobotda "teshik" paydo bo'ladi.
- **`COALESCE(…, 0)`** — `NULL` ni 0 ga almashtiradi. Aks holda `l1 + (l2 − l3)` da bitta `NULL` butun natijani `NULL` qiladi (SQL bo'limi, 1-dars: NULL bilan arifmetika).
- **`m.sign`** — l1 uchun −1: "17101 ning teskari ishorasi" formulasi moslik jadvalida saqlanadi.
- **l4 va l5 ichki so'rovdan keyin** hisoblanadi: avval l1–l3 tayyor bo'lishi kerak.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Kunlik hisobot = **kalendar** + qoldiq oraliqlari | Qoldiq faqat o'zgargan kuni yoziladi |
| Oraliq: `LEAD(oper_day) OVER (PARTITION BY acc ORDER BY oper_day)` | `next_date` ishonchsiz, o'zimiz hisoblaymiz |
| Shart: `valid_from <= d AND (valid_to IS NULL OR d < valid_to)` | Boshi kiradi, oxiri kirmaydi: ikki marta sanash yo'q |
| `LEFT JOIN` + `COALESCE(…, 0)` | Bo'sh kunlar yo'qolmaydi, `NULL` formulani buzmaydi |
| Risk = `ABS(pozitsiya) × 0.08` | Ishora emas, kattalik muhim |
| Hisob ro'yxatlari — moslik jadvalida | Qoida o'zgarsa, SQL o'zgarmaydi |

## ✍️ O'zingizni tekshiring

1. Agar `PARTITION BY acc` ni olib tashlasak, `LEAD` nima qaytaradi va natija qanday buziladi?
2. 2026-11-07 kuni uchun `d <= valid_to` sharti bilan nechta qator tanlanadi?
3. l1 = −300, l2 = 900, l3 = 1 000. l4 va l5 ni hisoblang.

<details markdown="1">
<summary>Javoblar</summary>

1. `LEAD` barcha hisoblarni bitta navbatga qo'yadi: bir hisobning "keyingi sanasi" boshqa hisobning sanasi bo'lib qoladi. Oraliqlar noto'g'ri, ba'zi kunlar yo'qoladi yoki ikki marta sanaladi.
2. Ikkita: 03→07 qatori (07 ≤ 07) va 07→12 qatori. Qoldiq ikki marta qo'shiladi.
3. l4 = −300 + (900 − 1 000) = −400. l5 = ABS(−400) × 0.08 = 32.

</details>

➡️ Keyingi: [02 — 6b. Operatsion risk](02-operatsion-risk.md)
