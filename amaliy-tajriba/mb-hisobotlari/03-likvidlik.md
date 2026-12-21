# 03 — Likvidlik bloki: 16.1–16.6 (HQLA, kirim, chiqim, RSF, ASF, LCR, NSFR)

> ⏱️ O'qish: 2 soat · 📊 Daraja: o'rta · 🧩 SQL: qoidalar jadvali bilan `JOIN`, muddat savatlarini oraliq bilan tanlash, `LEAST` bilan cheklov, valyuta bo'yicha alohida hisob, `INSERT OVERWRITE` bilan qayta yuklash

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** MB likvidlik hisobotining oltita jadvali. Beshtasi "xom" summalarni yig'adi, oltinchisi (16.1) ulardan yakuniy ikki me'yorni chiqaradi:

| Jadval | Savol | Natija |
|---|---|---|
| **16.2 HQLA** | Bankda tez pulga aylanadigan qancha aktiv bor? | yuqori likvidli aktivlar |
| **16.3 Kirim** | Keyingi 30 kunda bankka qancha pul qaytadi? | kutilgan kirim |
| **16.4 Chiqim** | Keyingi 30 kunlik "yomon davr"da qancha pul ketishi mumkin? | kutilgan chiqim |
| **16.5 RSF** | Aktivlarni ushlab turish uchun qancha barqaror pul kerak? | zarur barqaror moliyalashtirish |
| **16.6 ASF** | Bankda qancha barqaror pul bor? | mavjud barqaror moliyalashtirish |
| **16.1 Ko'rsatkichlar** | Yetadimi? | **LCR** va **NSFR** |

**Qayerda ishlatiladi:** MB har bir bank uchun LCR va NSFR ning eng past chegarasini belgilaydi (odatda 100%). Me'yordan past bo'lsa bank choralar ko'rishi kerak. Me'yorlar xalqaro Bazel III standartidan olingan.

**Maqsadi:** ikki savolga javob berish. Birinchisi: bankda 30 kunlik qiyin davrda to'lashga yetadigan "tez pul" bormi (LCR)? Ikkinchisi: uzoq muddatli aktivlar barqaror manbadan moliyalashtirilganmi (NSFR)?

**Data engineer uchun eng muhim g'oya:** bu oltita jadvalning hech biri bank bazasidan noldan qurilmaydi. Ular **tayyor 17- va 18-jadvaldan** qoidalar bilan olinadi. Ish SQL yozishdan ko'ra **qoidani to'g'ri ko'chirish** va **to'g'ri tartibda yuklash**ga o'xshaydi.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Likvidlik** | Majburiyatni o'z vaqtida to'lash uchun qo'lda tez pulga aylanadigan aktiv borligi. | Uyingiz bor, lekin ertaga to'lov uchun naqd pul yo'q: likvidlik muammosi. |
| **17-jadval (aktivlar muddati)** | Bank aktivlari (berilgan kreditlar, qo'yilgan pullar, qog'ozlar) qaytish muddati bo'yicha savatlarga bo'lingan. | "Kimdan qachon qancha pul qaytadi" ro'yxati. |
| **18-jadval (majburiyatlar muddati)** | Bank majburiyatlari (depozitlar, olingan kreditlar) to'lash muddati bo'yicha savatlarga bo'lingan. | "Kimga qachon qancha to'layman" ro'yxati. |
| **Muddat savati** | Muddat oralig'i: muddatsiz, 1-7 kun, 8-30 kun, 31-90 kun ... 10 yildan ko'p. | Oylik xarajatlarni "shu hafta / shu oy / keyinroq" deb ajratish. |
| **HQLA** | Tez va arzonga pulga aylanadigan aktivlar. 3 darajaga bo'linadi: 1 (100%), 2A (85%), 2B (50%). | Hamyon (1-daraja), oltin uzuk (2-daraja), uy esa umuman emas. |
| **Kirim / chiqim** | 30 kunlik stressda kirishi / ketishi kutilgan pul. | Bir oyda kutilgan maosh va bir oyda to'lanadigan hisoblar. |
| **Koeffitsient** | Summaning qancha foizi hisobga olinadi. | Mijozlarning 5% omonatini olib ketadi, deb taxmin qilish. |
| **LCR** | HQLA ÷ sof chiqim × 100. | Bir oylik xarajatga yetadigan jamg'arma bormi? |
| **ASF / RSF** | Mavjud / zarur barqaror moliyalashtirish. | Uzoq muddatli ipoteka (RSF) uzoq muddatli maosh (ASF) bilan yopilyaptimi? |
| **NSFR** | ASF ÷ RSF × 100. | |
| **Balansdan tashqari** | Hali pul harakati bo'lmagan, lekin bo'lishi mumkin bo'lgan majburiyat: berilgan kafolat, ochilgan kredit liniyasi. | Do'stingizga kafil bo'ldingiz: hali to'lamadingiz, lekin to'lashingiz mumkin. |
| **Etalon** | Oldin qo'lda (Excel) tayyorlangan, to'g'ri deb qabul qilingan hisobot. Natija shu bilan solishtiriladi. | Javoblar kitobi. |

