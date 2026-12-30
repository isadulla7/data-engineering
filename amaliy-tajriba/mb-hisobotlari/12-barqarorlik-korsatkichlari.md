# 12 — Moliyaviy barqarorlik ko'rsatkichlari

> ⏱️ O'qish: 1,5 soat · 📊 Daraja: o'rta · 🧩 SQL: yillikka keltirish, o'rtacha uchun nuqtalar ro'yxati, bir necha manbani bitta qatorga yig'ish

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** bankning sog'lig'ini **12 ta nisbat** bilan ko'rsatadigan jadval. Shifokor bemorning harorati, bosimi va yurak urishini o'lchagandek, bu jadval kapital, muammoli kreditlar, foyda, likvidlik va valyutani o'lchaydi.

**Qayerda ishlatiladi:** MB hamma bankni bir xil o'lchov bilan solishtiradi. Bank rahbariyati ham birinchi bo'lib shu sonlarga qaraydi.

**Maqsadi:** katta hisobotlarni o'qimasdan, bitta sahifada "bankda muammo bormi va qayerda?" degan savolga javob berish.

**Nega bu dars muhim:** jadvalning deyarli hech bir soni yangi emas. Ular [5-jadval](07-rwa.md), [17](03-aktivlar-17.md) va [18-jadval](04-majburiyatlar-18.md), [6а](../w-crs055c/01-valyuta-riski.md) va [3-jadval](02-daromad-va-foiz.md)dan keladi. Oldingi darslardagi xato shu yerda ko'rinadi.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Surat va maxraj** | Kasrning tepasi va pasti. | 3 / 12: 3 surat, 12 maxraj. |
| **ROA** (aktivlar rentabelligi) | Bankdagi har 100 so'm aktiv bir yilda necha so'm foyda keltiradi. | 100 mln lik do'kon yiliga 3 mln foyda beradi: 3%. |
| **ROE** (kapital rentabelligi) | Egalarining har 100 so'm puli bir yilda necha so'm foyda keltiradi. | Do'konga o'zingiz 20 mln qo'ygansiz, qolgani qarz. 3 mln foyda sizga 15% bo'ladi. |
| **Yillikka keltirish** | Bir necha oylik foydani 12 oylikka aylantirish. | 3 oyda 30 topdingiz. Shu tezlikda yiliga 120. |
| **Davr uchun o'rtacha** | Bir kunlik emas, davr davomidagi odatiy qoldiq. | Yozda 5 kun mehmon keldi. "Uyda necha kishi yashaydi?" degan savolga o'sha kungi son javob emas. |
| **Foizli marja** | Olingan foiz − to'langan foiz. | 24% ga berdik, 16% ga oldik: 8% bizniki. |
| **Yalpi daromad** | Foizli marja + foizsiz daromad (komissiya, valyuta va boshqalar). | |

---

## 1. O'n ikki nisbat bir qarashda

| № | Nisbat | Surat | Maxraj | Yaxshi tomoni |
|---|---|---|---|---|
| 1 | Kapital yetarliligi | regulyativ kapital | RWA | katta |
| 2 | I darajali kapital yetarliligi | I darajali kapital | RWA | katta |
| 3 | Muammoli kredit, zaxirasi ayrilgan | muammoli kredit − zaxira | xususiy kapital | kichik |
| 4 | Muammoli kreditlar ulushi | muammoli kredit | jami kredit | kichik |
| 5 | ROA | soliqqacha foyda, **yillik** | aktivlar, **o'rtacha** | katta |
| 6 | ROE | sof foyda, **yillik** | xususiy kapital, **o'rtacha** | katta |
| 7 | Marja ulushi | foizli marja | yalpi daromad | — |
| 8 | Xarajat ulushi | foizsiz xarajat | yalpi daromad | kichik |
| 9 | Likvid aktivlar ulushi | likvid aktivlar | jami aktiv | katta |
| 10 | Qisqa qarzni qoplash | likvid aktivlar | 1 yilgacha majburiyat | katta |
| 11 | Kapital ulushi | xususiy kapital | jami aktiv | katta |
| 12 | Valyuta pozitsiyasi | ochiq pozitsiya, modul | xususiy kapital | kichik |

Pastida likvid aktivlarning o'zi turlari bo'yicha ochiladi: kassa, Markaziy bankdagi pul, banklardagi pul, davlat qog'ozlari, boshqa qog'ozlar.

> [!NOTE]
> **Soliqqacha va sof foydani adashtirmang.** ROA da soliq to'langunga qadar foyda, ROE da sof foyda turadi. Mantig'i: aktiv hamma uchun ishlaydi (egasi ham, davlat ham), kapitaldan esa egasiga soliqdan keyingi qismi qoladi.

