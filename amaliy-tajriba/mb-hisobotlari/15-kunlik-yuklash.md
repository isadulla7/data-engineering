# 15 — Kunlik yuklash: job, oylarning yig'ilishi, og'ir so'rovlar

> ⏱️ O'qish: 1,5 soat · 📊 Daraja: o'rta · 🧩 SQL: `INSERT OVERWRITE`, bo'limlar, sana oynasi, yuklash tekshiruvi

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** to'g'ri `SELECT` ni har kuni o'zi ishlaydigan yuklashga aylantirish.

**Qayerda ishlatiladi:** hisobot bir marta qurilmaydi. U har kuni yangi kunni qo'shib borishi, o'tgan kunlarni buzmasligi va yarim yo'lda to'xtasa, qayta ishga tushirilganda dublikat bermasligi kerak.

**Maqsadi:** uch savolga javob berish. Oylar qanday qo'shiladi? Bir yilni birdan qanday yuklaymiz? Server ko'tarmasa nima qilamiz?

**Qaysi schotlardan:** bu dars schotlar haqida emas, hamma hisobot uchun umumiy.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Job** | Jadval bo'yicha o'zi ishga tushadigan vazifa. | Har kuni 07:00 da jiringlaydigan budilnik. |
| **Bo'lim** (partition) | Jadvalning sana bo'yicha alohida saqlanadigan qismi. | Yilnomaning har kuni uchun alohida varaq. |
| **Dinamik almashtirish** | Faqat natijada bor kunlarning varaqlari almashadi. | 5-varaqni yangilab yozdingiz, 1–4 joyida qoldi. |
| **Idempotentlik** | Ikki marta ishlatsa ham natija bitta. | Lift tugmasini 5 marta bosish. |
| **Oyna** | So'rov qaysi kunlarni qayta hisoblashi. | "Oxirgi ikki oy". |
| **Bo'limni kesish** (pruning) | Kerak bo'lmagan varaqlarni umuman ochmaslik. | Noyabrni izlab, yanvar papkasini ochmaysiz. |

---

## 1. Oylar qanday qo'shiladi

```sql
INSERT /*+ SET_VAR(dynamic_overwrite = true) */ OVERWRITE hisobot
SELECT ...
WHERE report_date >= DATE_TRUNC('month', CURRENT_DATE() - INTERVAL 1 MONTH)
  AND report_date <  CURRENT_DATE() + INTERVAL 1 DAY;
```

Har kuni **joriy va oldingi oy** qayta hisoblanadi. Qolgan oylarga tegilmaydi, shuning uchun ular yig'ilib boradi:

| Job ishlagan kun | Qayta hisoblanadi | Jadvalda nima bor |
|---|---|---|
| 15-yanvar | dekabr, yanvar | dekabr, yanvar |
| 28-fevral | yanvar, fevral | dekabr, yanvar, fevral |
| 10-mart | fevral, mart | dekabr, yanvar, fevral, mart |
| ... | ... | ... |
| 20-dekabr | noyabr, dekabr | 13 oy |

**Nega oldingi oy ham?** Oy yopilgandan keyin ham tuzatishlar kiradi: kechikkan provodka, kredit sinfining o'zgarishi. Oldingi oy bir oy davomida yangilanib turadi, keyin qotadi.

> [!CAUTION]
> **`dynamic_overwrite` siz bu so'rov xavfli.** Oddiy `OVERWRITE` butun jadvalni o'chirib, o'rniga faqat natijani yozadi: ikki oy qoladi, qolgan yil yo'qoladi. Birinchi marta ishlatishdan oldin oylar sonini yozib oling, keyin solishtiring.

Eslab qoling: oyna oldingi oydan eskisini **tuzatmaydi**. Qoida o'zgarsa (masalan, boshqa ustun tanlansa), eski oylarni bir marta alohida qayta yuklash kerak.

## 2. Uch xil yuklash, uch xil vazifa

| Variant | Oyna | Qachon |
|---|---|---|
| **Kunlik** | joriy + oldingi oy | har kuni, job orqali |
| **Oyma-oy** | 12 ta alohida `INSERT`, har biri bitta oy | tarixni birinchi yuklash, server kuchsiz bo'lsa |
| **Bitta `INSERT`** | oxirgi 12 oy | qoida o'zgarganda, server ko'tarsa |

Uchalasining **mantig'i bir xil**, faqat oynasi boshqa. Shuning uchun uchta alohida fayl yozib yurmang: bittasini yozib, oynasini almashtiring. Aks holda bir oydan keyin kunlik yuklash tuzatilgan, yillik esa eski bo'lib qoladi.

Uchalasi bir xil natija berishini isbotlash oson: kichik sinov ma'lumotida uchalasini yuklab, qatorma-qator solishtiring. Farq 0 bo'lishi shart.

