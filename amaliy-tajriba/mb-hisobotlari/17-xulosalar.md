# 17 — Xulosalar va mustahkamlash testi

> ⏱️ O'qish: 30 daqiqa + test · 📊 Daraja: takrorlash

Bu sahifa butun bo'limni bitta joyga yig'adi: har hisobot nima, qanday quriladi, asosiy tuzoqlar va atamalar. Oxirida test.

## 1. Hisobotlar bir qarashda

| Hisobot | Savol | Qaysi schotlardan | Asosiy g'oya | Dars |
|---|---|---|---|---|
| **1-jadval** (balans) | Bankda nima bor, kimga qarz? | 1, 2, 3-sinf (+ 4, 5 natijasi) | sof / brutto, zaxira ayriladi | [01](01-schotlar-rejasi.md) |
| **3-jadval** | Yil boshidan qancha topdik va sarfladik? | 4xxxx, 5xxxx | YTD, ishora, 45994 suffiksi | [02](02-daromad-va-foiz.md) |
| **4-jadval** | Foiz qaysi mijozdan? | 402–451, 501–549 | qisman schotlar | [02](02-daromad-va-foiz.md) |
| **17-jadval** | Pul bizga qachon qaytadi? | 1-sinf, pastda 9xxxx | grafikni oxiridan qoplash, zaxira kreditga ergashadi | [03](03-aktivlar-17.md) |
| **18-jadval** | Biz qachon qaytaramiz? | 2-sinf | 5 usul, 200 mln kafolat, 15 mlrd chegara | [04](04-majburiyatlar-18.md) |
| 16.2 | Tez sotiladigan nima bor? | 17 orqali: 101, 103, 105, 107, 118 | 100 / 85 / 50%, cheklov 40% va 15% | [05](05-likvidlik.md) |
| 16.3 | 30 kunda qancha kiradi? | 17 orqali + 199xx | kredit 1–30 kun × 50% | [05](05-likvidlik.md) |
| 16.4 | 30 kunda qancha ketadi? | 18 orqali + 909xx, 90993 | 5% dan 100% gacha | [05](05-likvidlik.md) |
| 16.5 | Qancha barqaror pul kerak? | 17 orqali + 199xx, 909xx | muddat uzoq, koef. katta | [05](05-likvidlik.md) |
| 16.6 | Qancha barqaror pul bor? | 18 orqali + 3, 4, 5-sinf | kapital 100% | [05](05-likvidlik.md) |
| **16.1** | LCR, NSFR yetadimi? | 16.2–16.6 jami + 1-sinf | kirim ≤ 75% × chiqim | [05](05-likvidlik.md) |
| **6а** | Kurs o'zgarsa-chi? | 17101; 925xx, 927xx | modul(l4) × 8% | [6а](../w-crs055c/01-valyuta-riski.md) |
| **6б** | Ichki xato bo'lsa-chi? | 4xxxx, 5xxxx (3 yil) + foizli aktivlar | BI, BIK 12 / 15 / 18% | [6б](../w-crs055c/02-operatsion-risk.md) |
| 6в | Aksiya tushsa-chi? | 10719, 10725 | sof × 8% + jami × 8% | [06](06-bozor-riski.md) |
| 6г | Emitent yomonlashsa-chi? | 17 (4.x), 18 (5.x): 107, 118, 223 | modul(sof) × k | [06](06-bozor-riski.md) |
| 6д | Bozor foizi oshsa-chi? | shu | 13 zina, 3 zona | [06](06-bozor-riski.md) |
| **6, 6.1, 6.2** | Aktivlar qanchalik xavfli? | 1-sinf + 9xxxx + kredit ma'lumoti | 13 ta risk foizi, QYK, KGN | [07](07-rwa.md) |
| Kredit sinfi | Kredit nega shu qatorda? | kredit portfeli | muammoli birinchi, foiz zaxira ulushidan | [07a](07a-kredit-sinfi.md) |
| 5-jadval | Kapital yetadimi? | 3xxxx va hamma risklar | kapital ÷ risk ≥ 8% | [07, 6-bo'lim](07-rwa.md) |
| Xizmat nuqtalari | Qayerda nima ishlayapti? | schot yo'q: qurilmalar, tranzaksiyalar | prefiks, faollik oynasi | [08](08-xizmat-nuqtalari.md) |
| Bog'liq shaxslar | Bankka kim yaqin? | schot yo'q: reyestr, mijozlar | kalitlar zanjiri | [09](09-bogliq-shaxslar.md) |
| Derivativlar | Qanday bitimlar bor? | 925xx, 927xx provodkalari | oyoqlarni juftlash | [10](10-derivativlar.md) |
| Kredit modeli | Har kredit haqida hammasi | kredit kartochkasi + 12xxx–157xx | qatlamli view, kod lug'ati | [11](11-kredit-modeli.md) |
| **Moliyaviy barqarorlik** | Bank sog'lommi? | tayyor jadvallar + 1, 3, 4, 5-sinf | foyda × 12 / oy, o'rtacha maxraj | [12](12-barqarorlik-korsatkichlari.md) |
| 23-jadval | Xodim, filial, mijoz nechta? | faollik uchun 101, 202–234 | avval ta'rif, keyin sanash | [13](13-xodim-filial-mijoz.md) |

**Kechqurun bir qarab chiqish uchun:** 1-sinf → 17 → likvid aktiv, kirim, RSF. 2-sinf → 18 → chiqim, ASF. 4 va 5-sinf → 3, 4-jadval va 6б. 9-sinf → 6а, chiqim, RWA. 3-sinf → ASF va 5-jadval.

## 2. Hamma hisobotda takrorlangan qoidalar

```mermaid
flowchart TD
    A["Qoidalar SQL dan tashqarida:<br/>moslik jadvali, qoidalar jadvali,<br/>sozlamalar, kod lug'ati"] --> R["Ishonchli hisobot"]
    B["Aniqdan umumiyga:<br/>aniq hisob niqobdan ustun"] --> R
    C["Bilmayman = NULL,<br/>0 yoki 'boshqa' emas"] --> R
    D["Bo'sh qatorlar ham chiqadi:<br/>kalendar, bazaviy qatorlar"] --> R
    E["Etalon bilan solishtirish:<br/>farq kitobi"] --> R
    F["Farqni manbagacha kuzatish"] --> R
    G["Noaniq qoida → parametr<br/>va ochiq savol"] --> R
    H["INSERT ichida ORDER BY"] --> R
```

| Qoida | Qayerda uchradi |
|---|---|
| Qoidalarni SQL ga qattiq yozmaslik | moslik jadvali (02), qoidalar jadvali (04, 05), sozlamalar va kod lug'ati (11), qo'shimcha jadval (10) |
| Aniqdan umumiyga | schot → qator (02), schot → usul (04), risk sharti tartibi (07) |
| NULL, 0 emas | balansdan tashqari qatorlar (05), tarjimasiz kod (11), noma'lum QYK (07) |
| Taxminni yashirmaslik | sanasiz depozit (03), filial koordinatasi (08), zaif moslik kaliti (09), bitim maqsadi (10) |
| Ehtiyotkor tanlov | uzoqroq zina (06), noma'lum QYK → 150% (07) |
| Takrorga qarshi | `.1` qatorlar (03), prefiks (08), `JOIN` dan oldin qisqartirish (09), juftsiz oyoqlar (10) |
| Ishora va birlik | aktiv `−qoldiq`, 9-sinf `ABS`, tiyin ÷ 100 000 (01) |
| Muddat manbadan, sanadagi versiya | shartnoma, omonat, grafik (14) |
| Oyna: joriy + oldingi oy | hamma kunlik yuklash (15) |
| Faraz hamma oyda sinaladi | har qanday farq (16) |
| Farqlarni ikki guruhga ajratish | SQL xatosi → o'zim tuzataman; qoida noaniq → variantlar bilan mas'ul kishiga |
| Bazada yo'q ma'lumot | biznesga to'ldirish uchun shablon (08, 10) |

## 3. Atamalar lug'ati

| Atama | Qisqa ma'nosi |
|---|---|
| Etalon | Oldin topshirilgan, to'g'ri deb qabul qilingan hisobot; solishtirish uchun |
| YTD | Yil boshidan shu kungacha yig'indi |
| Storno | Xato provodkani bekor qiladigan teskari provodka |
| Moslik jadvali | Hisob → hisobot qatori bog'lanishi |
| Niqob | Hisob raqamining boshi, oxiri "har qanday" |
| Muddat savati | "1-7 kun", "8-30 kun" kabi muddat oralig'i |
| Kafolatlangan ulush | Limit / egadagi jami depozit |
| HQLA | Tez pulga aylanadigan aktivlar |
| LCR | HQLA / sof 30 kunlik chiqim |
| NSFR | Mavjud / zarur barqaror moliyalashtirish |
| Balansdan tashqari | Hali pul ko'chmagan majburiyat yoki bitim |
| Faollik oynasi | "Oxirgi N kunda ishlaganmi" davri |
| Kalitlar zanjiri | Ishonchlilik tartibida kalitma-kalit moslashtirish |
| Oyoq | Bitimning bir tomoni |
| Sushchnost | Model ichidagi biznes ob'ekt turi |
| Kod lug'ati | Bank kodi → MB kodi |
| Aylanma tengligi | oxiri = boshi + debet − kredit |
| Sof / brutto | Zaxira ayrilgan / ayrilmagan summa |
| Uzun / qisqa pozitsiya | Bizda bor / qaytarib berishimiz kerak qog'oz |
| REPO | Qog'ozni qaytarib olish sharti bilan sotish: 118xx sotib olish, 223xx sotish |
| RWA | Risk foiziga ko'paytirilgan aktivlar |
| QYK / KGN | Qarz to'lovi ÷ daromad / kredit ÷ garov |
| Konversiya koeffitsienti | Va'daning qarzga aylanadigan qismi |
| DAG | Bog'liqliklar grafi: nima nimadan oldin quriladi |
| ROA / ROE | Yillik foyda ÷ o'rtacha aktiv / o'rtacha kapital |
| Yillikka keltirish | Yil boshidan foyda × 12 / o'tgan oylar |
| Hisob boshi | Muddat qaysi kundan sanalishi |
| Bo'lim (partition) | Jadvalning sana bo'yicha alohida qismi |
| Idempotentlik | Ikki marta ishlatsa ham natija bitta |
| Naqsh | Farq qaysi oy va qatorlarda takrorlanishi |

## 4. Mustahkamlash testi

1. Kunlik aylanmadan YTD hisoblaganda kalendar jadvali nima uchun kerak?
2. Nega `ABS(summa)` daromad hisobotini buzishi mumkin?
3. Moslik jadvalida `A2%` → 1b va `A2905` → 1c bor. `A2905` hisobi qaysi qatorga tushishi kerak va nega?
4. Uchta qator: 0.4, 0.4, 0.4 ming so'm. Shakldagi jami nechaga teng?
5. 18-jadvalda kredit 90 birlik, grafik: 10 kundan keyin 30, 60 kundan keyin 30, 400 kundan keyin 30. Qaysi savatlarga qancha tushadi?
6. Limit 300. Mijozda 100 (1-7 kun) va 500 (2 yil). Kafolatlangan qismlar qancha?
7. Nega grafigi yo'q kredit uchun qoida parametr qilindi?
8. 16.4 da hukumatning muddatli depozitidan (20402) "30 kungacha" ustun, talab qilinadiganidan (20202) "jami" olinadi. Nega?
9. Chiqim 300, kirim 280, HQLA 150. LCR qancha?
10. Balansdan tashqari majburiyat ma'lumoti hali yo'q. Qatorga 0 yozish nimasi bilan xavfli?
11. Bankomat oxirgi marta 100 kun oldin ishlagan. Hisobotga chiqadimi?
12. Bog'liq shaxslar so'rovi reyestrdagidan ko'p qator qaytardi. Birinchi navbatda nimani tekshirasiz?
13. Svopda 2 oyoqdan 1 tasi yopilgan. Bitim holati qanday?
14. Kredit modelida lug'atda yo'q kod uchun nega NULL qaytariladi?
15. Kredit modelini 6 oy oldingi sana uchun ishga tushirsangiz, qaysi maydonlar noto'g'ri bo'lishi mumkin?
16. 14901 schoti qaysi hisobotlarga boradi? Kamida uchtasini ayting.
17. Kredit qoldig'i 80, grafik: 15 kundan keyin 50, 200 kundan keyin 50. 17-jadvalda qaysi savatga qancha?
18. 1-daraja 200, 2A 200, 2B 100 (koeffitsientdan keyin). HQLA qancha?
19. Avtokredit 30, KGN 60%, QYK noma'lum. RWA qancha?
20. Bank forward bilan dollar sotib oldi. Qaysi schotlarda ko'rinadi va qaysi risk jadvaliga ta'sir qiladi?
21. 30-aprel, yil boshidan soliqqacha foyda 40, o'rtacha aktiv 4 000. ROA qancha?
22. ROA maxrajida nega oxirgi kun emas, o'rtacha turadi?
23. Xodim 30-noyabrda ketgan, shart `ketgan_kun > report_date`. 30-noyabr hisobotiga kiradimi?
24. Qoldiq 150, kelgusi to'lovlar: 100 kundan keyin 400, 500 kundan keyin 200. 1 yil ichida qancha?
25. Kunlik job oynasi joriy va oldingi oy. 10-iyunda ishlasa, qaysi oylar qayta hisoblanadi?
26. Oyda 20 kun, 920 qator, shaklda 46 qator. Yuklash to'liqmi?
27. Farq faqat mart, iyun va sentabrda bor. Birinchi shubha?
28. Qoida bitta oyda farqni 0 qildi, boshqa oylarni buzdi. Nima qilasiz?

<details markdown="1">
<summary>Javoblar</summary>

1. Aylanmasi yo'q kunda manba jadvalda qator yo'q; kalendarsiz bu kun hisobotdan tushib qoladi.
2. `ABS` stornoni ham musbat qilib qo'shadi; storno esa qatorni kamaytirishi kerak.
3. **1c**: aniq hisob niqobdan ustun, aks holda summa ikki marta sanaladi.
4. Har qator 0 ga yaxlitlanadi, jami **0** (1.2 → 1 emas).
5. 8-30 kun: 30; 31-90 kun: 30; 366-730 kun: 30.
6. Jami 600, ulush 300 / 600 = 1/2: 100 → **50**, 500 → **250** kafolatlangan.
7. Yo'riqnoma aniq javob bermaydi; parametr bilan ikkala variantni etalonga solishtirib, qarorni mas'ul kishiga qoldirish mumkin.
8. 16.4 faqat 30 kun ichida ketishi mumkin bo'lgan pulni so'raydi. Talab qilinadigan pul istalgan kuni ketadi (jami), muddatlisining keyingi qismi esa bu davrda ketmaydi.
9. min(280, 225) = 225; sof chiqim 75; LCR = 150 × 100 / 75 = **200%**.
10. 0 "majburiyat yo'q" degani; jami chiqim kam, LCR yaxshiroq ko'rinadi, noto'g'ri xotirjamlik beradi.
11. Yo'q: 90 kunlik faollik oynasidan tashqarida.
12. Mijozlar bazasida bitta kalit bilan bir nechta yozuv bor-yo'qligini (`JOIN` ko'paytirgan).
13. Amalda: bitim faqat hamma oyog'i yopilganda yopiladi.
14. Tekshiruv uni "tarjimasiz kod" deb ko'rsatadi va lug'at to'ldiriladi; "boshqa" xatoni yashiradi.
15. Kartochka maydonlari (stavka, holat, segment): ular faqat joriy qiymatni saqlaydi.
16. 1-jadval, 17-jadval (6.3 va 6.3.1), 16.3 kirim, 16.5 RSF, 6-jadval (12.2г).
17. Oxiridan: 200 kun → 50 (181–365), 15 kun → qolgan **30** (8–30).
18. Jami 500: 2A ≤ 200 (kesilmaydi), 2B ≤ 75 → 200 + 200 + 75 = **475**.
19. KGN < 75%, QYK noma'lum → 150%: **45**.
20. 92716 (dollar, talab) va 92709 (so'm, majburiyat). Valyuta riski 6а ga; RWA ga ham konversiya koeffitsienti bilan.
21. 40 × 12 / 4 = 120; 120 / 4 000 = **3%**.
22. Foyda butun davr davomida topilgan, maxraj ham shu davrni ko'rsatishi kerak.
23. **Yo'q**: 30-noyabr 30-noyabrdan katta emas.
24. Ulush 400 / 600 = 2/3 → **100**.
25. **May va iyun**; qolganlari joyida qoladi.
26. Ha: 20 × 46 = **920**.
27. **Chorak** uchun alohida qoida (masalan, o'rtachada faqat chorak oxirlari).
28. Rad etaman: sabab hamma oyda ishlashi kerak. O'sha oydagi farqni alohida qidiraman.

</details>

📁 **Haqiqiy hujjatlar:** `cb_reports/` (yopiq repo), har hisobot alohida papkada

⬅️ [16 — Farq sababini topish](16-farq-sababi.md) · 🏠 [Kirish](README.md)
