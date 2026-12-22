# 03 — Tekshiruv va topilgan xatolar

> ⏱️ O'qish: 1,5 soat · 📊 Daraja: o'rta · 🧩 SQL: `FULL OUTER JOIN`, `DATE_TRUNC`, farqni toraytirish (drill-down)

SQL yozib, natija chiqdi. Ish shu bilan tugamaydi: **raqam to'g'riligini isbotlash** kerak. Bu darsda kun davomida qanday tekshirilgani va qanday xatolar topilgani — bizning xatolarimiz ham, etalondagi xatolar ham.

## 🎯 Bu darsdan keyin siz

- [ ] natijani etalon bilan qatorma-qator solishtiruvchi SQL yozasiz;
- [ ] farq **ma'lumotda**mi yoki **mantiqda**mi ekanini ajratasiz (iABS va lakehouse);
- [ ] katta farqni yil → oy → kun bo'yicha toraytirib, **bitta kungacha** yetkazasiz;
- [ ] etalonning o'zi xato bo'lishi mumkinligini va buni qanday isbotlashni bilasiz.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Rekonsilyatsiya** (reconciliation, solishtirish) | Ikki manbadagi raqamlarni solishtirib, farqni topish va tushuntirish. | Kassadagi pulni chek lentasi bilan solishtirish. |
| **Drill-down** (toraytirish) | Farqni kattadan kichikka bosqichma-bosqich izlash: yil → oy → kun → provodka. | Uydan yo'qolgan kalitni avval qaysi xonada, keyin qaysi javonda ekanini aniqlash. |
| **`FULL OUTER JOIN`** | Ikki jadvalni birlashtirib, **ikkala** tomondagi juftsiz qatorlarni ham saqlash. | Ikki ro'yxat: faqat birida borlar ham ko'rinadi. |
| **`DATE_TRUNC('month', sana)`** | Sanani oy boshiga "kesish": 2025-03-17 → 2025-03-01. Oylik guruhlash uchun. | |
| **Ikki marta sanash** (double counting) | Bitta summa natijaga ikki marta kirib qolishi. | Bitta chekni ikki marta xarajatga yozish. |
| **Manba tizim** | Ma'lumot paydo bo'ladigan asl tizim. Bizda iABS. | Asl daftar. |

---

## 1. Tekshiruv rejasi 🔍

```mermaid
flowchart TD
    A["Bizning natija<br/>(lakehouse SQL)"] --> C{"Etalon bilan<br/>qatorma-qator"}
    E["Etalon Excel"] --> C
    C -->|"mos"| OK["✅ qator tayyor"]
    C -->|"farq bor"| D{"iABS bilan<br/>solishtirish"}
    D -->|"iABS = lakehouse"| L["Farq mantiqda yoki etalonda:<br/>formula va hisoblar ro'yxatini tekshirish"]
    D -->|"iABS ≠ lakehouse"| R["Farq ma'lumotda:<br/>yil → oy → kun bo'yicha toraytirish"]
```

Qoida: **bir vaqtda bitta qator**. Avval 6b dagi eng oddiy qatorlar (masalan KD, KX), keyin ulardan quriladigan komponentlar (XK), oxirida BI, BIK, OT. Agar oddiy qatorlar mos kelmasa, komponentlarni solishtirishdan foyda yo'q.

## 2. Etalon bilan qatorma-qator 📋

Etalon Excel'dan kerakli qiymatlar vaqtinchalik jadvalga yuklandi: har qator × har yil.

```sql
-- Сравнение с эталоном: строка × год, расхождение и признак совпадения
SELECT
    COALESCE(o.line_code, e.line_code) AS line_code,
    COALESCE(o.yr, e.yr)               AS yr,
    o.val                              AS our_val,
    e.val                              AS etalon_val,
    COALESCE(o.val, 0) - COALESCE(e.val, 0) AS diff,
    CASE WHEN ABS(COALESCE(o.val, 0) - COALESCE(e.val, 0)) < 1 THEN 'OK' ELSE 'FARQ' END AS status
FROM yearly o
FULL OUTER JOIN tmp.etalon_6b e
  ON e.line_code = o.line_code AND e.yr = o.yr
ORDER BY line_code, yr;
```

- **`FULL OUTER JOIN`** — agar biror qator faqat bizda yoki faqat etalonda bo'lsa ham ko'rinsin. `INNER JOIN` bunday qatorlarni yashiradi va siz farqni sezmay qolasiz.
- **`< 1`** — ming so'mda yaxlitlash farqlarini "mos" deb hisoblash uchun chegara.