```mermaid
flowchart TD
    A["Eski oylarni qayta yuklash kerak"] --> B["Bitta INSERT, 12 oy"]
    B --> C{"Ishladimi?"}
    C -->|"ha"| T["Tekshiruv selecti"]
    C -->|"xotira yetmadi<br/>yoki server to'xtadi"| D["Oyma-oy, 12 ta INSERT"]
    D --> T
    T --> E["Keyin faqat kunlik job"]
```

> [!WARNING]
> Ikki variantni **bir vaqtda** ishga tushirmang. Ikkalasi bitta bo'limlarni yozadi va serverga ikki barobar yuk tushadi.

## 3. Og'ir so'rovni yengillashtirish

Bir yillik kunlik qoldiqlar yuzlab million qator bo'lishi mumkin. Ta'siri kattasidan boshlab:

**1) Kerak bo'lmagan kunlarni o'qimang.** Bo'limni kesish ishlashi uchun shart to'g'ridan-to'g'ri bo'lim ustunida va oldindan hisoblanadigan qiymat bilan turishi kerak.

| Shart | Kesiladimi? |
|---|---|
| `kun >= DATE '2026-11-01'` | ha |
| `kun >= DATE_TRUNC('month', CURRENT_DATE() - INTERVAL 1 MONTH)` | ha |
| `kun IN (SELECT kun FROM sanalar)` | har doim ham emas |
| `DATE_FORMAT(kun, '%Y-%m') = '2026-11'` | odatda yo'q |

Shuning uchun `JOIN` bilan sanalar cheklangan bo'lsa ham, katta jadvalga oddiy sana sharti **qo'shimcha** yoziladi. Bu takror emas, serverga ishora.

**2) Erta yig'ing.** Avval `GROUP BY` bilan million qatorni bir necha yuzga tushiring, keyin boshqa jadvallarga ulang.

**3) Bir jadvalni bir marta o'qing.** Kassa, davlat qog'ozi va aktiv uchun uch marta emas, bir marta o'qib, `SUM(CASE WHEN …)` bilan ustunlarga bo'ling.

**4) Faqat keyin sozlamalar.** Xotira chegarasi, bir vaqtdagi oqimlar soni, kutish vaqti. Oqimlarni kamaytirish so'rovni sekinlashtiradi, lekin xotira cho'qqisini pasaytiradi.

**Server to'xtab qolsa** ("host is down" kabi xabar):

1. Darrov qayta bosmang. Serverlar tiklanganini kichik `SELECT` bilan tekshiring.
2. Jadvalda nima qolganini ko'ring: qaysi oylar bor, qatorlar to'liqmi.
3. Oynani kichraytiring (yil → chorak → oy).
4. Sababni isbotlamasdan "shu so'rov yiqitdi" demang. Bir vaqtda boshqalar ham ishlagan bo'lishi mumkin.

## 4. Yuklash tartibi

Hisobot boshqa hisobotdan o'qisa, ular **avval** yangilanishi kerak:

```mermaid
flowchart LR
    Q["kunlik qoldiq,<br/>portfel"] --> A17["17"]
    Q --> A18["18"]
    Q --> D["3-jadval"]
    Q --> K["6а, 6б, 6"]
    K --> K5["5"]
    A17 --> L["16.2, 16.3, 16.5"]
    A18 --> L4["16.4, 16.6"]
    L --> R["16.1"]
    L4 --> R
    A17 --> B["barqarorlik<br/>ko'rsatkichlari"]
    A18 --> B
    D --> B
    K5 --> B
```

Tartib buzilsa xato chiqmaydi: so'rov kechagi sonlar bilan jimgina ishlaydi. Shuning uchun job vositasida (masalan, Airflow) bu strelkalar bog'liqlik sifatida yoziladi.

## 5. Yuklangandan keyin: bitta tekshiruv selecti

Shaklda 46 qator bo'lsa, har kunda aniq 46 ta bo'lishi kerak:

```sql
SELECT DATE_TRUNC('month', report_date)                    AS oy,
       COUNT(DISTINCT report_date)                         AS kunlar,
       COUNT(*)                                            AS qatorlar,
       COUNT(DISTINCT report_date) * 46 - COUNT(*)         AS yetishmaydi,
       MAX(report_date)                                    AS oxirgi_kun
FROM hisobot
GROUP BY 1
ORDER BY 1;
```

| Natija | Ma'nosi |
|---|---|
| `yetishmaydi` = 0 | qatorlar to'liq |
| musbat | qaysidir kunda qator tushib qolgan |
| manfiy | takror yuklangan |
| `kunlar` manbadagidan kam | ba'zi kunlar umuman yuklanmagan |

