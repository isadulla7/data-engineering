# 07a — Kredit sinfi va tekshiruvchi savollari

> ⏱️ O'qish: 1 soat · 📊 Daraja: o'rta · 🧩 SQL: bitta kredit bitta qatorga, ustuvorlik tartibi

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

[7-dars](07-rwa.md) RWA qoidalarini to'liq beradi. Bu dars undagi eng ko'p savol tug'diradigan joyni ochadi: **qaysi kredit qaysi qatorga tushdi va nega**. Oxirida tekshiruvchi beradigan savollar javobi bilan.

**Qayerda ishlatiladi:** hisobot topshirilganda birinchi savol jami summa haqida emas, "bu kredit nega bu yerda?" degan savol bo'ladi.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Sifat sinfi** | Bankning "bu qarz qaytadimi?" degan savolga qo'ygan bahosi, 1 dan 5 gacha. | Do'stingiz qarzni o'z vaqtida berib yuradi: 1. Bir yildan beri telefonini ko'tarmaydi: 5. |
| **Zaxira** | Qaytmasligi mumkin bo'lgan qarz uchun oldindan ajratilgan pul. | 100 qarzdan 25 ni "balki qaytmaydi" deb chetga qo'ydingiz. |
| **Sof kredit** | Qarz − zaxira. | 100 − 25 = 75. |
| **Muammoli kredit** | 3, 4 yoki 5-sinfdagi kredit. | |

---

## 1. Beshta sinf

| Sinf | Nomi | To'lov kechikishi | Zaxira stavkasi | Muammolimi? |
|---|---|---|---|---|
| 1 | standart | yo'q | 1% | yo'q |
| 2 | substandart | 90 kungacha | 10% | yo'q |
| 3 | qoniqarsiz | 91–180 kun | 25% | **ha** |
| 4 | shubhali | 181–365 kun | 50% | **ha** |
| 5 | umidsiz | 366 kundan ko'p | 100% | **ha** |