---

## 1. Nima qayerdan keladi: butun xarita

```mermaid
flowchart TD
    subgraph SRC["Manbalar"]
        A17["17-jadval<br/>aktivlar muddati"]
        M18["18-jadval<br/>majburiyatlar muddati"]
        SAL["Kunlik qoldiqlar<br/>(hisob raqami bo'yicha)"]
    end
    A17 --> H["16.2 HQLA"]
    A17 --> I["16.3 Kirim"]
    SAL -->|"199xx hisoblar"| I
    M18 --> O["16.4 Chiqim"]
    SAL -->|"balansdan tashqari 9xxxx"| O
    A17 --> R["16.5 RSF"]
    SAL -->|"199xx + 9xxxx"| R
    M18 --> F["16.6 ASF"]
    SAL -->|"kapital: 3, 4, 5-sinf"| F
    H --> L["16.1 LCR, NSFR"]
    I --> L
    O --> L
    R --> L
    F --> L
    SAL -->|"jami aktivlar: 1-sinf"| L
```

Qisqacha qoida:

| Jadval | Asosiy manba | Kunlik qoldiqdan qo'shimcha |
|---|---|---|
| 16.2 HQLA | 17-jadval | — |
| 16.3 Kirim | 17-jadval | 17 da alohida qator bo'lmagan oraliq hisoblar (199xx) |
| 16.4 Chiqim | 18-jadval | balansdan tashqari kafolat va kredit liniyalari (9xxxx) |
| 16.5 RSF | 17-jadval | 199xx va balansdan tashqari 9xxxx |
| 16.6 ASF | 18-jadval | bank kapitali (3, 4, 5-sinf hisoblari) |
| 16.1 | 16.2–16.6 ning jami qatorlari | jami aktivlar (1-sinf hisoblari) |

**Nega kunlik qoldiqdan olinadi?** Etalon Excel da bu qismlar 17- yoki 18-jadvaldagi alohida, "yordamchi" qatorlardan olingan edi. Lakehouse dagi 17-jadvalga bunday qatorlar qo'shilmadi: 17-jadval boshqa jamoaning hisoboti va **o'zgartirilmaydi**, deb qaror qilindi. Shuning uchun yetishmagan bo'laklar to'g'ridan-to'g'ri hisob qoldiqlaridan o'qiladi.

> [!TIP]
> **Saboq:** boshqa jamoaning tayyor jadvaliga "menga kerak" deb qator qo'shmang. U jadval o'z hisobotiga xizmat qiladi va uning egasi bor. Kerakli bo'lakni o'z SQL ingizda manbadan oling va hujjatda "bu bo'lak qayerdan" deb yozib qo'ying.

### Yuklash tartibi

```mermaid
flowchart LR
    S1["17, 18"] --> S2["16.2"] --> S3["16.3"] --> S4["16.4"] --> S5["16.5"] --> S6["16.6"] --> S7["16.1"]
```

16.2–16.6 bir-biriga bog'liq emas, ularni parallel ham yuklash mumkin. Lekin 16.1 hammasidan keyin. Bu kichik **DAG** (yo'nalishli, aylanasiz graf): orkestratorlar (Airflow va boshqalar) aynan shunday bog'liqliklarni boshqaradi.