## 2. Har son qayerdan

```mermaid
flowchart LR
    B["Kunlik qoldiqlar"] --> A1["aktiv, kapital,<br/>jami kredit"]
    B --> LQ["likvid aktivlar"]
    P["Kredit portfeli<br/>(faqat sinfi)"] --> N["muammoli kreditlar"]
    B --> N
    T5["5-jadval"] --> C["kapital, RWA"]
    T3["3-jadval"] --> D["foyda, marja, xarajat"]
    T17["17-jadval"] --> LQ
    T18["18-jadval"] --> Q["1 yilgacha majburiyat"]
    T6A["6а"] --> F["valyuta pozitsiyasi"]
    A1 --> R["12 ta nisbat"]
    LQ --> R
    N --> R
    C --> R
    D --> R
    Q --> R
    F --> R
```

| Ko'rsatkich | Qaysi schotlardan | Izoh |
|---|---|---|
| Jami aktiv | 1-sinf | ishorasi teskari olinadi, [1-dars](01-schotlar-rejasi.md) |
| Xususiy kapital | 3, 4 va 5-sinf | 4 − 5 shu yilning hali taqsimlanmagan foydasi |
| Jami kredit | 111, 123–157 (145 dan tashqari), `…99` siz | zaxira **ayrilmagan** summa |
| Muammoli kredit | shu schotlar, lekin 3, 4, 5-sinf kreditlariniki | brutto: `…99` siz, sof: `…99` bilan |
| Regulyativ kapital, I daraja, RWA | [5-jadval](07-rwa.md) | tayyor qatorlar |
| Marja, yalpi daromad, xarajat, foyda | 4xxxx, 5xxxx, [3-jadval](02-daromad-va-foiz.md) | yil boshidan yig'indi |
| Likvid aktivlar | 101, 103, 105, 107, 118 | muddat kerak bo'lgani: banklardagi pul |
| 1 yilgacha majburiyat | 2-sinf, [18-jadval](04-majburiyatlar-18.md) | muddatsiz ham kiradi |
| Valyuta pozitsiyasi | 17101, 925xx, 927xx, [6а](../w-crs055c/01-valyuta-riski.md) | ishorasiz |

> [!IMPORTANT]
> **Summa balansdan, belgi portfeldan.** Kreditlar ro'yxatidan faqat bitta narsa olinadi: qaysi kredit muammoli. Summa esa o'sha kreditning hisob qoldiqlaridan yig'iladi. Shunda jami kredit balansga tiyinigacha teng chiqadi va ikki manba orasida farq qidirilmaydi.

## 3. Kichik bank misolida boshidan oxirigacha

Hamma son o'ylab topilgan, mln so'm. Sana: 30-noyabr.

| Berilgan | Summa | | Berilgan | Summa |
|---|---|---|---|---|
| Regulyativ kapital | 1 440 | | Foizli marja | 480 |
| I darajali kapital | 1 200 | | Foizsiz daromad | 320 |
| RWA | 9 600 | | Foizsiz xarajat | 440 |
| Jami aktiv | 10 000 | | Soliqqacha foyda, 11 oy | 275 |
| Xususiy kapital | 1 500 | | Sof foyda, 11 oy | 220 |
| Jami kredit | 7 000 | | Likvid aktivlar | 2 000 |
| Muammoli kredit | 350 | | 1 yilgacha majburiyat | 4 000 |
| ularning zaxirasi | 130 | | Valyuta pozitsiyasi | −45 |

| № | Hisob | Natija |
|---|---|---|
| 1 | 1 440 / 9 600 | **15,00%** |
| 2 | 1 200 / 9 600 | **12,50%** |
| 3 | (350 − 130) / 1 500 | **14,67%** |
| 4 | 350 / 7 000 | **5,00%** |
| 5 | (275 × 12 / 11) / 9 125 = 300 / 9 125 | **3,29%** |
| 6 | (220 × 12 / 11) / 1 379,17 = 240 / 1 379,17 | **17,40%** |
| 7 | 480 / (480 + 320) | **60,00%** |
| 8 | 440 / 800 | **55,00%** |
| 9 | 2 000 / 10 000 | **20,00%** |
| 10 | 2 000 / 4 000 | **50,00%** |
| 11 | 1 500 / 10 000 | **15,00%** |
| 12 | 45 / 1 500 | **3,00%** |

9 125 va 1 379,17 qayerdan chiqdi? Bu jadvaldagi yagona yangi hisob, keyingi ikki bo'lim shu haqida.

## 4. Foydani yillikka keltirish

