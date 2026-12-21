# 08 — Xulosalar va mustahkamlash testi

> ⏱️ O'qish: 30 daqiqa + test · 📊 Daraja: takrorlash

Bu sahifa butun bo'limni bitta joyga yig'adi: har hisobot nima, qanday quriladi, asosiy tuzoqlar va atamalar. Oxirida test.

## 1. Hisobotlar bir qarashda

| Hisobot | Nima ko'rsatadi | Manba | Asosiy g'oya | Dars |
|---|---|---|---|---|
| 3-jadval | Yil boshidan daromad va xarajat, milliy / chet el | daromad-xarajat aylanmalari | YTD, sinf ishorasi, moslik jadvali, yaxlitlash tartibi | [01](01-daromad-va-foiz.md) |
| 4-jadval | Foiz daromadi va xarajati mijoz turi bo'yicha | shu manba, faqat foiz hisoblari | qisman hisoblar, sarlavha qatorlari | [01](01-daromad-va-foiz.md) |
| 18-jadval | Majburiyatlar muddat savatlarida | qoldiqlar, shartnomalar, grafiklar | 5 usul, grafikni bo'laklash, kafolat ulushi, parametrlar | [02](02-majburiyatlar-muddati.md) |
| 16.2 | HQLA: tez pulga aylanadigan aktivlar | 17-jadval | darajalar, 40% va 15% cheklov har ustunga alohida | [03](03-likvidlik.md) |
| 16.3 | 30 kunlik kirim | 17-jadval + kunlik qoldiq (199xx) | 1-30 kun savatlari, 50% / 100% / 0% | [03](03-likvidlik.md) |
| 16.4 | 30 kunlik chiqim | 18-jadval + kunlik qoldiq (9xxxx) | manba qator + savat oralig'i + koeffitsient | [03](03-likvidlik.md) |
| 16.5 | RSF: zarur barqaror pul | 17-jadval + kunlik qoldiq | savat oralig'i (1 yilgacha / ko'p) × koeffitsient | [03](03-likvidlik.md) |
| 16.6 | ASF: mavjud barqaror pul | 18-jadval + kapital (3-5-sinf) | majburiyat muddati qancha uzoq, shuncha barqaror | [03](03-likvidlik.md) |
| 16.1 | LCR va NSFR | 16.2–16.6 jami qatorlari + jami aktivlar | kirim 75% cheklovi, valyuta bo'yicha alohida, NULL va 0 | [03](03-likvidlik.md) |
| Xizmat nuqtalari | Bankomat, kiosk, kassa, kanallar | qurilma ro'yxatlari, tranzaksiyalar | prefiksli ID, faollik oynasi, joylashuv zinapoyasi | [04](04-xizmat-nuqtalari.md) |
| Bog'liq shaxslar | Rahbarlar, qarindoshlar, xodimlar, bog'liq korxonalar | reyestr, mijozlar, HR | kalitlar zanjiri, to'liqlik, maskalash | [05](05-bogliq-shaxslar.md) |
| Derivativlar | Forward va svop bitimlari, kontragentlar | balansdan tashqari provodkalar | oyoqlarni juftlash, qo'shimcha jadval | [06](06-derivativlar.md) |
| Kredit modeli | Har kredit: shartnoma, garov, grafik, mijoz | kredit tizimi | qatlamli view, sozlamalar, kod lug'ati, aylanma tengligi | [07](07-kredit-modeli.md) |
| 6в | Aksiyalar narxi riski | — | to'xtatilgan: yo'riqnomada bo'lim yo'q | [Kirish](README.md) |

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
| Qoidalarni SQL ga qattiq yozmaslik | moslik jadvali (01), qoidalar jadvali (02, 03), sozlamalar va kod lug'ati (07), qo'shimcha jadval (06) |
| Aniqdan umumiyga | hisob → qator (01), hisob → usul (02) |
| NULL, 0 emas | balansdan tashqari qatorlar (03), tarjimasiz kod (07) |
| Taxminni yashirmaslik | filial koordinatasi (04), zaif moslik kaliti (05), bitim maqsadi (06) |
| Takrorga qarshi | prefiks (04), `JOIN` dan oldin qisqartirish (05), juftsiz oyoqlar (06), kalitlar takrori (07) |
| Farqlarni ikki guruhga ajratish | SQL xatosi → o'zim tuzataman; qoida noaniq → variantlar bilan mas'ul kishiga |
| Bazada yo'q ma'lumot | biznesga to'ldirish uchun shablon (04, 06) |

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
| DAG | Bog'liqliklar grafi: nima nimadan oldin quriladi |

