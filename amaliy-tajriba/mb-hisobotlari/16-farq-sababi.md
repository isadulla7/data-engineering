# 16 — Farq sababini topish: jami farqdan bitta hisobgacha

> ⏱️ O'qish: 1,5 soat · 📊 Daraja: o'rta · 🧩 SQL: `FULL JOIN`, farq ulushi, oylar bo'yicha naqsh

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** sizning hisobotingiz oldin topshirilgan hisobot (bu darsda **namuna**) bilan teng chiqmaganda, sababni topish usuli.

**Qayerda ishlatiladi:** ish vaqtining kattaroq qismi SQL yozishga emas, "nega 30 mlrd farq?" degan savolga ketadi.

**Maqsadi:** har farqqa **isbotlangan** sabab topish. "Yaxlitlash bo'lsa kerak" degan javob qabul qilinmaydi.

**Qaysi schotlardan:** hammasidan. Usul bitta: jami → qator → hisob → bitta mijoz yoki kredit.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Namuna** | Solishtiriladigan, oldin topshirilgan hisobot. | Kitob oxiridagi javoblar. Ular ham ba'zan xato. |
| **Naqsh** | Farq qaysi oylarda va qaysi qatorlarda takrorlanishi. | Faqat dushanba kunlari kechikadigan avtobus. |
| **Dalil** | Sababni qo'llaganda farq yo'qolishi. | Kalit eshikni ochdi, demak shu kalit. |
| **Moslashtirib yuborish** | Sababsiz, faqat son teng chiqsin deb qoida o'zgartirish. | Javobga qarab masalani "yechish". |

---

## 1. Yuqoridan pastga

```mermaid
flowchart TD
    A["Jami farq"] --> B["Qaysi qator?"]
    B --> C["Qaysi oylarda?"]
    C --> D["Qaysi hisoblar?"]
    D --> E["Qaysi kredit yoki mijoz?"]
    E --> F["Faraz: nega?"]
    F --> G{"Farazni hamma oyga<br/>qo'llasa, farq yo'qoladimi?"}
    G -->|"ha"| H["Sabab topildi, izoh yozing"]
    G -->|"faqat bitta oyda"| F
```

Birinchi so'rov: qatorlarni farq kattaligi bo'yicha tartiblash. Odatda ikki-uch qator butun farqni beradi.

```sql
SELECT COALESCE(b.qator, n.qator)                                AS qator,
       COALESCE(n.summa, 0)                                      AS namuna,
       COALESCE(b.summa, 0)                                      AS biz,
       COALESCE(b.summa, 0) - COALESCE(n.summa, 0)               AS farq,
       ROUND(ABS(COALESCE(b.summa, 0) - COALESCE(n.summa, 0)) * 100
             / NULLIF(SUM(ABS(COALESCE(b.summa, 0) - COALESCE(n.summa, 0))) OVER (), 0), 1) AS ulush_foiz
FROM biz b
FULL JOIN namuna n ON n.qator = b.qator
ORDER BY ABS(COALESCE(b.summa, 0) - COALESCE(n.summa, 0)) DESC, 1;
```

| qator | namuna | biz | farq | ulush_foiz |
|---|---|---|---|---|
| 12 | 500 | 620 | 120 | 48,0 |
| 14 | 300 | 180 | −120 | 48,0 |
| 9 | 70 | 80 | 10 | 4,0 |
| 1 | 1 000 | 1 000 | 0 | 0,0 |

Ikki narsa darrov ko'rinadi. 12 va 14-qatorda **bir xil summa, teskari ishora**: pul yo'qolmagan, qatordan qatorga ko'chgan. 9-qatorda esa alohida, kichik sabab bor.

> [!TIP]
> `FULL JOIN` ishlating. `LEFT JOIN` faqat bir tomonda bor qatorni yashiradi, eng qiziq farq esa ko'pincha aynan o'sha yerda bo'ladi.

## 2. Farqning shakli sababni aytadi