3-jadvaldagi foyda **yil boshidan** yig'iladi: yanvarda kichik, dekabrda katta. To'g'ridan-to'g'ri aktivga bo'lsak, yanvar oyida har bank yomon ko'rinadi. Shuning uchun foyda yillikka aylantiriladi:

> yillik foyda = yil boshidan foyda × 12 / o'tgan oylar soni

| Sana | Yil boshidan foyda | O'tgan oylar | Yillik |
|---|---|---|---|
| 31-yanvar | 25 | 1 | 25 × 12 / 1 = **300** |
| 30-iyun | 150 | 6 | 150 × 12 / 6 = **300** |
| 30-noyabr | 275 | 11 | 275 × 12 / 11 = **300** |

Bank bir tekis ishlasa, natija hamma oyda bir xil chiqadi. Demak oylarni solishtirish mumkin bo'ladi.

**Oy o'rtasida-chi?** Hisobot har kuni yuklansa, 15-noyabrda "11 oy o'tdi" deyish noto'g'ri. Oyning o'tgan qismi olinadi:

- 15-noyabr: 10 ta to'liq oy + 15/30 = **10,5** oy;
- oyning **oxirgi ish kuni**: to'liq oy. Agar 30-noyabr yakshanba bo'lsa, 28-noyabr juma kuni ham 11 deb olinadi, chunki shu oyda boshqa foyda yozilmaydi.

```sql
SELECT kun,
       foyda_ytd,
       ROUND(oy_soni, 4)                    AS oy_soni,
       ROUND(foyda_ytd * 12 / oy_soni, 2)   AS yillik_foyda
FROM (
    SELECT d.kun,
           d.foyda_ytd,
           MONTH(d.kun) - 1
             + CASE WHEN d.keyingi_ish_kuni >= DATE_ADD(DATE_TRUNC('month', d.kun), INTERVAL 1 MONTH)
                    THEN 1
                    ELSE DAY(d.kun) / DAY(LAST_DAY(d.kun))
               END AS oy_soni
    FROM foyda_kunlari d
) x
ORDER BY kun;
```

`keyingi_ish_kuni` keyingi oyda bo'lsa, demak bugun oyning oxirgi ish kuni. Bayramlar ro'yxati kerak emas: qoldiqlar jadvalida bor kunlarning o'zi ish kunlari.

## 5. O'rtacha: qaysi kunlar olinadi

Maxrajda bir kunlik qoldiq emas, davr o'rtachasi turadi. Sababi: foyda butun davr davomida topilgan, aktiv esa davr boshida kichikroq edi.

**Oddiy oy.** O'tgan yilning 31-dekabri va shu yilning hamma oy oxirlari:

| Nuqta | 31.12 | yan | fev | mar | apr | may | iyn | iyl | avg | sen | okt | noy |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Aktiv | 8 400 | 8 500 | 8 600 | 8 800 | 8 900 | 9 000 | 9 200 | 9 300 | 9 400 | 9 600 | 9 800 | 10 000 |
| Kapital | 1 290 | 1 300 | 1 310 | 1 330 | 1 340 | 1 350 | 1 380 | 1 400 | 1 420 | 1 450 | 1 480 | 1 500 |

12 ta nuqta. Aktiv yig'indisi 109 500, o'rtachasi 109 500 / 12 = **9 125**. Kapital yig'indisi 16 550, o'rtachasi **1 379,17**.

**Chorak oxiri.** Bizdan oldin topshirilgan hisobotlarda mart, iyun, sentabr va dekabr oxirida faqat **chorak oxirlari** olingan ekan:

| 30-sentabr uchun | Nuqtalar | O'rtacha aktiv |
|---|---|---|
| hamma oylar bilan | 10 ta | 89 700 / 10 = 8 970 |
| faqat chorak oxirlari | 31.12, 31.03, 30.06, 30.09 | 36 000 / 4 = **9 000** |

> [!WARNING]
> **Bu qoida hujjatdan emas, solishtirishdan topilgan.** Oddiy oylarda farq 0 edi, faqat mart, iyun va sentabrda chiqardi. "Farq qaysi oylarda?" degan savol sababni ko'rsatdi. Bunday qoidani SQL ga yozish mumkin, lekin tekshiruvchidan **tasdiqlatib olish** shart.

Bu qoida SQL da "nuqtalar ro'yxati" orqali yoziladi. Avval qaysi sana uchun qaysi kunlar kerakligi yig'iladi, keyin qoldiq ulanadi:

