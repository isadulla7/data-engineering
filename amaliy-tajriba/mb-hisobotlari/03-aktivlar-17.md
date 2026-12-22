# 03 — 17-jadval: aktivlar muddati bo'yicha

> ⏱️ O'qish: 1,5 soat · 📊 Daraja: o'rta-yuqori · 🧩 SQL: grafikni oxiridan qoplash (window `SUM ... ORDER BY sana DESC`), ulush bilan taqsimlash, `CASE` bilan savatlar

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** bankning barcha aktivlari (kassa, boshqa banklardagi pullar, qimmatli qog'ozlar, berilgan kreditlar, binolar) **qachon pulga aylanishi** bo'yicha savatlarga bo'lingan jadval. Qatorlar aktiv turi, ustunlar muddat.

**Qayerda ishlatiladi:** MB ga oylik shakl sifatida topshiriladi va **olti hisobotning xomashyosi** hisoblanadi:

```mermaid
flowchart LR
    S["1-sinf schotlar<br/>+ kredit grafigi<br/>+ shartnoma muddati"] --> A17["17-jadval"]
    A17 --> H["16.2 yuqori likvidli aktivlar"]
    A17 --> I["16.3 kirim"]
    A17 --> R["16.5 RSF"]
    A17 --> G["6г maxsus foiz riski"]
    A17 --> D["6д umumiy foiz riski"]
```

**Maqsadi:** "Keyingi haftada, oyda, yilda bankka qancha pul qaytadi?" degan savolga javob.

**Qaysi schotlardan:** faqat **1-sinf** (aktivlar). Pastki qismida ma'lumot uchun balansdan tashqari **9-sinf** ham ko'rsatiladi. Jami qator 1-jadvaldagi jami aktivlarga teng bo'lishi shart.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Muddat savati** | Muddat oralig'i. Har bir so'm faqat bitta savatga tushadi. | "Shu hafta", "shu oy", "keyinroq" qutilari. |
| **Muddatsiz savat** | Muddati yo'q yoki allaqachon o'tib ketgan summa. | Hamyondagi pul; yoki o'tgan oy qaytarilishi kerak bo'lgan qarz. |
| **Vakillik (nostro) hisobi** | Bizning bankning boshqa bankdagi hisobi. | Boshqa bankdagi kartangiz. |
| **Overnayt** | Bir kechaga joylashtirilgan pul. | "Ertaga ertalab qaytarasan" deb berilgan qarz. |
| **REPO bo'yicha sotib olish** | Qog'ozni bugun olib, kelishilgan kunda qaytarib berish. Aslida garovli qarz berish. | Soat garovga olib, pul berish. |
| **Diskont / mukofot** | Qog'oz nominalidan arzon (diskont) yoki qimmat (mukofot) olingan farq. | 100 so'mlik kuponni 95 ga olish: 5 diskont. |
| **Asosiy qarz** | Kreditning foizsiz qismi. | Olgan 100 so'mingiz. |

---

## 1. Ustunlar: 11 savat

| Savat | Kunlar | Keyingi hisobotlardagi raqami |
|---|---|---|
| muddatsiz | muddati yo'q yoki o'tgan | 0 |
| 1–7 kun | 1–7 | 1 |
| 8–30 kun | 8–30 | 2 |
| 31–90, 91–180, 181–365 kun | | 3, 4, 5 |
| 366–730 kun (1–2 yil) | | 6 |
| 2–3, 3–5, 5–10 yil | | 7, 8, 9 |
| 10 yildan ko'p | | 10 |

Har savatda ikki ustun: **jami** va **shundan xorijiy valyutada**. Oxirida jami, milliy, xorijiy. Rasmiy shaklda ustunlar harf bilan ataladi: C muddatsiz, E 1–7, G 8–30 ... W 10+, **Y jami**. Shuning uchun boshqa yo'riqnomalarda "17-jadvalning C, E va G ustunlari" deyilsa, bu "**30 kungacha**" degani.

## 2. Har qator qaysi schotlardan

### Pul va banklar (1–3)

| Qator | Nomi | Schotlar |
|---|---|---|
| 1 | kassadagi naqd pul | 101xx |
| 2 | Markaziy bankdagi pul | 103xx |
| 2.1 | majburiy zaxira (ishlatib bo'lmaydi) | **10309** |
| 2.2 | Markaziy bankdagi qolgan pul | 103xx − 10309 |
| 3 | boshqa banklardagi pul | 105xx |
| 3.1 | **investitsion reytingli** xorijiy banklardagi vakillik hisobi | 10501, **reyting bo'yicha qismi** |
| 3.2 | reytingi B− dan past bo'lmagan mahalliy banklarda | 10501, qismi |
| 3.3 | qolgan banklarda | 10501, qolgani |
| 3.4 | overnayt depozitlar | 10521 |
| 3.4.1 / 3.4.2 | yaxshi reytingli xorijiy bank / boshqalar | 10521, qismlari |
| 3.5 | boshqa banklarga muddatli depozit | 10531, 10541 |
| 3.6 | banklarga boshqa talablar | qoldiq qism |
| 3.7 | nobank moliya tashkilotlaridagi pul | 10531, 10541, 10551, 10501 qismi |

### Qimmatli qog'ozlar (4)

| Qator | Kim chiqargan | Schotlar |
|---|---|---|
| **4.1** | O'zbekiston hukumati va Markaziy bank | 10701, 10705, 10709, 10801, 10805, 10809, 15901, 15905, 15909 (± 10791, 10793, 10795) |
| 4.2 | riski 0% xorijiy davlat va xalqaro moliya tashkiloti | 10715, 10779, 10817, 10879, 15911, 15979 qismi |
| 4.3 | riski 20% xorijiy davlat va tashkilot | shu schotlar, qismi |
| 4.4 | AA− dan past bo'lmagan korporativ qog'oz | korporativ schotlar, qismi |
| 4.5, 4.6 | ipotekani qayta moliyalashtirish tashkiloti: ta'minlangan / korporativ | 10711, 10813, 15913 qismi |
| 4.7 | A+ dan A− gacha korporativ | qismi |
| 4.8 | riski 50% xorijiy davlat va tashkilot | qismi |
| 4.9 | yuqoridagilarga kirmagan hammasi | 10711, 10715, 10719, 10723, 10725, 10813, 10821 ... |
| 4.10 | REPO bo'yicha olingan, likvid **bo'lmagan** qog'oz | 11803–11815, 11897 |
| 4.11 / 4.12 / 4.13 | REPO bo'yicha olingan 1 / 2A / 2B darajali qog'oz | 11801, 11803, 11811, 11815, 11897 qismi |
| 4.14 | qaram va shu'ba jamiyatlardagi ulush | 158xx |

### Kreditlar (6–9)

Qatorlar qarz oluvchi turi bo'yicha. Kod naqshi: 12xxx–13xxx qisqa muddatli, 14401–14403 mikrokredit, 147xx–155xx uzoq muddatli, 156xx lizing.

| Qator | Qarz oluvchi | Schotlar |
|---|---|---|
| 5 | *(kredit emas)* qimmatbaho metall, tanga | 109xx |
| 6.1 | Markaziy bank | 119xx |
| 6.2 | hukumat, davlat korxonalari | 12301, 12401, 12701, 14701, 14801, 15101, 15607 |
| **6.3** | **jismoniy shaxslar** | 12501–12504, 12521, 12531, 12541, 12801, 12802, 14401, 14402, **14901–14903 (ipoteka)**, 14913, 14921, 14931, 14941, 15605 |
| 6.4 | yakka tartibdagi tadbirkorlar | 12601, 12621, 15001, 15021 |
| 6.5 | chet el investitsiyali korxonalar | 12901, 12921, 15301, 15321, 15609 |
| 6.6 | nodavlat notijorat tashkilotlar | 13001, 15201, 15611 |
| **6.7** | **xususiy korxonalar** | 13101, 13121, 14403, 15501, 15521, 15613 |
| 6.8 | nobank moliya muassasalari | 13201, 15401, 15615 |
| 6.9 | banklar | 12101, 14501, 15601 |
| 6.x.1 | shu qatorlarning **ichidan** ajratilgan qism | riski ≤35% (6.2.1, 6.3.1, 6.7.1) yoki 1-darajali garovli (6.8.1, 6.9.1) |
| 7 | boshqa kreditlar, faktoring | 11101, 12803, 13301, 14301 |
| 8 | **muddati o'tgan** va shartlari qayta ko'rilgan | kredit guruhlaridagi alohida schotlar (yo'riqnomaning 1-ilovasi) |
| 9 | sud jarayonidagi | 157xx |

> [!IMPORTANT]
> **6.3.1 "qo'shimcha" qator emas.** U 6.3 ning ichida allaqachon bor. 6.3 = 1 000 va 6.3.1 = 300 bo'lsa, jami 1 000, 1 300 emas. Jami qatorni hisoblaganda `.1` qatorlar qo'shilmaydi.

### Qolgan aktivlar (10–25)

| Qator | Nomi | Schotlar |
|---|---|---|
| 10 | akkreditiv va akseptlar bo'yicha mijoz majburiyati | 115xx, 117xx |
| 11.1 | MB dan olinadigan foiz | 16301 |
| 11.2 | bosh ofis–filial foizi | 16304 |
| 11.3 | banklardan olinadigan foiz | 16303 |
| **11.4** | **mijozlardan olinadigan foiz** | 16305, 16307, **16309**, 16311, 16315, 16323, 16325, 16327, 16397 |
| 11.5 | muddati o'tgan foiz | 16319, 16321, 16377, 16379, 16381 |
| 12 | hisoblangan foizsiz daromad | 164xx |
| 13 | tranzit schotlar | 173xx, 174xx |
| 14 | derivativ revalvatsiyasi foydasi | 169xx |
| 15, 17 | asosiy vositalar; nomoddiy aktivlar | 165xx; 166xx |
| 16 | boshqa xususiy mulk (undirilgan garov) | 167xx |
| 18 | uzaytirilgan debitor qarzdorlik | 168xx |
| 19 | muddati o'tgan boshqa aktivlar | 2-ilovadagi schotlar |
| 20 | standart aktivlar zaxirasi (**minus**) | 177xx |
| 21 | boshqa aktivlar | 199xx |
| 22.1–22.4 | garovga qo'yilgan aktivlar (ma'lumot uchun) | yuqoridagi qatorlardan ajratiladi |
| **25** | ***jami aktivlar*** | 1-jadvalning 15-qatoriga teng |

Pastda balansdan tashqari bo'lim: 1 kredit liniyalari (**91809**), 2 savdoni moliyalash (**909xx**, 90963 va 90993 siz), 3 kafolatlar (**90993**), 4–8 akkreditiv va derivativlar.

## 3. Muddat qayerdan olinadi: to'rt usul

Schot "bu qanday aktiv" deb aytadi, lekin "qachon qaytadi" deb aytmaydi. Shuning uchun har schot guruhiga usul biriktiriladi:

| Usul | Qaysi schotlar | Muddat manbasi |
|---|---|---|
| **A. Grafik** | kreditlarning asosiy qarzi (123xx–156xx) | to'lov grafigi |
| **B. Kreditga ergashadi** | kredit zaxiralari (xx99), muddati o'tgan qism | o'z krediti savatlari / muddatsiz |
| **C. Qat'iy savat** | kassa, MB hisobi, foizlar, binolar, boshqa aktivlar | qoidalar jadvalida yozilgan |
| **D. Shartnoma** | muddatli depozitlar (10531, 10541), qimmatli qog'ozlar | shartnoma yoki qog'ozning tugash sanasi |

```mermaid
flowchart TD
    Q["1-sinf hisobi qoldig'i"] --> M{"Qoidalar jadvali:<br/>bu schotning usuli?"}
    M -->|A| G["Qolgan grafik,<br/>eng uzoq to'lovdan boshlab qoplash"]
    M -->|B| Z["Kreditining savatlari ulushida"]
    M -->|C| F["Belgilangan bitta savat"]
    M -->|D| T["Tugash sanasi → savat"]
    G --> V["Qator × savat"]
    Z --> V
    F --> V
    T --> V
    V --> J["Jami = 1-jadval bilan tekshiruv"]
```

### 3.1. A usul: grafikni oxiridan qoplash

Grafikda bankka **qolgan hamma** to'lovlar yozilgan. Lekin mijoz oldindan to'lagan bo'lishi mumkin: grafikda 120 qolgan, haqiqiy qarz esa 100. 20 ni qaysi savatdan olib tashlaymiz?

**Qoida:** haqiqiy qarz grafikning **eng uzoq** to'lovidan boshlab taqsimlanadi. Ortiqchasi eng yaqin to'lovlardan tushadi, chunki mijoz oldindan to'laganda avval yaqin to'lovlar yopiladi.

O'ylab topilgan misol, qoldiq qarz **100**:

| To'lov (kundan keyin) | Grafikda | Oxiridan yig'indi | Olinadi | Savat |
|---|---|---|---|---|
| 500 | 40 | 40 | **40** | 366–730 kun |
| 200 | 30 | 70 | **30** | 181–365 kun |
| 50 | 30 | 100 | **30** | 31–90 kun |
| 10 | 20 | 120 | **0** | 8–30 kun |
| Jami | 120 | | **100** | |

Teskari holat ham bor: qarz **130**, qolgan grafik 120. Ortiqcha 10 grafikda yo'q, demak uning muddati **o'tib ketgan**. U **muddatsiz** savatga tushadi.

```sql
-- Qolgan grafik: har to'lov va undan uzoqroq to'lovlar yig'indisi
WITH g AS (
    SELECT kredit_id, tolov_sana, summa,
           SUM(summa) OVER (PARTITION BY kredit_id ORDER BY tolov_sana DESC) - summa AS uzoqroqlari
    FROM kredit_grafigi
    WHERE tolov_sana > hisobot_sana
)
-- Qoldiqdan uzoqroq to'lovlar ayriladi, qolgani shu to'lovga yetsa olinadi
SELECT g.kredit_id, g.tolov_sana,
       LEAST(g.summa, GREATEST(k.qoldiq - g.uzoqroqlari, 0)) AS olinadi
FROM g
JOIN kredit_qoldigi k ON k.kredit_id = g.kredit_id
ORDER BY g.kredit_id, g.tolov_sana;
```

Tekshirib ko'ring: 50 kunlik to'lov uchun uzoqroqlari = 70, 100 − 70 = 30, `LEAST(30, 30)` = 30. 10 kunlik uchun uzoqroqlari = 100, 100 − 100 = 0.

### 3.2. B usul: zaxira o'z kreditiga ergashadi

Zaxira (xx99) manfiy summa. Uni bitta savatga tashlab qo'ysak, o'sha savat noto'g'ri kamayadi, qolganlari shishib ketadi. Shuning uchun zaxira kredit savatlari **ulushida** bo'linadi. Yuqoridagi kreditga 10 zaxira bo'lsa: 366–730 kunga −4, 181–365 ga −3, 31–90 ga −3.

**Muddati o'tgan** qism (kredit guruhlaridagi xx05 va o'xshash schotlar) esa to'liq **muddatsiz** savatga: qaytishi kerak edi, qaytmadi, qachon qaytishi noma'lum.

### 3.3. C usul: qat'iy savatlar

| Schotlar | Savat | Sababi |
|---|---|---|
| kassa 101, MB 103, 115/117, REPO 118, ulushlar 158, mulk 167, 168, 169, tranzit 173/174, zaxira 177, boshqa 199 | muddatsiz | qaytish sanasi yo'q |
| hisoblangan foizlar 163 | 8–30 kun | foiz odatda oyma-oy to'lanadi |
| binolar 165, nomoddiy 166 | 5–10 yil | sotilmaydi, uzoq xizmat qiladi |

REPO sotib olish qog'ozlarida (118) aslida shartnoma muddati bor. Uni ishlatish aniqroq bo'lar edi, tanlangan qoida esa ularni muddatsiz deb oladi. 30 kungacha savatlar birga olinadigan hisobotlarda (16.3) natija bir xil.

### 3.4. D usul: shartnoma va qog'oz muddati

- Muddatli depozitda shartnoma tugash sanasi olinadi. Sana o'tib ketgan bo'lsa, muddatsiz.
- Sanasi topilmagan hisoblar uchun oldindan belgilangan zaxira savat bor (masalan, so'mdagi muddatli depozit uchun 31–90 kun). Bu **taxmin** va soni alohida kuzatiladi.
- Obligatsiyaning **diskonti va mukofoti** (10791, 10793) o'zi mustaqil qog'oz emas. U tegishli obligatsiya savatiga ergashadi, xuddi zaxira kreditga ergashganidek.

## 4. To'liq kichik misol

O'ylab topilgan bank, mln so'm:

| Schot | `−qoldiq` | Usul | Qator | Savat |
|---|---|---|---|---|
| 10101 kassa | 50 | C | 1 | muddatsiz 50 |
| 10309 majburiy zaxira | 20 | C | 2.1 | muddatsiz 20 |
| 10301 MB hisobi | 80 | C | 2.2 | muddatsiz 80 |
| 10705 davlat obligatsiyasi, 400 kun | 200 | D | 4.1 | 366–730: 200 |
| 10791 shu obligatsiya diskonti | −5 | D | 4.1 | 366–730: −5 |
| 14901 ipoteka (yuqoridagi grafik) | 100 | A | 6.3 | 31–90: 30, 181–365: 30, 366–730: 40 |
| 14999 zaxirasi | −10 | B | 6.3 | −3, −3, −4 |
| 16309 hisoblangan foiz | 2 | C | 11.4 | 8–30: 2 |
| **Jami** | **437** | | **25** | |

Savatlar: muddatsiz 150, 8–30 kun 2, 31–90 kun 27, 181–365 kun 27, 366–730 kun 231. Yig'indisi 150 + 2 + 27 + 27 + 231 = **437**. Schotlar bo'yicha jami bilan savatlar bo'yicha jami teng: birinchi tekshiruv o'tdi.

## 5. Tekshiruv va tuzoqlar

| Tekshiruv | Nimani ushlaydi |
|---|---|
| Har qatorda savatlar yig'indisi = jami | taqsimotda yo'qolgan yoki ikkilangan summa |
| 25-qator = 1-jadvaldagi jami aktivlar | qatorga tushmagan schot |
| Milliy + xorijiy = jami | valyuta kodi xatosi |
| 6-qatorga `.1` qatorlar qo'shilmagan | ikki marta sanash |

> [!WARNING]
> **"Jami mos" degani "hammasi to'g'ri" degani emas.** Bu ishda jami summalar etalonga to'liq mos kelgan, lekin ayrim qatorlarda savatlar boshqacha edi: foizlar bitta savatda (etalonda bir nechtasiga yoyilgan) va 3.1–3.3 orasida reyting bo'yicha bo'linish farqi bor edi. 16.3 va 16.5 aynan savatlarni o'qiydi, shuning uchun bunday farq ularga o'tadi.

**17-jadvalning egasi boshqa jamoa bo'lsa**, unga o'zgartirish kiritilmaydi. Farq topilsa, egasiga yoziladi, o'z hisobotingiz esa kelishilgan versiya ustiga quriladi.

## ❓ Tez-tez chiqadigan savollar

**10501 bitta schot, nega uch qatorga bo'linadi?** Uchala qatorda ham boshqa bankdagi vakillik hisobi, lekin 3.1 va 3.2 likvidlik hisobotida 1-darajali aktiv sanaladi, 3.3 esa sanalmaydi. Farq kontragent bankning reytingida. Kontragent 20 xonali hisobning mijoz kodidan (10–17-belgi) topiladi, reytingi esa alohida ro'yxatdan.

**Nega kassa "1–7 kun" emas, "muddatsiz"?** Muddat savatlari "qachon qaytadi" degani. Kassa allaqachon pul, uning muddati yo'q.

**Muddatsiz savat yaxshi yoki yomonmi?** Ikkalasi ham bo'lishi mumkin. Kassa ham, muddati o'tgan kredit ham shu yerda. Shuning uchun keyingi hisobotlar (16.3) savatni emas, **qator + savat** juftligini oladi: kredit uchun faqat 1–30 kun, bank hisobi uchun muddatsiz ham.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Faqat 1-sinf, `−qoldiq` | Zaxiralar o'zi ayriladi |
| Schot qatorni, usul savatni beradi | Ikki alohida savol |
| Kredit grafigi oxiridan qoplanadi | Oldindan to'lov yaqin to'lovlarni yopadi |
| Grafikdan ortiq qarz → muddatsiz | Bu muddati o'tgan qism |
| Zaxira va diskont o'z aktiviga ergashadi | Savatlar buzilmaydi |
| `.1` qatorlar jamiga qo'shilmaydi | Ular ichki qism |

## ✍️ O'zingizni tekshiring

1. Qoldiq 60. Grafik: 20 kundan keyin 30, 100 kundan keyin 30, 300 kundan keyin 30. Qaysi savatga qancha tushadi?
2. Qoldiq 100, qolgan grafik jami 90. Qolgan 10 qayerga tushadi va nega?
3. Yo'riqnomada "17-jadvalning C, E va G ustunlari" deyilgan. Bu qaysi savatlar?
4. 15001 schotidagi kredit qaysi qatorga tushadi?

<details markdown="1">
<summary>Javoblar</summary>

1. Oxiridan: 300 kun → 30 (181–365), 100 kun → 30 (91–180), 20 kun → 0. Jami 60.
2. Muddatsiz savatga: grafikda yo'q qarz muddati o'tgan qarzdir.
3. Muddatsiz, 1–7 kun, 8–30 kun, ya'ni "30 kungacha".
4. 6.4: yakka tartibdagi tadbirkorlarga uzoq muddatli kredit.

</details>

📁 **Haqiqiy hujjat:** `cb_reports/06_likvidlik_16_1_16_4/` (yopiq repo; 17-jadvaldan foydalanadigan so'rovlar)

⬅️ [02 — Daromad va foiz](02-daromad-va-foiz.md) · ➡️ [04 — 18-jadval: majburiyatlar muddati](04-majburiyatlar-18.md)