Qoida MB ning [2696-sonli nizomida](https://lex.uz/uz/docs/2703053).

> [!IMPORTANT]
> **Sinf faqat kunga qaramaydi.** Kechikish bo'lmasa ham sinf pasayishi mumkin: mijozning moliyaviy holati yomon, kredit shartlari bir necha marta o'zgartirilgan yoki **shu mijozning boshqa krediti yomonroq sinfda** (hammasi eng yomoniga tenglashtiriladi).

> [!WARNING]
> **Nizom almashadi.** 2696 ning kuchi 01.01.2027 da tugaydi, o'rniga [3937-sonli nizom](https://lex.uz/ru/pdfs/8473203) keladi. Zaxira stavkalari [o'zgarmagan](https://www.uzdaily.uz/ru/v-uzbekistane-obnovili-poriadok-formirovaniia-bankovskikh-rezervov/), sinf mezonlarini esa yangi matndan qayta tekshirish kerak. Saboq: sinfni SQL ichida kundan o'zingiz hisoblamang, bank bergan tayyor sinfni oling.

## 2. Bitta kredit, bitta qator

Kredit bir vaqtda ham muammoli, ham ipoteka bo'lishi mumkin. Shuning uchun shartlar **tartib bilan** tekshiriladi va birinchi mos kelganida to'xtaladi.

```mermaid
flowchart TD
    A["Kredit"] --> P{"Sinfi 3, 4, 5?"}
    P -->|"ha"| L["12.1л yoki 12.2л<br/>foiz zaxira ulushidan"]
    P -->|"yo'q"| D{"Shu bankdagi depozit<br/>bilan ta'minlangan?"}
    D -->|"ha"| V["12.1в yoki 12.2б<br/>0% yoki 20%"]
    D -->|"yo'q"| J{"Jismoniy shaxsmi?"}
    J -->|"yo'q"| K{"Kichik biznes<br/>va limit ichida?"}
    K -->|"ha"| Z["12.1з, 75%"]
    K -->|"yo'q"| Q["12.1к, 100%"]
    J -->|"ha"| T{"Kredit turi"}
    T -->|"ipoteka"| G["12.2г: KGN va QYK"]
    T -->|"avto"| AV["12.2д: KGN va QYK"]
    T -->|"boshqa"| B["QYK 50% gacha: 12.2з, 100%<br/>katta yoki noma'lum: 12.2и, 150%"]
```

> [!CAUTION]
> **Muammoli sharti birinchi turadi.** 980 matni muammoli kredit foizini "boshqa qatorlardagi shartlar bajarilishidan **qat'i nazar**" belgilaydi. Bir marta depozit sharti undan oldin qo'yilgan edi: depozitli, lekin muammoli kredit 0% oldi, 150% olishi kerak edi. Qanday topildi: 3–5 sinf jami qarzi − ularning zaxirasi ≠ muammoli qatorlar jami, farq aynan bitta kreditga teng chiqdi.

### O'ylab topilgan misol

| Kredit | Sinf | Turi | Qarz | Zaxira | Sof | Qator | Risk | RWA |
|---|---|---|---|---|---|---|---|---|
| A | 1 | korxona | 200 | 2 | 198 | 12.1к | 100% | 198 |
| B | 2 | kichik biznes, limit ichida | 50 | 5 | 45 | 12.1з | 75% | 33,75 |
| C | 3 | korxona | 100 | 10 | 90 | 12.1л | 150% | 135 |
| D | 4 | ipoteka | 100 | 40 | 60 | 12.2л | 100% | 60 |
| E | 5 | iste'mol | 100 | 70 | 30 | 12.2л | 50% | 15 |

C ning zaxira ulushi 10%, D niki 40%, E niki 70%. Sinf qatorni tanlaydi, **zaxira ulushi foizni**.

## 2a. Amalda: kreditni butunicha emas, hisoblari bo'yicha

Yuqoridagi sxema butun kreditni bitta qatorga qo'yadi. Balans bilan aniq teng chiqish kerak bo'lsa, summa kreditlar ro'yxatidan emas, **hisob qoldiqlaridan** olinadi. Bitta kreditning esa bir nechta hisobi bor:

| Hisob (sinfi 3 bo'lgan korxona krediti) | Summa | Qator | Risk | RWA |
|---|---|---|---|---|
| 15501, muddati kelmagan | 200 | 12.1к | 100% | 200 |
| 15505, muddati o'tgan | 300 | 12.1л | 150% | 450 |
| 15599, zaxira | −125 | 12.1л | 150% | −187,5 |
| **Jami** | **375** | | | **462,5** |

Butun kredit 12.1л ga qo'yilsa, RWA 375 × 150% = 562,5 bo'lardi. Farq 100: bu qoidani qanday tushunishga bog'liq, shuning uchun **oldindan tekshiruvchi bilan kelishiladi**.

Qoida: sinf 3–5 **va** hisob muddati o'tgan (…05), sud (157…) yoki zaxira (…99) hisobi. Hisoblarni bittalab sanab yozmang: ro'yxatda unutilgan bitta hisob past foizda qolib ketadi.

> [!NOTE]
> Bu misolda muammoli qatorga bir xil 150% qo'yilgan. Nizom bo'yicha esa foiz zaxira ulushiga qarab 50, 100 yoki 150% bo'ladi. Qaysi biri ishlatilgani hisobot izohida yozilsin.

Hamma kredit va hamma katak bilan: [6-jadval: har bir son qayerdan keladi](katak-yoli.html).

## 3. SQL: foydali tekshiruv

Qatorlarga bo'lish to'g'riligini jami bilan emas, **guruh jami** bilan tekshiring: muammoli kreditlarning sof summasi 12.1л + 12.2л ga teng bo'lishi shart.

```sql
SELECT report_date,
       SUM(CASE WHEN sifat_sinfi >= 3 THEN qarz - zaxira ELSE 0 END)                 AS muammoli_sof,
       SUM(CASE WHEN qator IN ('12.1л', '12.2л') THEN qarz - zaxira ELSE 0 END)      AS qatorlarda,
       SUM(CASE WHEN sifat_sinfi >= 3 AND qator NOT IN ('12.1л', '12.2л')
                THEN qarz - zaxira ELSE 0 END)                                       AS adashgan
FROM kredit_qatorlari
GROUP BY report_date
ORDER BY report_date;
```

`adashgan` 0 bo'lmasa, qaysidir shart tartibi noto'g'ri. (Bu tekshiruv butun kredit bitta qatorga qo'yilganda ishlaydi. Hisoblarga bo'linganda bir kreditning ikki qatordagi yig'indisi uning sof summasiga teng bo'lishini tekshiring.)

## 4. Ikki xil baho bo'lsa, qaysi biri?

Bazada bir kreditga ikki ustun bo'lishi mumkin: biri qo'lda yoki eski usulda qo'yilgan, biri nizom bo'yicha hisoblangan. Etalon birinchisiga mos, MB ga esa ikkinchisi topshiriladi. To'g'ri yo'l:

1. Ikkalasini solishtiring: nechta kreditda farq bor, qaysi tomonga.
2. Qaysi biri rasman topshirilishini **biznesdan** so'rang.
3. O'shani oling va etalon bilan farqni oldindan tushuntirib qo'ying.

"Etalonga yaqinroq chiqadi" ustun tanlash uchun sabab emas.

## ❓ Tekshiruvchi beradigan savollar

**Sinf bo'yicha nimani qayerga qo'shdingiz?** 1 va 2 oddiy qatorlarga, 3, 4, 5 muammoli qatorga. Muammoli ichida foiz zaxira ulushidan.

**2-sinf nega muammoli emas?** Qoida faqat "qoniqarsiz", "shubhali", "umidsiz" ni sanaydi.

**Kechikishi 90 kundan kam kredit nega 3-sinfda?** Mijozning boshqa krediti yomon yoki moliyaviy holat, qayta kelishuv sababli.

**Zaxira ko'p bo'lsa risk nega kam?** Zarar allaqachon tan olingan, qolgan qism kichik.

**Qatorda minus summa nega?** Zaxira qolgan qarzdan ko'p. Hisoblash xatosi emas, manbadagi qoldiqlar shunday; mas'ul bo'limga ko'rsatiladi.

**QYK noma'lum bo'lsa?** Yuqori foiz: matritsaning "aniqlab bo'lmasa" qatori.

**Muammoli kreditlar ko'paysa, jami aktivlar o'zgaradimi?** Yo'q. Kredit bir qatordan boshqasiga ko'chadi. RWA esa o'zgaradi, chunki foizi boshqa.

**Farq foizda katta ko'rinsa?** Avval sonning o'ziga qarang: 3,2 va 3,6 orasidagi farq 0,4 punkt, foizda esa 11%.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| 3, 4, 5 = muammoli | Qoida shu uchtasini sanaydi |
| Muammoli sharti eng birinchi | "Boshqa shartlardan qat'i nazar" |
| Sinf → qator, zaxira ulushi → foiz | Ikki alohida savol |
| Guruh jamini solishtiring | Jami to'g'ri bo'lsa ham qator adashishi mumkin |
| Sinfni bankdan tayyor oling | Mezonlar nizom bilan o'zgaradi |

## ✍️ O'zingizni tekshiring

1. 4-sinf, qarz 200, zaxira 60. Sof summa, foiz, RWA?
2. 2-sinf, avtokredit, KGN 80%, QYK noma'lum, sof 40. RWA?
3. 3-sinf, garovi shu bankdagi depozit, qarz 50, zaxira 5. Qaysi qator, RWA?
4. Mijozda ikki kredit: biri kechikishsiz, biri 200 kun kechikkan. Birinchisining sinfi?

<details markdown="1">
<summary>Javoblar</summary>

1. Sof 140; ulush 30% → 100%. RWA **140**.
2. KGN 75% dan ko'p, QYK noma'lum → 200%. RWA **80**.
3. Muammoli qator (12.1л yoki 12.2л), ulush 10% → 150%. Sof 45, RWA **67,5**.
4. **4**: eng yomon sinfga tenglashtiriladi.

</details>

⬅️ [07 — RWA](07-rwa.md) · 🧩 [6-jadval: har katak qayerdan](katak-yoli.html) · 🧩 [C-blok noldan, simulyator bilan](c-blok.html) · ➡️ [08 — Xizmat nuqtalari](08-xizmat-nuqtalari.md)