---

## 2. Umumiy usul: qoidalar jadvali

Oltita jadvalning beshtasi bir xil qolipda quriladi:

> **natija qatori = Σ (manba qatori × qaysi savatlar) × koeffitsient**

Shuning uchun har bir qoidani SQL ichida `CASE` bilan yozish o'rniga, qoidalar **ma'lumot** sifatida alohida jadvalga yoziladi:

| natija qatori | manba | manba qatori | savat_dan | savat_gacha | koeffitsient |
|---|---|---|---|---|---|
| 1 | 18 | 1.1.1 | 0 | 10 | 5 |
| 7 | 18 | 1.2.2 | 0 | 2 | 40 |
| 12 | 17 | 11.4 | 1 | 2 | 50 |

Savatlar raqamlangan:

| № | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Savat | muddatsiz | 1-7 kun | 8-30 kun | 31-90 | 91-180 | 181-365 | 1-2 yil | 2-3 yil | 3-5 yil | 5-10 yil | 10+ yil |

Shunda "qaysi ustunlar olinadi" degan har qanday qoida bitta oraliq bo'ladi:

| Etalondagi so'z | Oraliq | Ma'nosi |
|---|---|---|
| **Jami** (Excel da Y ustun) | 0–10 | hammasi |
| **30 kungacha** (C+E+G) | 0–2 | muddatsiz + 1-7 + 8-30 |
| **1-30 kun** (E+G) | 1–2 | faqat 30 kunda muddati keladigan qism |
| **1 yilgacha** | 0–5 | |
| **1 yildan ko'p** | 6–10 | |

```mermaid
flowchart LR
    Q["Qoidalar jadvali<br/>(qator, manba, savat oralig'i, koef)"] --> J{JOIN}
    M["17 / 18-jadval<br/>(qator × 11 savat)"] --> J
    J --> S["Σ savatlar oralig'ida<br/>× koeffitsient"]
    S --> R["16.x qatori"]
```

**Foydasi:** etalon koeffitsienti o'zgarsa, SQL emas, bitta qator ma'lumot o'zgaradi. Qoidalar jadvalini Excel dagi formulalar bilan bir qarashda solishtirish mumkin.

> [!WARNING]
> Etalon Excel formulalarida xato bo'lishi mumkin. Bu ishda ikkita topildi: bir qatorda chet el valyutasi ustunidan "muddatsiz" savati tushib qolgan, boshqasi esa nomiga mos kelmaydigan qatorga ishora qilgan. Ikkalasida ham koeffitsient 0 yoki summa 0 edi, natijaga ta'siri yo'q. Lekin qoidani **nomi va mantiqiga qarab** yozing, formulani ko'r-ko'rona ko'chirmang, topilgan xatoni esa hujjatga yozing.

---

## 3. Har bir jadvalning mantig'i

Quyidagi sonlar va qator raqamlari o'quv uchun soddalashtirilgan.

### 3.1. 16.2 HQLA: darajalar va cheklovlar

| Daraja | Nima kiradi (17-jadval qatorlari) | Koeffitsient |
|---|---|---|
| **1** | naqd pul; MB dagi hisob (majburiy zaxira **ayirib**); davlat qog'ozlari; MB qog'ozlari | 100% |
| **2A** | ishonchli xalqaro tashkilot va boshqa davlat qog'ozlari | 85% |
| **2B** | korporativ obligatsiyalar va boshqalar | 50% |

**Cheklovlar** (bank HQLA ni "sifatsiz" aktiv bilan to'ldirib qo'ymasligi uchun):

- 2B daraja jami HQLA ning **15%** idan oshmaydi;
- 2A + 2B birga jami HQLA ning **40%** idan oshmaydi.

Bu foiz "jami" ga nisbatan, jami esa o'zi cheklovga bog'liq. Shuning uchun formula 1-daraja orqali yoziladi:

- 2A + 2B ≤ 40% × jami  ⇔  2A + 2B ≤ (40/60) × 1-daraja
- 2B ≤ 15% × jami  ⇔  2B ≤ (15/85) × (1-daraja + 2A)

O'ylab topilgan misol: 1-daraja = 300, 2A = 200 × 0.85 = 170, 2B = 100 × 0.5 = 50.

