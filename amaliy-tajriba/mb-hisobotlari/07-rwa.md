# 07 — Riskka tortilgan aktivlar (RWA): 6, 6.1, 6.2 va 5-jadvalga yo'l

> ⏱️ O'qish: 2 soat · 📊 Daraja: yuqori · 🧩 SQL: qatorni 13 ustunga yoyish, ustuvorlik tartibli `CASE`, konversiya koeffitsienti

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** bankning har bir aktiviga "qanchalik xavfli" degan foiz (risk darajasi) qo'yib, qayta hisoblangan summa. Inglizcha **RWA** (risk-weighted assets).

| Jadval | Nima |
|---|---|
| **6.1** | milliy valyutadagi (so'm) aktivlar |
| **6.2** | xorijiy valyutadagi aktivlar |
| **6** | 6.1 + 6.2 |

**Oddiy misol:** ikki do'stingizga 100 dan qarz berdingiz. Biri davlat xizmatchisi, biri qimorboz. Ikkalasi ham "100 so'm qarz", lekin xavfi bir xil emas. Bank ham shunday: 100 mlrd davlat obligatsiyasi va 100 mlrd reytingsiz kredit balansda teng, RWA da esa 0 va 100.

**Qayerda ishlatiladi:** kapital yetarliligi = kapital ÷ RWA. MB ning eng muhim me'yori shu.

**Qaysi schotlardan:** 1-sinf (aktivlar) va balansdan tashqari 9-sinf. Kreditlar uchun schot yetmaydi: har kreditning garovi, mijozi, kechikishi ham kerak.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Risk darajasi** (vazn) | 0% dan 200% gacha koeffitsient. | Avtosug'urta tarifi: tajribali haydovchi arzon. |
| **Sof kredit** | Asosiy qarz minus shu kreditga ajratilgan zaxira. | 100 qarzdan 10 ni "qaytmaydi" deb hisobladingiz: sof 90. |
| **QYK** (qarz yuki ko'rsatkichi) | Oylik kredit to'lovlari ÷ oylik daromad × 100. | Maosh 10 mln, to'lov 4 mln: QYK 40%. |
| **KGN** (kreditning garovga nisbati) | Kredit ÷ garov bahosi × 100. | 100 lik uyga 60 qarz: KGN 60%. |
| **Konversiya koeffitsienti** | Balansdan tashqari va'daning qancha qismi haqiqiy qarzga aylanishi. | Kredit karta limiti 100: hammasi ishlatilmaydi. |
| **Regulyativ kapital** | MB qoidasi bo'yicha hisoblangan bankning o'z puli. | Zararni ko'taradigan yostiq. |

---

## 1. Shaklning tuzilishi

Qatorlar aktiv turi, ustunlar **13 ta risk darajasi**: 0, 10, 15, 20, 25, 30, 35, 50, 75, 100, 125, 150, 200%. Har aktiv **bitta** ustunga tushadi. Oxirida har ustun jami × o'z foizi, va hammasi qo'shiladi.

```mermaid
flowchart LR
    A["Aktiv<br/>(schot, valyuta)"] --> B{"Risk darajasi qoidasi"}
    B --> C["13 ustundan biriga"]
    C --> D["Ustun jami × foiz"]
    D --> E["RWA"]
    O["9-sinf: va'da, kafolat"] --> K["× konversiya koef."] --> B
```

## 2. Qatorlar va schotlar

### 2.1. Kredit bo'lmagan aktivlar

| Qator | Nima | Schotlar | Risk darajasi |
|---|---|---|---|
| 1 | naqd pul, qimmatbaho metall | 101xx (10109 siz), 109xx | 0% |
| 2 | yo'ldagi naqd pul va boshqa to'lov hujjatlari | **10109** | 20% |
| 3 | Markaziy bankdagi pul | 103xx | so'mda 0%, valyutada 20% |
| **4** | **boshqa banklardagi pul va banklarga kredit** | 105xx, 121xx, 145xx | bank reytingi va muddatiga qarab, pastda |
| 5а | O'zbekiston hukumati va MB qog'ozlari | 10701, 10705, 10709, 10801, 10805, 10809 | 0% |
| 5б | ipotekani qayta moliyalashtirish tashkiloti | 10711, 10813 | 0% / 20% |
| 5в | xorijiy davlat qog'ozlari | 10715, 10817 ... | reyting bo'yicha 0 / 20 / 50 / 100 / 150% |
| 5г, 5д | O'zbekistondagi va xorijdagi boshqa qog'ozlar | 10711, 10719 ... qismi | emitentga qarab |
| 5е | REPO bo'yicha olingan qog'oz | 118xx | qog'oz turiga qarab (davlat 0%) |
| 6–8 | garovli obligatsiya va boshqa qog'ozlar | qismi | 10 / 20 / 50 / 100% |
| 9–11 | boshqa korxonalardagi ulush | 108xx, 158xx | ulush hajmiga qarab; kapitaldan chegirilgan qismi 0% |
| 13а | bank binolari, uskuna | 165xx | 100% |
| 13б–г | bankning boshqa mulki, qarz evaziga olingan ko'chmas mulk, 2 yildan ko'p ishlatilmagan mulk | 167xx (16701, 16703, 16707; 16705, 16709) | turiga va necha vaqtdan beri turganiga qarab |
| 14 | nomoddiy aktivlar | 166xx | dasturiy ta'minot 100%, qolgani 0% (kapitaldan chegirilgan) |
| 15 | akkreditiv, aksept | 115xx, 117xx | mijozga qarab |
| 16 | muddati o'tgan debitorlar | 19995 | zaxira ulushiga qarab |
| **17** | standart aktivlar zaxirasi | 17701, 17703, 17705 | **ayiriladi** |
| 18 | boshqa aktivlar | 163, 164, 168, 169, 173, 174, 199xx | foiz kredit riskiga ergashadi, qolgani shakl qoidasi |

> [!IMPORTANT]
> **17101 bu yerda ham kirmaydi.** U aktiv emas, valyuta pozitsiyasi schoti. Uni qoldirsangiz jami summa buzilmaydi (so'm va valyuta tomoni bir-birini yopadi), lekin **6.1 va 6.2 orasidagi bo'linish** noto'g'ri bo'ladi.

**4-qator, banklar.** Kalit: qaysi bank (mijoz kodi) → reytingi → muddat.

| Reyting | 90 kungacha | 90 kundan ko'p |
|---|---|---|
| AAA … AA− | 20% | 20% |
| A+ … A− | 20% | 30% |
| BBB+ … BBB− | 20% | 50% |
| BB+ … B− | 50% | 100% |
| B− dan past, reytingsiz | 150% | 150% |

### 2.2. Kreditlar (12-qator): 111xx, 123xx–156xx (145 siz)

Hammasi **sof** summada: asosiy qarz − zaxira (xx99). Bitta kredit bo'laklarga bo'linishi mumkin: depozit bilan ta'minlangan qismi 0%, qolgani 100%.

**12.1. Yuridik shaxslar:**

| Qator | Shart | Risk |
|---|---|---|
| а, б | hukumat, MB; xalqaro moliya institutlari | 0% |
| в | **shu bankdagi depozit** bilan ta'minlangan qism | bir valyutada 0%, har xil valyutada 20% |
| г, д | davlat qog'ozi yoki kafolati; oltin bilan | 0% |
| е | bankning garovga birinchi navbat huquqi yo'q | 100% |
| ж | kafolat tashkiloti bilan, 15 mlrd so'mgacha | 50% |
| з | **kichik biznes**: ≤ kapitalning 0,2% va ≤ 15 mlrd so'm | 75% |
| и | yirik qarzdorlar | 100 / 125 / 150% |
| **к** | **qolgan hammasi** | **100%** |
| л | **muammoli** (3–5 sifat sinfi) | zaxira ulushi > 50% → 50; 25–50% → 100; ≤ 25% → 150% |

Sinflar, ustuvorlik tartibi va tekshiruvchi savollari alohida darsda: [07a — Kredit sinfi](07a-kredit-sinfi.md).

> [!TIP]
> Bu jadval **nizom matni**. Amalda bitta kredit hisoblariga qarab ikki qatorga bo'linishi mumkin: muddati kelmagan qismi odatdagi qatorda, to'lanmagan qismi 12.1л da. Har katakning tarkibi bilan: [6-jadval: har bir son qayerdan keladi](katak-yoli.html).

Muammoli kreditda mantiq g'alati ko'rinadi: zaxira ko'p bo'lsa risk **kam**. Sababi: zarar allaqachon zaxiraga olingan, qolgan sof qism kichik va xavfi kamroq.

**12.2. Jismoniy shaxslar:**

| Qator | Shart | Risk |
|---|---|---|
| б, в | depozit bilan; oltin bilan | 0 / 20%; 0% |
| **г** | **ipoteka** | KGN va QYK matritsasi, pastda |
| **д** | **avtokredit** | KGN < 75%: QYK ≤ 50% → 100, aks holda 150; KGN ≥ 75%: 150 / 200% |
| е | o'zini o'zi band qilganlar, daromadi bor, QYK ≤ 50%, ≤ 300 mln so'm | 75% |
| з | boshqa kredit, QYK ≤ 50% | 100% |
| **и** | QYK > 50% yoki **noma'lum** | **150%** |
| л | muammoli | 12.1л kabi |

Ipoteka matritsasi:

| | KGN < 50% | 50–80% | 80–100% | > 100% |
|---|---|---|---|---|
| QYK ≤ 50% | **35%** | 50% | 100% | 150% |
| QYK > 50% yoki noma'lum | 50% | 100% | 150% | 150% |

> [!WARNING]
> **"Noma'lum" eng qimmat javob.** QYK bazada bo'lmasa, kredit 150% ga tushadi. Ma'lumotni to'ldirmagan bank RWA ni oshiradi, ya'ni ko'proq kapital ushlab turadi. Ma'lumot sifati bu yerda to'g'ridan-to'g'ri pul.

### 2.3. Schotning o'zi nega yetmaydi

14901 schotidagi ikki ipoteka: birida KGN 40%, birida 95%. Schot bir xil, risk 35% va 100%. Demak qator uchun schot, **ustun** uchun esa kredit darajasidagi ma'lumot kerak:

| Kerakli ma'lumot | Nima uchun |
|---|---|
| zaxira summasi, sifat sinfi | sof summa, muammoli kreditlar |
| garov turi va bahosi | KGN, depozit va oltin garovi |
| mijozning daromadi va to'lovlari | QYK |
| mijoz turi, kichik biznes belgisi | 12.1 yoki 12.2, 75% qatori |
| kredit turi | ipoteka, avto, boshqa |

> [!NOTE]
> **Ishning holati:** kreditdan boshqa hamma qator etalon bilan mos. Kreditlar jami ham mos, lekin risk ustunlariga aniq bo'lish uchun QYK va har garovning alohida bahosi kerak. Garov va QYK topilmasa, qoidaning "noma'lum" qatori qo'llanadi va bu hisobot izohida yoziladi. Yana bir tuzoq topildi: tayyor "garov bahosi" ustuni **hamma** garov yig'indisi ekan (mashina + sug'urta polisi), shuning uchun avtokredit KGN i sun'iy past chiqqan.

## 3. Balansdan tashqari (9-sinf)

Va'da hali qarz emas. Avval **konversiya koeffitsienti** bilan "qarzga aylanadigan qism" topiladi, keyin risk darajasi qo'yiladi.

| Nima | Schotlar | Koef. |
|---|---|---|
| ochilgan kredit liniyasi, 1 yilgacha | 91809 | 0,2 |
| ochilgan kredit liniyasi, 1 yildan ko'p | 91809 | 0,5 |
| istalgan payt bekor qilinadigan majburiyat | | 0,1 |
| **berilgan kafolat** | **90993** | **1,0** |
| garovga berilgan aktivlar | 94504 | 1,0 |
| kreditni almashtiruvchi akkreditiv | 90944, 90951 | 1,0 / 0,5 |
| savdo akkreditivlari | 90908, 90909, 90916, 90923, 90930, 90937, 90955, 90958 | 0,2 |
| valyuta derivativi (≤1 yil / 1–5 / >5) | 925xx, 927xx | 0,02 / 0,05 / 0,08 |
| foiz derivativi | 925xx, 927xx | 0,005 / 0,01 / 0,02 |

Kafolat depozit bilan ta'minlangan bo'lsa risk 0% yoki 20%, aks holda 100%.

## 4. To'liq kichik misol

O'ylab topilgan bank, mlrd so'm:

| Aktiv | Summa | Nega shu daraja | Risk | RWA |
|---|---|---|---|---|
| kassa 101 | 50 | 1-qator | 0% | 0 |
| MB hisobi 103, so'm | 30 | 3-qator | 0% | 0 |
| A reytingli bankda, 30 kun, 105 | 100 | 4-qator | 20% | 20 |
| davlat obligatsiyasi 107 | 200 | 5а | 0% | 0 |
| ipoteka 149: KGN 60%, QYK 40% | 80 | matritsa | 50% | 40 |
| iste'mol krediti, QYK 45% | 60 | 12.2з | 100% | 60 |
| avtokredit: KGN 80%, QYK 55% | 40 | 12.2д | 200% | 80 |
| korxona krediti 155 | 150 | 12.1к | 100% | 150 |
| bino 165 | 50 | 13а | 100% | 50 |
| nomoddiy aktiv 166 (kapitaldan chegirilgan) | 10 | 14 | 0% | 0 |
| **Balans jami** | **770** | | | **400** |
| kafolat 90993: 40 × 1,0 | 40 | | 100% | 40 |
| kredit liniyasi 91809, 6 oy: 100 × 0,2 | 20 | | 100% | 20 |
| **RWA jami** | | | | **460** |

Kapital 70 bo'lsa: 70 ÷ 460 = **15,2%**. Xuddi shu balansda avtokreditlar QYK ≤ 50% li bo'lsa, ularning RWA si 60, jami 440 va ko'rsatkich 15,9% bo'lardi.

## 5. SQL g'oyasi: ustuvorlik tartibli `CASE`

Bitta kredit bir necha shartga mos kelishi mumkin (muammoli va ipoteka). Shuning uchun tartib muhim: `CASE` birinchi mos shartda to'xtaydi.

```sql
SELECT k.kredit_id, k.sof_qarz,
       CASE
           WHEN k.sifat_sinfi >= 3 AND k.zaxira > k.qarz * 0.50  THEN 50
           WHEN k.sifat_sinfi >= 3 AND k.zaxira > k.qarz * 0.25  THEN 100
           WHEN k.sifat_sinfi >= 3                               THEN 150
           WHEN k.turi = 'IPOTEKA' AND k.qyk <= 50 AND k.kgn < 50   THEN 35
           WHEN k.turi = 'IPOTEKA' AND k.qyk <= 50 AND k.kgn <= 80  THEN 50
           WHEN k.turi = 'IPOTEKA' AND k.qyk <= 50 AND k.kgn <= 100 THEN 100
           WHEN k.turi = 'IPOTEKA' AND k.qyk <= 50                  THEN 150
           WHEN k.turi = 'IPOTEKA' AND k.kgn < 50                   THEN 50
           WHEN k.turi = 'IPOTEKA' AND k.kgn <= 80                  THEN 100
           WHEN k.turi = 'IPOTEKA'                                  THEN 150
           WHEN k.qyk <= 50                                      THEN 100
           ELSE 150                                   -- QYK > 50 yoki NULL
       END AS risk_foiz
FROM jismoniy_kreditlar k
ORDER BY k.kredit_id;
```

`k.qyk <= 50` sharti `NULL` da bajarilmaydi, shuning uchun noma'lum QYK o'zi `ELSE` ga (yoki pastki ipoteka shartlariga) tushadi. Bu tasodif emas, qoida aynan shuni talab qiladi. KGN `NULL` bo'lsa ham ipoteka 150% oladi.

## 6. 5-jadval: hammasi qayerga boradi

5-jadval kapital yetarliligini hisoblaydi va boshqa hamma jadval tayyor bo'lgach quriladi:

| Qism | Schotlar yoki manba |
|---|---|
| **1-daraja asosiy kapital** | aksiya kapitali 30312 + 30318 − 30306 (− 30324), qo'shilgan kapital 30606, zaxira va foyda 30903, 30910, 31203, 31206 |
| undan chegiriladi | nomoddiy aktiv 16600, kechiktirilgan soliq 19931 − 22508, 30909, 10725, 108/158 qismi |
| 1-daraja qo'shimcha | imtiyozli aksiya 30315, 30309 − 30303 (− 30321), 30603, muddatsiz qog'oz 23600 qismi |
| **2-daraja** | subordinar qarz 23700, joriy foyda, standart zaxiralar 17701, 17703, 17705, 29807 (RWA ning 1,25% igacha) |
| **Umumiy risk (maxraj)** | 6 (RWA) + 6б (operatsion) + 6а (valyuta, × 12,5 × 1,2). 6в, 6г, 6д alohida qatorda ko'rsatiladi, yig'indiga kirmaydi: yo'riqnoma "а dan в gacha" deydi |

| Ko'rsatkich | Eng kami |
|---|---|
| 1-daraja asosiy ÷ risk | 4,5% |
| 1-daraja ÷ risk | 6% |
| **Jami kapital ÷ risk** | **8%** |

Ustiga bufer talablari (2,5% va boshqalar) qo'shiladi.

**Nega × 12,5?** 6а natijasi kapital talabi ko'rinishida (× 8%). RWA bilan qo'shish uchun 1 ÷ 0,08 = 12,5 ga ko'paytiriladi. 1,2 topshiriladigan shakl formulasidan olingan.

**Kichik misol** (o'ylab topilgan): I daraja 120, II daraja 30, kredit xavfi 900, operatsion 80, valyuta 20.

| Qadam | Hisob | Natija |
|---|---|---|
| Kapital | 120 + 30 | 150 |
| Risk | 900 + 80 + 20 | 1 000 |
| Jami kapital ÷ risk | 150 ÷ 1 000 | **15%** (eng kami 8%) |
| 1-daraja ÷ risk | 120 ÷ 1 000 | **12%** (eng kami 6%) |

**Uch chegara:** II daraja I darajadan oshmaydi; standart zaxira riskning 1,25% idan ko'p olinmaydi; nomoddiy aktiv I darajaning 10% idan oshgan qismi chegiriladi.

**Leveraj** boshqa tekshiruv: I daraja ÷ jami aktivlar, risk foizlarisiz. Risk foizlari noto'g'ri qo'yilgan bo'lsa ham, bu ko'rsatkich bankning umumiy hajmini ko'rsatadi.

## ❓ Tez-tez chiqadigan savollar

**0% risk "xavf yo'q" deganimi?** MB qoidasi bo'yicha kapital talab qilinmaydi, degani. O'z valyutasidagi davlat qarzi uchun shunday.

**200% nima degani? 100 dan 200 yo'qotib bo'lmaydi-ku.** Bu yo'qotish emas, kapital talabi: 100 lik kreditga 200 × 8% = 16 kapital kerak. 100% li kreditda 8.

**6.1 va 6.2 nega alohida?** Risk qoidasi valyutaga qarab farq qiladi (MB dagi so'm 0%, valyuta 20%), MB valyutadagi kreditlarni alohida kuzatadi.

**17-jadval bilan bog'liqmi?** Jami aktivlar bir manbadan (1-sinf), lekin 17 muddat bo'yicha, 6 esa risk bo'yicha bo'ladi. Shuning uchun 6-jadval 17 dan emas, qoldiq va kreditlardan quriladi.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| RWA = Σ aktiv × risk foizi | Teng summa teng xavf emas |
| 6 = 6.1 (so'm) + 6.2 (valyuta), 17101 kirmaydi | Bo'linish buzilmaydi |
| Qator schotdan, ustun kredit ma'lumotidan | QYK, KGN, sinf, garov |
| Kreditlar sof (zaxira ayirilgan) | Zarar ikki marta sanalmaydi |
| QYK noma'lum → 150% | Ma'lumot yo'qligi qimmat |
| Balansdan tashqari: avval konversiya, keyin risk | Va'da to'liq qarz emas |

## ✍️ O'zingizni tekshiring

1. Ipoteka 90, garov 100, QYK 30%. Risk foizi va RWA?
2. Muammoli kredit: qarz 100, zaxira 60. Sof summa, risk, RWA?
3. Kredit liniyasi 91809: 50, 2 yilga, oddiy korxona. RWA?
4. BB− reytingli bankdagi 105xx dagi 20, muddati 200 kun. RWA?
5. QYK bazada yo'q, iste'mol krediti 10. RWA?

<details markdown="1">
<summary>Javoblar</summary>

1. KGN 90% → 100%. RWA **90**.
2. Sof 40; zaxira ulushi 60% > 50% → 50%. RWA **20**.
3. 50 × 0,5 = 25, × 100% = **25**.
4. 90 kundan ko'p, BB+ … B− → 100%. RWA **20**.
5. 150% → **15**.

</details>

📁 **Haqiqiy SQL:** muallifning yopiq fayllarida (bitta so'rov uch jadvalni birga chiqaradi)

⬅️ [06 — Bozor riski](06-bozor-riski.md) · ➡️ [07a — Kredit sinfi](07a-kredit-sinfi.md)