```sql
WITH
-- Har oyning qoldiq bor oxirgi kuni
oy_oxirlari AS (
    SELECT MAX(kun) AS kun
    FROM kunlik_jami
    GROUP BY DATE_TRUNC('month', kun)
),
-- Har hisobot sanasi uchun kerakli kunlar
nuqtalar AS (
    SELECT s.report_date, o.kun
    FROM hisobot_sanalari s
    JOIN oy_oxirlari o
      ON o.kun >= DATE_SUB(DATE_TRUNC('year', s.report_date), INTERVAL 1 MONTH)
     AND o.kun <  DATE_TRUNC('month', s.report_date)
    WHERE s.chorak_oxiri = 0
       OR MONTH(o.kun) IN (3, 6, 9, 12)
    UNION ALL
    SELECT report_date, report_date
    FROM hisobot_sanalari
)
SELECT n.report_date,
       COUNT(*)                 AS nuqta_soni,
       ROUND(AVG(k.aktiv), 2)   AS ortacha_aktiv,
       ROUND(AVG(k.kapital), 2) AS ortacha_kapital
FROM nuqtalar n
JOIN kunlik_jami k ON k.kun = n.kun
GROUP BY n.report_date
ORDER BY n.report_date;
```

Natija:

| report_date | nuqta_soni | ortacha_aktiv | ortacha_kapital |
|---|---|---|---|
| 30-sentabr | 4 | 9 000 | 1 362,5 |
| 30-noyabr | 12 | 9 125 | 1 379,17 |

**Nega `o.kun < oy boshi` va alohida `UNION ALL`?** Hisobot sanasi oy o'rtasi bo'lishi mumkin. Shu oydan faqat hisobot kunining o'zi kiradi, oldingi oylardan esa oxirgi kunlari.

## 6. Muammoli kreditlar: qaysi ustun?

Portfelda bitta kreditga **ikki xil** sinf yozilgan bo'lishi mumkin. Masalan, biri eski usulda qo'yilgan, ikkinchisi nizom bo'yicha hisoblangan. Ular orasidagi farq bir necha barobar bo'lib chiqishi mumkin.

O'ylab topilgan misol:

| Kredit | Qarz | Zaxira | 1-ustun | 2-ustun |
|---|---|---|---|---|
| A | 200 | 80 | 4 | 4 |
| B | 150 | 50 | 3 | 3 |
| C | 900 | 90 | 2 | **3** |
| **Muammoli jami** | | | **350** | **1 250** |

Jami kredit 7 000 bo'lsa, ulush 5% yoki 17,9%. Bitta savolga ikki javob.

Nima qilinadi:

1. Farqni kredit darajasida chiqaring: qaysi kreditlar faqat ikkinchi ustunda muammoli.
2. Bir hisobot to'plamida **bitta** ustun ishlating. 6-jadval bir ustundan, bu jadval ikkinchisidan olinsa, ular bir-biriga zid bo'ladi.
3. Qaror kimniki ekanini yozib qo'ying. Bizda 6-jadval bilan bir xil ustun tanlandi, natijada oldingi hisobotdan katta farq chiqdi va sababi izohga yozildi.