| Qadam | Hisob | Natija |
|---|---|---|
| 2A + 2B chegarasi | 300 × 40/60 = 200 | 170 + 50 = 220 > 200, kesiladi |
| 2B chegarasi | (300 + 170) × 15/85 ≈ 83 | 50 < 83, kesilmaydi |
| Kesilgandan keyin | 2B = 50, 2A = 200 − 50 = 150 | |
| **Jami HQLA** | 300 + 150 + 50 | **500** |

**Muhim:** cheklov **har bir ustunga alohida** qo'llanadi: jami, milliy valyuta, chet el valyutasi. "Milliy = jami − chet el" deb hisoblash noto'g'ri bo'ladi, chunki cheklovlar chiziqli emas.

### 3.2. 16.3 Kirim: faqat 30 kunda qaytadigan pul

| Qatorlar | Nima | Qaysi savatlar | Koeffitsient |
|---|---|---|---|
| boshqa banklardagi pullar | qaytadigan qism | 30 kungacha | 100% |
| mijozlarga kreditlar | 30 kunda to'lanadigan qism | **1-30 kun** (muddatsiz emas) | 50% |
| moliya tashkilotlariga kreditlar | | 1-30 kun | 100% |
| qog'ozlar | 30 kunda so'ndiriladigan | 1-30 kun | 15% / 50% |
| qolganlari (muddati o'tgan, muammoli) | | — | **0%** |

**Nega kredit uchun 50%?** Bank yaxshi mijozga keyin ham kredit berishda davom etadi, shuning uchun qaytgan pulning yarmi yana kreditga ketadi, deb taxmin qilinadi.

**Kunlik qoldiqdan:** 17-jadvaldagi "boshqa aktivlar" qatori ichidagi oraliq hisoblar (199xx) etalonda alohida bo'laklarga ajratilgan. Ular hisob raqami maskasi bo'yicha to'g'ridan-to'g'ri qoldiqdan olinadi.

### 3.3. 16.4 Chiqim: muddatsiz → jami, muddatli → 30 kungacha

| Qator turi | Qaysi savatlar | Koeffitsient (misol) |
|---|---|---|
| aholi depoziti, kafolatlangan | **jami** | 5% |
| aholi depoziti, kafolatlanmagan | **jami** | 10% |
| korxona depoziti | **30 kungacha** | 40% |
| olingan kreditlar, bank qog'ozlari | 30 kungacha | 100% |
| balansdan tashqari: kafolatlar, kredit liniyalari | qoldiq | 5% |

**Ikki xil ustun nega?** Muddatsiz pul (joriy hisob) har qanday kuni ketishi mumkin, shuning uchun **jami** olinadi. Muddatli pul uchun faqat 30 kun ichida muddati tugaydigan qismi.

**Balansdan tashqari** majburiyatlar 9xxxx hisoblarda. Qoldiq ishorasi bu yerda hisob turiga bog'liq, shuning uchun **modul** (`ABS`) olinadi.

**NULL va 0: "bilmayman" va "yo'q" bir xil emas.** Ishning birinchi bosqichida balansdan tashqari qatorlar uchun manba hali tayyor emas edi. Ularga 0 emas, **NULL** yozildi: 0 "bunday majburiyat yo'q" degani bo'lardi, jami chiqim kam, LCR esa yaxshiroq ko'rinardi. Keyin bu qatorlar kunlik qoldiqdan to'ldirildi va NULL lar yo'qoldi.

> [!WARNING]
> **Saboq:** "ma'lumot yo'q" ni hech qachon 0 bilan yashirmang. 0 hisobotni chiroyli qiladi, lekin noto'g'ri qaror qabul qildiradi. `SUM` NULL larni tashlab yuborishini ham unutmang: jami qator baribir son chiqadi, shuning uchun bu hujjatda alohida yoziladi.

### 3.4. 16.5 RSF: qancha barqaror pul kerak

Har bir aktiv qancha uzoq bankda "qotib qolsa", shuncha ko'p barqaror pul talab qiladi:

| Aktiv | Savatlar | Koeffitsient |
|---|---|---|
| naqd pul, MB dagi hisob | jami | 0% |
| 1-daraja HQLA qog'ozlari | jami | 5% |
| banklarga 6 oygacha qo'yilgan pul | 0–4 | 10–15% |
| mijozlarga 1 yilgacha kreditlar | 0–5 | 50% |
| mijozlarga 1 yildan ko'p kreditlar | 6–10 | 65–85% |
| muddati o'tgan, asosiy vositalar, boshqa aktivlar | jami | 100% |
| balansdan tashqari majburiyatlar | qoldiq | 5% |

### 3.5. 16.6 ASF: bankda qancha barqaror pul bor

Teskari mantiq: majburiyat qancha uzoq bankda qolsa, shuncha barqaror.

| Manba | Savatlar | Koeffitsient |
|---|---|---|
| **kapital** (3, 4, 5-sinf hisoblar qoldig'i) | — | 100% |
| 1 yildan ko'p muddatli majburiyatlar | 6–10 | 100% |
| aholining barqaror depoziti, 1 yilgacha | 0–5 | 95% |
| aholining kam barqaror depoziti | 0–5 | 90% |
| korxona depozitlari, 1 yilgacha | 0–5 | 50% |
| banklar puli 1 yilgacha, soliq va boshqa majburiyatlar | 0–5 | 0% |

**Kapital qayerdan?** 18-jadvalda kapital yo'q (u majburiyat emas). Etalonda u balans jadvalining "jami kapital" qatoridan olingan. Bizda xuddi shu son 3, 4, 5-sinf hisoblar qoldig'i yig'indisi sifatida kunlik qoldiqdan chiqadi va balansdagi qator bilan tekshiriladi.

### 3.6. 16.1: yakuniy ko'rsatkichlar

| Ko'rsatkich | Formula |
|---|---|
| HQLA / jami aktivlar | HQLA × 100 / jami aktivlar |
| Hisobga olinadigan kirim | **min(kirim, 0.75 × chiqim)** |
| Sof chiqim | chiqim − hisobga olinadigan kirim |
| **LCR** | HQLA × 100 / sof chiqim |
| **NSFR** | ASF × 100 / RSF |

**Nega kirim 75% bilan cheklangan?** Kutilgan kirim stressda kelmasligi mumkin. Shuning uchun kamida chiqimning chorak qismini HQLA bilan qoplash shart.

**Valyuta bo'yicha alohida.** Sof chiqim jami, milliy va chet el valyutasi uchun **alohida** hisoblanadi, har birida o'z `min()` i bilan. Chet el valyutasida kirim ko'p, milliyda kam bo'lishi mumkin: aralashtirsangiz, cheklov boshqa joyda ishlaydi.

O'ylab topilgan misol:

| | Jami | Milliy | Chet el |
|---|---|---|---|
| Chiqim | 400 | 300 | 100 |
| Kirim | 350 | 200 | 150 |
| 0.75 × chiqim | 300 | 225 | 75 |
| Hisobga olinadi | 300 | 200 | 75 |
| Sof chiqim | **100** | **100** | **25** |

E'tibor bering: milliy + chet el sof chiqimi (125) jami sof chiqimga (100) teng emas. Bu xato emas, cheklov shunday ishlaydi.

---

## 4. SQL: soddalashtirilgan ko'rinish

Jadval nomlari o'quv uchun soddalashtirilgan. Summalar ming so'mda. Har bir manba qatorida 11 ta savat va har birining chet el valyutasidagi qismi (`_fx`) bor.

### 4.1. Savatlarni "uzun" ko'rinishga aylantirish

Qoidalar oraliq bilan yozilgani uchun, avval 11 ustun 11 qatorga aylantiriladi (**unpivot**). Shunda "savat 0 dan 2 gacha" oddiy `BETWEEN` bo'ladi.

```sql
WITH
-- 18-jadvalni (qator, savat, summa) ko'rinishiga aylantiramiz
majburiyat_uzun AS (
    SELECT report_date, line_no, 0 AS savat, no_term AS summa, no_term_fx AS summa_fx FROM report.majburiyat_18
    UNION ALL
    SELECT report_date, line_no, 1, days_1_7,  days_1_7_fx  FROM report.majburiyat_18
    UNION ALL
    SELECT report_date, line_no, 2, days_8_30, days_8_30_fx FROM report.majburiyat_18
    -- ... 3 dan 10 gacha xuddi shunday
)
SELECT * FROM majburiyat_uzun;
```

### 4.2. Qoidalar jadvali va JOIN (16.4 misolida)

```sql
WITH
-- qoidalar: natija qatori, manba qatori, savat oralig'i, koeffitsient (%)
qoidalar AS (
    SELECT * FROM (VALUES
        (1, '1.1.1', 0, 10,   5),   -- kafolatlangan aholi depoziti: jami
        (2, '1.1.2', 0, 10,  10),   -- kafolatlanmagan: jami
        (7, '1.2.2', 0,  2,  40),   -- korxona depoziti: 30 kungacha
        (9, '4',     0,  2, 100)    -- olingan kreditlar: 30 kungacha
    ) AS t(qator, manba_qator, savat_dan, savat_gacha, koef)
),
-- har bir natija qatori uchun manba summasi
yigindi AS (
    SELECT m.report_date, q.qator, q.koef,
           SUM(m.summa)    AS jami,
           SUM(m.summa_fx) AS chet_el
    FROM qoidalar q
    JOIN majburiyat_uzun m
      ON m.line_no = q.manba_qator
     AND m.savat BETWEEN q.savat_dan AND q.savat_gacha
    GROUP BY m.report_date, q.qator, q.koef
)
-- har bir ustun alohida yaxlitlanadi
SELECT report_date, qator, koef,
       ROUND(jami * koef / 100)              AS total_amount,
       ROUND((jami - chet_el) * koef / 100)  AS local_amount,
       ROUND(chet_el * koef / 100)           AS foreign_amount
FROM yigindi
ORDER BY report_date, qator;
```

16.3, 16.5, 16.6 xuddi shu qolip: faqat manba (`aktiv_uzun` yoki `majburiyat_uzun`) va qoidalar ro'yxati boshqa.

### 4.3. Kunlik qoldiqdan bo'lak olish

```sql
WITH
-- balansdan tashqari majburiyatlar: 9xxxx hisoblar, modul bilan
balansdan_tashqari AS (
    SELECT report_date,
           SUM(ABS(qoldiq)) / 100000 AS jami,      -- tiyindan ming so'mga
           SUM(CASE WHEN valyuta <> '000' THEN ABS(qoldiq) ELSE 0 END) / 100000 AS chet_el
    FROM silver.kunlik_qoldiq
    WHERE hisob LIKE '909%'
      AND hisob NOT IN ('90963', '90993')           -- alohida qatorga ketadi
    GROUP BY report_date
)
SELECT * FROM balansdan_tashqari ORDER BY report_date;
```

Ikki tuzoq:

- **Birlik:** qoldiq bazada tiyinda, hisobot esa ming so'mda (÷ 100 000).
- **Ishora:** aktiv qoldig'i bazada manfiy saqlanadi (aktivlar uchun `−qoldiq`), balansdan tashqari uchun `ABS`, kapital va majburiyatlar uchun esa o'zi.

### 4.4. HQLA cheklovi

```sql
WITH
-- darajalar bo'yicha yig'indi (koeffitsient qo'llangan)
darajalar AS (
    SELECT report_date,
           SUM(CASE WHEN daraja = '1'  THEN summa END)        AS d1,
           SUM(CASE WHEN daraja = '2A' THEN summa END) * 0.85 AS d2a,
           SUM(CASE WHEN daraja = '2B' THEN summa END) * 0.50 AS d2b
    FROM hqla_manba
    GROUP BY report_date
),
-- avval 2B ni 15% bilan cheklaymiz
cheklangan_2b AS (
    SELECT report_date, d1, d2a,
           LEAST(d2b, (d1 + d2a) * 15 / 85) AS d2b_c
    FROM darajalar
)
-- keyin 2A+2B ni 40% bilan cheklaymiz
SELECT report_date,
       ROUND(d1 + LEAST(d2a + d2b_c, d1 * 40 / 60)) AS hqla
FROM cheklangan_2b
ORDER BY report_date;
```

Haqiqiy SQL da bu uch marta yoziladi: jami, milliy va chet el ustuni uchun alohida.

### 4.5. 16.1: tayyor jadvallardan o'qish

```sql
WITH
-- har bir jadvalning jami qatori, valyuta bo'yicha
jami_qatorlar AS (
    SELECT report_date,
           MAX(CASE WHEN jadval = 'HQLA'  THEN total_amount END) AS hqla,
           MAX(CASE WHEN jadval = 'KIRIM' THEN total_amount END) AS kirim,
           MAX(CASE WHEN jadval = 'CHIQIM' THEN total_amount END) AS chiqim,
           MAX(CASE WHEN jadval = 'ASF'   THEN total_amount END) AS asf,
           MAX(CASE WHEN jadval = 'RSF'   THEN total_amount END) AS rsf
    FROM likvidlik_jami          -- 16.2–16.6 ning jami qatorlari bir joyda
    GROUP BY report_date
)
SELECT report_date,
       ROUND(hqla * 100 / NULLIF(chiqim - LEAST(kirim, 0.75 * chiqim), 0), 2) AS lcr,
       ROUND(asf  * 100 / NULLIF(rsf, 0), 2)                                 AS nsfr
FROM jami_qatorlar
ORDER BY report_date;
```

`NULLIF(..., 0)` nolga bo'lishdan saqlaydi: maxraj 0 bo'lsa natija xato emas, NULL.

### 4.6. Yuklash: barcha sanalar, qayta yuklasa ham xavfsiz

```sql
INSERT /*+ SET_VAR(dynamic_overwrite = true) */ OVERWRITE report.chiqim_16_4
SELECT ... ;          -- yuqoridagi SELECT, sana filtrisiz
```

- Jadval `report_date` bo'yicha **bo'limlarga** (partition) bo'lingan.
- `INSERT` da sana parametri yo'q: manbadagi **barcha** sanalar yuklanadi.
- `dynamic_overwrite` faqat SELECT natijasida bor sanalarning bo'limlarini almashtiradi, qolganlariga tegmaydi.
- Natijada yuklashni xohlagancha qayta ishga tushirish mumkin: dublikat chiqmaydi. Bunga **idempotentlik** deyiladi.
- Foydalanuvchi kerakli sanani oddiy `SELECT ... WHERE report_date = ...` bilan oladi.

---

## 5. Tekshiruv: etalon bilan solishtirish

| Qadam | Nima qilindi |
|---|---|
| 1 | Avval `SELECT` bitta sana uchun ishga tushirildi, `INSERT` emas |
| 2 | Har bir qator **jami, milliy, chet el** bo'yicha etalon bilan solishtirildi |
| 3 | Farq bo'lsa, **manbagacha** kuzatildi: 16.x ning o'zi oddiy, xato odatda 17/18 da |
| 4 | Faqat `SELECT` to'liq mos kelgandan keyin `INSERT` berildi |
| 5 | Oxirida 16.1 dagi LCR va NSFR etalon bilan solishtirildi |

**Qaysi etalon?** Eski Excel etalonida 17- va 18-jadval savatlari bir xil, lakehouse dagi 17/18 da esa ba'zi qatorlar boshqacha taqsimlangan (jami summalar mos, savatlar boshqacha). 17/18 to'g'ri deb qabul qilindi, shuning uchun 16.x uchun **lakehouse dagi 17/18 eksporti** asosida kutilgan qiymatlar qayta hisoblandi va shu bilan solishtirildi. Natijada oltita jadvalning hammasi bir birlik (yaxlitlash) aniqlikda mos keldi.

```mermaid
flowchart RL
    F["16.3 qatorda farq"] --> A["17-jadval qatori:<br/>jami mos, savatlar boshqa"]
    A --> D{"17 to'g'ri deb<br/>qabul qilinganmi?"}
    D -->|ha| E["etalonni 17 asosida<br/>qayta hisoblash"]
    D -->|yo'q| G["17 egasiga xabar"]
```

> [!TIP]
> **Saboq:** "etalon" ham manbaga bog'liq. Manba jadvali o'zgargan bo'lsa (yoki boshqa qoida bilan qurilgan bo'lsa), eski etalon bilan solishtirish har doim farq beradi. Avval "qaysi manba to'g'ri" deb kelishib oling, keyin etalonni o'sha manbadan qayta chiqaring.

> [!WARNING]
> **Kichik qolgan farqlar ham yoziladi.** Bu ishda ikkitasi qoldi: balansdan tashqari bitta hisobda kichik farq va jami aktivlarning valyuta bo'yicha bo'linishi (jami mos, milliy/chet el bo'linishi farq qiladi, ehtimol bitta maxsus hisob tufayli). Ikkalasi ham LCR/NSFR ga sezilarli ta'sir qilmaydi, lekin hujjatda "ochiq savol" sifatida turibdi.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| 16.x tayyor 17/18 dan quriladi, noldan emas | Bitta manba, bitta haqiqat |
| Boshqa jamoaning jadvali o'zgartirilmaydi | Yetishmagan bo'lak kunlik qoldiqdan olinadi |
| Qoidalar alohida jadvalda: qator, manba, savat oralig'i, koeffitsient | Etalon o'zgarsa, SQL emas, ma'lumot o'zgaradi |
| Savatlar raqamlanadi va unpivot qilinadi | "Qaysi ustunlar" = `BETWEEN` |
| Muddatsiz → jami, muddatli → 30 kungacha | Faqat 30 kunda ketishi mumkin bo'lgan pul |
| HQLA cheklovi har bir ustunga alohida | Cheklov chiziqli emas |
| Sof chiqim har bir valyuta uchun alohida | `min()` har birida o'zicha ishlaydi |
| Tiyin ÷ 100 000, aktiv ishorasi teskari | Eng ko'p uchraydigan ikki xato |
| Tartib: 17, 18 → 16.2–16.6 → 16.1 | 16.1 boshqalarning jami qatorini o'qiydi |
| `INSERT OVERWRITE` + partition, sana parametrisiz | Qayta yuklash xavfsiz |

## ✍️ O'zingizni tekshiring

1. 1-daraja = 100, 2A (koeffitsientdan keyin) = 80, 2B (koeffitsientdan keyin) = 10. Jami HQLA nechaga teng?
2. 18-jadval qatorida: muddatsiz 10, 1-7 kun 20, 8-30 kun 30, 31-90 kun 40. "30 kungacha" oralig'i va 40% koeffitsient qancha beradi? "Jami" va 5% bo'lsa-chi?
3. Chiqim 200, kirim 190, HQLA 60. LCR nechaga teng? Cheklov bo'lmaganida-chi?
4. Nega 16.6 da kapital 18-jadvaldan olinmaydi?
5. Milliy valyutada chiqim 100, kirim 20; chet el valyutasida chiqim 100, kirim 180. Har biri uchun va jami uchun sof chiqimni toping.

<details markdown="1">
<summary>Javoblar</summary>

1. 2A + 2B chegarasi: 100 × 40/60 ≈ 66.7; 80 + 10 = 90 > 66.7, kesiladi. 2B chegarasi (100 + 80) × 15/85 ≈ 31.8, 10 kesilmaydi. Jami HQLA = 100 + 66.7 ≈ **166.7**.
2. 30 kungacha: (10 + 20 + 30) × 0.4 = **24**. Jami: 100 × 0.05 = **5**.
3. min(190, 150) = 150; sof chiqim 50; LCR = 60 × 100 / 50 = **120%**. Cheklovsiz sof chiqim 10 va LCR 600% chiqardi.
4. Kapital bankning o'z puli, majburiyat emas. 18-jadval faqat majburiyatlarni ko'rsatadi. Kapital balansdagi 3, 4, 5-sinf hisoblar qoldig'idan olinadi.
5. Milliy: min(20, 75) = 20, sof 80. Chet el: min(180, 75) = 75, sof 25. Jami: chiqim 200, kirim 200, min(200, 150) = 150, sof **50** (80 + 25 = 105 emas).

</details>

📁 **Haqiqiy hujjat va SQL:** `cb_reports/06_likvidlik_16_1_16_4/` (yopiq repo)

⬅️ [18-jadval](02-majburiyatlar-muddati.md) · ➡️ [Xizmat nuqtalari](04-xizmat-nuqtalari.md)