| Ko'rinishi | Birinchi shubha |
|---|---|
| Ikki qatorda +X va −X | bitta hisob boshqa qatorga qo'yilgan |
| Farq ikki barobar bir xil summa (−50 o'rniga +50) | ishora |
| Bir necha ming yoki 100 000 barobar | birlik: tiyin, so'm, ming so'm |
| Hamma oyda bir xil summa | bitta harakatsiz hisob yoki o'zgarmas qiymat |
| Hamma oyda bir xil **foiz** | koeffitsient yoki stavka |
| Faqat mart, iyun, sentabr | chorak uchun alohida qoida |
| Faqat oxiri dam olishga tushgan oylar | sana: ish kuni yoki kalendar oxiri |
| Qaysidir oydan boshlab yo'qoladi | qoida yoki manba o'sha oyda almashgan |
| Jami teng, bo'laklari boshqa | muddat, valyuta yoki guruhga bo'lish |
| Bir-ikki birlik | yaxlitlash |

Shuning uchun **bitta oy bilan ishlamang**. Bitta oyda o'nta sabab bir xil ko'rinadi, o'n bir oyda esa naqsh chiqadi.

## 3. Pastga tushish: hisob va kredit darajasi

Qator topilgach, uning ichidagi hisoblar bo'yicha yig'indini oling va farqqa teng keladiganini qidiring.

O'ylab topilgan misol. 12-qatorda 120 ko'p. Uning tarkibi:

| Hisob guruhi | Bizda |
|---|---|
| 12401 | 310 |
| 12405 | 120 |
| 12501 | 190 |
| **Jami** | **620** |

12405 aynan 120. Faraz: "muddati o'tgan kreditlar namunada 14-qatorda". 14-qatorda bizda aynan 120 kam, demak faraz ikkala tomondan mos keldi.

**Yig'indi bilan qidirishdan ehtiyot bo'ling.** O'nta hisobdan ixtiyoriy to'plam tuzib, kerakli songa deyarli har doim yetish mumkin. Shuning uchun ikki shart qo'yiladi:

- to'plamning **ma'nosi** bo'lsin (hammasi muddati o'tgan, hammasi yevroda);
- xuddi shu qoida **boshqa oylarda** ham ishlasin.

## 4. Farazni sinash

Haqiqiy ishdan olingan mantiq, sonlari o'ylab topilgan. Muammoli kreditlar namunada boshqacha chiqdi. Faraz: "namuna sinfni emas, zaxira ulushi 25% dan oshganini olgan".

| Oy | Hozirgi qoida bilan farq | Yangi qoida bilan farq |
|---|---|---|
| yanvar | 0 | 12 |
| mart | 4 | **0** |
| aprel | 2 | **0** |
| may | 0 | 30 |
| avgust | 3 | 1 |
| noyabr | 0 | 18 |

Mart va aprelga qarasangiz, sabab topildi. Hamma oyga qarasangiz, qoida ko'proq oyni buzyapti. **Rad etiladi**, mart va apreldagi farq esa kredit darajasida alohida izohlanadi.

Teskari yo'l bilan sinash ham kuchli: **o'z qoidangizga namunaning kirish ma'lumotini bering.** Natija namunaga teng chiqsa, qoidangiz to'g'ri va farq kirish jadvalidan keladi. Shu bilan "SQL xatomi yoki manbami?" degan bahs bitta so'rovda tugaydi.

## 5. Namuna ham xato bo'lishi mumkin

Belgilari:

- namunaning ikki jadvali **bir-biriga zid**: bitta ko'rsatkich birida 90, ikkinchisida 60;
- bitta oydagi qator boshqa oylar mantiqiga to'g'ri kelmaydi (masalan, qiymatlar bitta ustunga surilib ketgan);
- balansda 10 bo'lgan narsa namunada 200.

Bunday joyda o'z qoidangizni buzmang. Dalilni yozing va namuna egasidan so'rang.

> [!CAUTION]
> **Sonni emas, mantiqni tuzating.** Hisobni boshqa qatorga ko'chirsangiz, jadval teng chiqadi. Lekin "nega ko'chirdingiz?" degan savolga javob bo'lmasa, bu moslashtirib yuborish. Keyingi oyda u yana ochiladi, bu safar tushuntirish qiyinroq bo'ladi.

## 6. Qachon to'xtash kerak

Hamma farqni 0 ga tushirish shart emas. Oldindan kelishib oling:

- farq foizi qancha bo'lsa yetarli (masalan, 10% gacha);
- qaysi qatorlarda aniq tenglik shart (jami aktiv, kapital);
- qaysi farq qoidadan kelib chiqqan va ataylab qoldiriladi.

Uchinchisi eng muhimi: tekshiruvchi "bu ustunni oling" desa, eski namuna bilan farq **katta** bo'ladi va bu to'g'ri.

## 7. Sababni yozish

Izohni ishda qatnashmagan odam o'qiydi. Tartib: avval hajmi va tomoni, keyin sababi, sabablar bir nechta bo'lsa har birining summasi.