> [!CAUTION]
> "Oldingi hisobotga yaqinroq chiqadi" ustun tanlash uchun sabab emas. Batafsil: [7a-dars, 4-bo'lim](07a-kredit-sinfi.md).

## 7. Manbalarda bir xil kun bo'lmasa

Beshta manba bor va har birining oxirgi kuni boshqa bo'lishi mumkin: qoldiqlar 29-mayda, 5-jadval 28-mayda tugaydi. Oddiy `JOIN ... ON report_date = report_date` ishlatilsa, 5-jadvaldan keladigan qatorlar bo'sh qoladi.

Yechim: har manba uchun **shu oy ichidagi, hisobot sanasidan oshmaydigan oxirgi kun** olinadi.

```sql
SELECT s.report_date,
       MAX(CASE WHEN m.manba = 'QOLDIQ'  THEN m.kun END) AS qoldiq_kuni,
       MAX(CASE WHEN m.manba = 'KAPITAL' THEN m.kun END) AS kapital_kuni
FROM hisobot_sanalari s
JOIN manba_kunlari m
  ON m.kun >= DATE_TRUNC('month', s.report_date)
 AND m.kun <= s.report_date
GROUP BY s.report_date
ORDER BY s.report_date;
```

Shart "shu oy ichida" bo'lishi kerak. Aks holda noyabrda 5-jadval umuman yuklanmagan bo'lsa, oktabr soni jimgina o'tib ketadi. Bo'sh katak xatoni ko'rsatadi, eski son yashiradi.

## 8. Bir yildan qisqa majburiyatlar

10-nisbat maxraji 18-jadvaldan olinadi: muddatsizdan 365 kungacha hamma savatlar yig'indisi. Bu yerda jami to'g'ri bo'lib, faqat **muddat** farq berishi mumkin. Uchta eng ko'p uchragan sabab:

| Sabab | Nima bo'ladi |
|---|---|
| Olingan kredit grafik bo'yicha emas, shartnoma oxiriga qo'yilgan | bir yil ichida to'lanadigan qismi 1 yildan uzoqqa o'tib ketadi |
| Kunlar oxirgi ish kunidan yoki oyning kalendar oxiridan sanalgan | 365-kun chegarasidagi katta depozit u yoqdan bu yoqqa o'tadi |
| Muddati topilmagan summa "muddatsiz"ga tushgan | qisqa qarz sun'iy ko'payadi |

Har biri qanday yechiladi: [14-dars, muddatni manbadan olish](14-muddat-manbasi.md).

## ❓ Tekshiruvchi beradigan savollar

**ROA nega o'tgan oydan tushdi, foyda oshgan-ku?** Yil boshidan foyda har oy oshadi. Yillikka keltirilgani esa shu oyda odatdagidan kam topilganda tushadi. Maxraj ham o'sadi.

**ROA da nega sof foyda emas?** Shaklning o'zida "soliq to'langunga qadar" deb yozilgan. Sof foyda ROE da.

**Kapital qatori nega 5-jadvaldagidan boshqa?** Bu ikki xil kapital. Xususiy kapital balansdan (3, 4, 5-sinf), regulyativ kapital esa MB qoidasi bo'yicha qo'shish va ayirishlar bilan chiqadi.

**Jami kredit nega balansdagi kreditdan katta?** Balansda zaxira ayrilgan (sof), bu yerda ayrilmagan (brutto).

**Likvid aktivga banklardagi pulning hammasi kiradimi?** Yo'q, faqat 30 kungacha qaytadigani. Uzoq muddatga qo'yilgan pulni ertaga olib bo'lmaydi.

**Valyuta pozitsiyasi nega musbat?** Nisbatga kattaligi kerak, tomoni emas. Shuning uchun modul olinadi.

**Bitta nisbat bo'sh chiqdi, nima qilay?** Maxrajini tekshiring: `NULLIF(…, 0)` nolga bo'linishda bo'sh qaytaradi. Keyin o'sha manbada shu oy uchun kun bor-yo'qligiga qarang.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Surat davr bo'yicha bo'lsa, maxraj ham o'rtacha | foyda 11 oylik, aktiv bir kunlik bo'lsa, solishtirib bo'lmaydi |
| Foyda × 12 / o'tgan oylar | oylarni bir-biri bilan solishtirish uchun |
| Summa balansdan, belgi portfeldan | jami har doim balansga teng |
| Bitta to'plamda bitta sinf ustuni | jadvallar bir-biriga zid bo'lmasin |
| Manba kuni = shu oy ichidagi oxirgi kun | oy oxiri dam olish kuniga tushadi |
| Topilgan qoida hujjatda bo'lmasa, tasdiqlating | solishtirish qoidani ko'rsatadi, lekin asos bo'la olmaydi |

## ✍️ O'zingizni tekshiring

1. 31-mart, yil boshidan sof foyda 45. Yillik foyda qancha?
2. 10-aprel, yil boshidan foyda 50. O'tgan oylar soni va yillik foyda?
3. 31.12 da aktiv 100, yanvar 110, fevral 120, mart 130. Fevral oxiri uchun o'rtacha? Mart oxiri uchun, chorak qoidasi bilan?
4. Muammoli kredit 80, zaxirasi 30, jami kredit 1 000, kapital 200. 3- va 4-nisbat?
5. Kapital 5-jadvalda faqat 30-oktabrgacha bor. 30-noyabr qatorida nima ko'rinishi kerak?

<details markdown="1">
<summary>Javoblar</summary>

1. 45 × 12 / 3 = **180**.
2. 3 + 10/30 = **3,3333** oy; 50 × 12 / 3,3333 = **180**.
3. Fevral: (100 + 110 + 120) / 3 = **110**. Mart: faqat 31.12 va 31.03, (100 + 130) / 2 = **115**.
4. 3-nisbat (80 − 30) / 200 = **25%**; 4-nisbat 80 / 1 000 = **8%**.
5. **Bo'sh** (NULL). Oktabr sonini ko'chirish xatoni yashiradi.

</details>

⬅️ [11 — Kredit modeli](11-kredit-modeli.md) · ➡️ [13 — Xodimlar, filiallar, mijozlar](13-xodim-filial-mijoz.md)