## 4. Mustahkamlash testi

1. Kunlik aylanmadan YTD hisoblaganda kalendar jadvali nima uchun kerak?
2. Nega `ABS(summa)` daromad hisobotini buzishi mumkin?
3. Moslik jadvalida `A2%` → 1b va `A2905` → 1c bor. `A2905` hisobi qaysi qatorga tushishi kerak va nega?
4. Uchta qator: 0.4, 0.4, 0.4 ming so'm. Shakldagi jami nechaga teng?
5. 18-jadvalda kredit 90 birlik, grafik: 10 kundan keyin 30, 60 kundan keyin 30, 400 kundan keyin 30. Qaysi savatlarga qancha tushadi?
6. Limit 300. Mijozda 100 (1-7 kun) va 500 (2 yil). Kafolatlangan qismlar qancha?
7. Nega grafigi yo'q kredit uchun qoida parametr qilindi?
8. 16.4 qoidasida muddatli depozit uchun "jami" emas, "30 kungacha" ustun olinadi. Nega?
9. Chiqim 300, kirim 280, HQLA 150. LCR qancha?
10. Balansdan tashqari majburiyat ma'lumoti hali yo'q. Qatorga 0 yozish nimasi bilan xavfli?
11. Bankomat oxirgi marta 100 kun oldin ishlagan. Hisobotga chiqadimi?
12. Bog'liq shaxslar so'rovi reyestrdagidan ko'p qator qaytardi. Birinchi navbatda nimani tekshirasiz?
13. Svopda 2 oyoqdan 1 tasi yopilgan. Bitim holati qanday?
14. Kredit modelida lug'atda yo'q kod uchun nega NULL qaytariladi?
15. Kredit modelini 6 oy oldingi sana uchun ishga tushirsangiz, qaysi maydonlar noto'g'ri bo'lishi mumkin?

<details markdown="1">
<summary>Javoblar</summary>

1. Aylanmasi yo'q kunda manba jadvalda qator yo'q; kalendarsiz bu kun hisobotdan tushib qoladi.
2. `ABS` stornoni ham musbat qilib qo'shadi; storno esa qatorni kamaytirishi kerak.
3. **1c**: aniq hisob niqobdan ustun, aks holda summa ikki marta sanaladi.
4. Har qator 0 ga yaxlitlanadi, jami **0** (1.2 → 1 emas).
5. 8-30 kun: 30; 31-90 kun: 30; 366-730 kun: 30.
6. Jami 600, ulush 300 / 600 = 1/2: 100 → **50**, 500 → **250** kafolatlangan.
7. Yo'riqnoma aniq javob bermaydi; parametr bilan ikkala variantni etalonga solishtirib, qarorni mas'ul kishiga qoldirish mumkin.
8. 16.4 faqat 30 kun ichida chiqib ketishi mumkin bo'lgan pulni so'raydi; muddatli pulning keyingi qismi bu davrda ketmaydi.
9. min(280, 225) = 225; sof chiqim 75; LCR = 150 × 100 / 75 = **200%**.
10. 0 "majburiyat yo'q" degani; jami chiqim kam, LCR yaxshiroq ko'rinadi, noto'g'ri xotirjamlik beradi.
11. Yo'q: 90 kunlik faollik oynasidan tashqarida.
12. Mijozlar bazasida bitta kalit bilan bir nechta yozuv bor-yo'qligini (`JOIN` ko'paytirgan).
13. Amalda: bitim faqat hamma oyog'i yopilganda yopiladi.
14. Tekshiruv uni "tarjimasiz kod" deb ko'rsatadi va lug'at to'ldiriladi; "boshqa" xatoni yashiradi.
15. Kartochka maydonlari (stavka, holat, segment): ular faqat joriy qiymatni saqlaydi.

</details>

📁 **Haqiqiy hujjatlar:** `cb_reports/` (yopiq repo), har hisobot alohida papkada

⬅️ [Kredit modeli](07-kredit-modeli.md) · 🏠 [Kirish](README.md)