Qator bor, lekin ichi bo'sh bo'lishi ham mumkin. Shuning uchun ikkinchi savol: qaysi qatorda `amount IS NULL`?

## 6. Manbani almashtirish

Xom qatlamdan (raw) o'qilayotgan jadvalni tozalangan qatlamga (silver) o'tkazish kerak bo'ldi. Tartib:

1. Ikki jadval ustunlarini moslang. Nomlari boshqa bo'lishi mumkin.
2. **Kalit nimani anglatishini** tekshiring. "Qator raqami" deb o'ylangan ustun aslida shartnoma raqami bo'lib chiqishi mumkin, unda "dublikat" deb topganingiz dublikat emas.
3. Jadvallarni emas, **hisobot qatorini** ikki manbadan hisoblab solishtiring, hamma oy uchun.
4. Farq mayda bo'lsa (yaxlitlash), almashtiring. Eski faylni saqlab qo'ying.

## 7. Dvigatelning g'alati qiliqlari

Mantiq to'g'ri, natija noto'g'ri bo'lgan haqiqiy holatlar:

| Ko'rinishi | Yechim |
|---|---|
| `keys` nomli `WITH` bloki sintaksis xatosi berdi | bu band qilingan so'z, blokka boshqa nom qo'ying |
| Yolg'iz ishlagan `MAX(CASE WHEN qator = 54 …)` bloki boshqa jadvalga ulanganda NULL qaytardi | har qatorni `WHERE qator = 54` bilan alohida blokda o'qing |
| Oxiridagi `LEFT JOIN` ba'zi oylarda qiymatni yo'qotdi | tuzatishni `UNION ALL` + `SUM` bilan qo'shing |
| Katalogdan ustunlar ro'yxati osilib qoldi | sxema va jadval nomini tenglik (`=`) bilan bering |

Umumiy usul: bloklarni **bittalab** ishga tushiring va qaysi qadamda son yo'qolganini toping. Sababini bilmasangiz ham, qaysi yozuv ishlashini bilib olasiz.

## ❓ Tez-tez chiqadigan savollar

**Job bir hafta ishlamasa, kunlar yo'qoladimi?** Yo'q. Oyna ikki oyni qamraydi, keyingi ishga tushishda o'tkazib yuborilgan kunlar ham hisoblanadi. Ikki oydan ko'p to'xtasa, yo'qoladi.

**Nega hamma yilni har kuni yuklamaymiz?** Og'ir va keraksiz: eski oylar o'zgarmaydi. Yana bir xavfi bor: manba keyinroq o'zgargan bo'lsa, topshirilgan hisobot ham jimgina o'zgarib ketadi.

**Joriy oy soni har kuni o'zgaradi, bu to'g'rimi?** Ha. Har kunning o'z qatori bor, oyning oxirgi kuni oylik hisobot bo'ladi.

**Sanani SQL ga qo'lda yozsam bo'ladimi?** Kunlik yuklashda yo'q. Ertaga kimdir uni o'zgartirishi kerak bo'ladi va bir kuni unutiladi.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Dinamik almashtirish + ikki oylik oyna | oylar o'zi yig'iladi, dublikat bo'lmaydi |
| Bitta mantiq, oynasi boshqa | variantlar bir-biridan uzoqlashmasin |
| Sana sharti katta jadvalning o'zida | keraksiz bo'limlar o'qilmasin |
| Avval manbalar, keyin hisobot | kechagi son jimgina o'tib ketmasin |
| Har yuklashdan keyin qatorlarni sanash | "xatosiz tugadi" to'liq degani emas |

## ✍️ O'zingizni tekshiring

1. Jadvalda yanvar–oktabr bor. Kunlik job 5-dekabrda ishladi (noyabrda umuman ishlamagan). Endi qaysi oylar bor?
2. Shu job `dynamic_overwrite` siz ishlasa-chi?
3. Oyda 21 kun, 960 qator, shaklda 46 qator. `yetishmaydi` nechaga teng, bu nima degani?
4. Martdagi qoidani dekabrda tuzatdingiz va kunlik jobni yangiladingiz. Mart sonlari o'zgaradimi?

<details markdown="1">
<summary>Javoblar</summary>

1. **Yanvar–dekabr**: oyna noyabr va dekabrni oladi.
2. Faqat **noyabr va dekabr** qoladi.
3. 21 × 46 = 966; 966 − 960 = **6** ta qator yetishmaydi.
4. **Yo'q**. Mart oynadan tashqarida, uni bir marta alohida qayta yuklash kerak.

</details>

⬅️ [14 — Muddatni manbadan olish](14-muddat-manbasi.md) · ➡️ [16 — Farq sababini topish](16-farq-sababi.md)