| Yomon | Yaxshi |
|---|---|
| RWA farqidan | Bizda 30 mlrd ko'p. 1) Kredit riski 50 mlrd ko'p: muammoli kreditlar boshqa ustundan olingan. 2) Operatsion risk 20 mlrd kam: komissiya daromadi boshqa qatorga qo'yilgan. |
| muddat | Bizda 8 mlrd kam. Olingan kreditlar grafik bo'yicha emas, shartnoma oxiriga qo'yilgan. |
| ok | Teng. Kunlik qoldiqdan, 1-sinf hisoblari. |
| yaxlitlash | Farq 2 ming so'm, yaxlitlashdan. |

- Isbotlanmagan sababga **"ehtimol"** deb yozing.
- Sabablar summasi farqqa teng bo'lsin: 50 − 20 = 30.
- Teng qatorga ham manbasini yozing, keyin qidirib yurmaysiz.
- Yoniga qaysi hisoblar qo'shilganini yozib qo'ying: birinchi savol shu bo'ladi.

## 8. Yo'lda qilingan xatolar

Usulni bilish xatodan qutqarmaydi. Uch haqiqiy holat:

| Nima deb o'ylangan | Aslida |
|---|---|
| Yanvardagi farq muddati yo'q akkreditivdan | akkreditivlar ikkala tomonda ham 1 yil ichida ekan, farqni ustunlari surilgan boshqa qator bergan |
| "Dublikat" qatorlar ko'p | ustun shartnoma raqami ekan, bitta shartnomada ko'p to'lov bo'lishi tabiiy |
| Tuzatilgan jadval baribir xato | eksport boshqa sxemadagi eski jadvaldan olingan ekan |

Saboq: sabab "mantiqan to'g'ri" ko'rinishi yetarli emas. Uni qo'llab, **farq yo'qolganini** ko'ring. Va har doim avval so'rang: "Men to'g'ri jadvalga qarayapmanmi?"

## ❓ Tez-tez chiqadigan savollar

**Qayerdan boshlayman, qatorlar 60 ta?** Eng katta uchta farqdan. Ular ko'pincha qolganlarini ham tushuntiradi: nisbatlar surat va maxrajdan keladi.

**Farq bor, lekin nisbat teng. Tegaymi?** Tekshiring. Surat ham, maxraj ham xato bo'lib, bir-birini yopgan bo'lishi mumkin.

**Sabab boshqa jamoa jadvalida ekan?** Dalil bilan yuboring: sana, qator, hisob, ularda qancha, bo'lishi kerak bo'lgani qancha.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Jami → qator → oy → hisob → kredit | 60 qatorni birdan qidirmaslik uchun |
| Avval naqsh, keyin faraz | oylar sababni o'zi aytadi |
| Faraz hamma oyda ishlashi kerak | bitta oyga moslangan qoida keyingisida sinadi |
| Namuna ham xato bo'ladi | zid joyini toping, so'rang |
| Hajm, tomon, sabab, summa | izohni boshqa odam o'qiydi |

## ✍️ O'zingizni tekshiring

1. 5-qatorda +80, 8-qatorda −80, jami farq 0. Nimadan boshlaysiz?
2. Farq yanvardan iyulgacha 3% atrofida, avgustdan 0. Nima deb o'ylaysiz?
3. Faraz 11 oydan 3 tasida farqni 0 qiladi, 6 tasida oshiradi. Qabul qilasizmi?
4. Izohni to'g'rilang: "foiz sababli, 7-qator". Ma'lumot: bizda 6 mlrd kam, to'lanadigan foizlar 1 yildan uzoq savatga tushgan.

<details markdown="1">
<summary>Javoblar</summary>

1. 5- va 8-qator tarkibida summasi **80** ga teng hisob yoki guruhni qidiraman: u boshqa qatorga qo'yilgan.
2. Avgustda namunaning **qoidasi yoki manbasi almashgan**. Bizniki keyingi qoidaga mos, eski oylar uchun namuna egasidan so'rayman.
3. **Yo'q**. 3 oydagi farqni alohida, kredit darajasida izohlayman.
4. "Bizda 6 mlrd **kam**. To'lanadigan foizlar 1 yildan uzoq savatga qo'yilgan, namunada hammasi 1 yil ichida."

</details>

⬅️ [15 — Kunlik yuklash](15-kunlik-yuklash.md) · ➡️ [17 — Xulosalar va test](17-xulosalar.md)