## 3. iABS va lakehouse: farq qayerda? 🏦

Etalon bilan farq chiqqanda birinchi savol: **ma'lumot** noto'g'rimi yoki **mantiq**? Buni ajratish uchun xuddi shu hisob va davr bo'yicha aylanma manba tizimda (iABS) ham olindi va lakehouse bilan solishtirildi:

| Holat | Xulosa | Keyingi qadam |
|---|---|---|
| iABS = lakehouse ≠ etalon | Ma'lumot to'g'ri ko'chgan. Farq bizning mantiqda yoki etalonda. | Hisoblar ro'yxati va formulani tekshirish |
| iABS ≠ lakehouse | Ma'lumot ko'chirishda (pipeline'da) muammo bor | Farqni toraytirish (pastda) |

> [!TIP]
> Bu ajratish vaqtni tejaydi. Ma'lumot to'g'ri bo'lsa, `WHERE` filtrlarini soatlab "tuzatish" befoyda; muammo hisoblar ro'yxatida. Ma'lumot noto'g'ri bo'lsa, SQL'ni qanchalik to'g'rilasangiz ham raqam mos kelmaydi.

## 4. Kichik farq → bitta kun 🔎

Bir qatorda jamiga nisbatan juda kichik farq chiqdi. Uni katta jadvalda ko'z bilan topib bo'lmaydi, shuning uchun bosqichma-bosqich toraytirildi.

**1-qadam: qaysi yil?** Yuqoridagi solishtirish farq bitta yilda ekanini ko'rsatdi.

**2-qadam: qaysi oy?** Lakehouse va iABS oylik aylanmasi yonma-yon:

```sql
-- Помесячные обороты по счетам строки: ищем месяц с расхождением
SELECT DATE_TRUNC('month', l.oper_day) AS mon, SUM(m.sign * l.amt) AS lakehouse_val
FROM legs_with_date l
JOIN ref.w_crs055c_acc_map m ON m.part = '6b' AND m.bal = l.bal AND m.line_code = 'BOD'
GROUP BY DATE_TRUNC('month', l.oper_day)
ORDER BY mon;
```

Bu yerda `legs_with_date` — [02-darsdagi](02-operatsion-risk.md) `legs` bilan bir xil, faqat yil o'rniga `oper_day` ustuni saqlangan. Xuddi shu oylik yig'indi iABS'dan ham olinib, yonma-yon qo'yildi. Oylardan faqat bittasida farq bor edi.

**3-qadam: qaysi kun?** Xuddi shu so'rov, `DATE_TRUNC('month', …)` o'rniga `oper_day`, faqat o'sha oy uchun. Butun farq **bitta operatsion kunga** to'plangani chiqdi.

**4-qadam: qaysi provodka?** O'sha kunning shu hisoblar bo'yicha barcha provodkalari ikkala tizimdan olinib, qatorma-qator solishtirildi.

```sql
-- Все проводки дня по счетам строки: сверка с iABS построчно
SELECT oper_day, cl_acc, co_acc, op_dc, state_id, sum_eqv / 100000 AS amount_th
FROM silver.f_posting
WHERE oper_day = DATE '2025-01-01'              -- подставить найденный день
  AND (SUBSTR(cl_acc, 8, 5) IN ('45905', '45909', '45913')
    OR SUBSTR(co_acc, 8, 5) IN ('45905', '45909', '45913'))
ORDER BY sum_eqv DESC;
```

> [!NOTE]
> **Saboq:** "katta farq" qo'rqinchli ko'rinadi, lekin u deyarli har doim **bitta joyda** to'plangan bo'ladi. Yil → oy → kun → provodka toraytirish odatda 4–5 ta so'rovda sababni topadi. `GROUP BY` ni bosqichma-bosqich maydalashtirish — data engineerning eng ko'p ishlatadigan tekshiruv usuli.

## 5. Etalondagi ikki marta sanash ⚠️ {#etalondagi-ikki-marta-sanash}

Etalon "to'g'ri javob" deb berilgan edi. Lekin qatorma-qator o'qiganda unda xatolar topildi:

| № | Nima topildi | Ta'siri |
|---|---|---|
| 1 | **45994** hisobi etalonning 8-qatori formulasida **ikki marta** yozilgan | 8-qator qiymati shu hisob summasiga oshib ketgan |
| 2 | Etalonning 8 va 9-qatorlaridagi hisoblar shaklning boshqa bo'limlarida (**6zh**, **7d**) ham hisobga olingan | Bir xil summa hisobotning ikki joyida: umumiy natijada ikki marta |

Buni qanday topish mumkin? Moslik jadvalida bitta hisob bir necha joyda uchrashini oddiy `GROUP BY … HAVING` (SQL bo'limi, 3-dars) ko'rsatadi:

```sql
-- Счета, которые встречаются более одного раза в разных строках/разделах
SELECT bal, COUNT(*) AS cnt, GROUP_CONCAT(CONCAT(part, ':', line_code)) AS where_used
FROM ref.w_crs055c_acc_map
GROUP BY bal
HAVING COUNT(*) > 1
ORDER BY cnt DESC, bal;
```

> [!IMPORTANT]
> **Qaror:** biz etalon xatosini SQL'ga **ko'chirmadik**. Har bir hisob formulaga bir marta kiradi. Etalon bilan qolgan farq aniq tushuntirilgan (qaysi hisob, qaysi qator, qancha) va etalon egasiga yetkaziladi. "Etalon bilan mos kelsin" deb xatoni takrorlash — keyinchalik hech kim topa olmaydigan xatoni yaratish demak.

> [!NOTE]
> **Keyinroq aniqlandi:** 45994 bitta ma'noli hisob emas. U mijoz hisobining oxirgi 3 raqamiga qarab turli qatorlarga bo'linadi (110, 006, boshqalar), va bu 6b dagi 6д / 6е / 6ж bo'linishini tushuntiradi. Batafsil: [05 — W_CRS055O, Income](05-income-w-crs055o.md#3-2-tuzatish-45994-ni-oxirgi-3-raqam-boyicha-bolish).

## 6. Hisoblar rejasi: 45905, 45909, 45913 📚

BOD qatoriga 459xx guruhidagi hisoblar kiradi. Lekin "459 bilan boshlanadi" degan qoida bilan hammasini olib bo'lmaydi: guruh ichida turli ma'nodagi hisoblar bor. **45905**, **45909**, **45913** har biri hisoblar rejasidan alohida tekshirildi: nomi, ma'nosi, qaysi turdagi daromad ekani. Shundan keyingina moslik jadvaliga kiritildi.

> [!TIP]
> `LIKE '459%'` kabi keng niqoblar qulay, lekin xavfli: kelajakda guruhga yangi hisob ochilsa, u hisobotga avtomatik, hech kim bilmasdan kirib qoladi. Hisobotlarda **aniq ro'yxat** afzal.

## 7. XK formulasini o'qish 🧩 {#xk-formulasini-oqish}

Etalonda XK bitta uzun Excel formulasida edi. Qavslar ko'p, `MAX` lar ichma-ich. Xatoga yo'l qo'ymaslik uchun formula avval qog'ozda **daraxt** ko'rinishida yozildi:

```text
XK
└── +
    ├── MAX
    │   ├── o'rt(KD)    komissiya daromadlari, 3 yil
    │   └── o'rt(KX)    komissiya xarajatlari, 3 yil
    └── MAX
        ├── o'rt(BOD)   boshqa operatsion daromadlar, 3 yil
        └── o'rt(BOX)   boshqa operatsion xarajatlar, 3 yil
```

Keyin har bir barg (KD, KX, BOD, BOX) alohida etalon bilan solishtirildi, so'ng ikkita `MAX`, so'ng yig'indi. Shunday qilib xato qayerda ekani darhol ko'rinadi.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Bir vaqtda bitta qator, oddiydan murakkabga | Murakkab natijaning xatosi pastki qatorlardan keladi |
| `FULL OUTER JOIN` bilan solishtirish | Faqat bir tomonda bor qatorlar yashirinmasin |
| Avval iABS ↔ lakehouse | Farq ma'lumotdami yoki mantiqdami — darhol aniq |
| Yil → oy → kun → provodka | Katta farq odatda bitta joyda |
| Etalon ham xato bo'lishi mumkin | Xatoni ko'chirmang, hujjatlashtiring va yetkazing |
| Hisoblarni hisoblar rejasidan tekshiring | Niqob (`LIKE`) bilan ortiqcha hisob kirib qoladi |
| Uzun formulani daraxt qilib yozing | Qavs xatosi ko'rinadi |

➡️ Keyingi: [04 — Yakuniy SQL](04-yakuniy-sql.md)
