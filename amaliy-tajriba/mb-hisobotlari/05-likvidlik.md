# 05 — Likvidlik bloki: 16.1–16.6 (HQLA, kirim, chiqim, RSF, ASF, LCR, NSFR)

> ⏱️ O'qish: 2,5 soat · 📊 Daraja: o'rta · 🧩 SQL: qoidalar jadvali bilan `JOIN`, muddat savatlarini oraliq bilan tanlash, `LEAST` bilan cheklov, valyuta bo'yicha alohida hisob, `INSERT OVERWRITE` bilan qayta yuklash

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

**Qaysi schotlardan:** to'g'ridan-to'g'ri juda kami: 199xx, 909xx, 90993 va kapital (3, 4, 5-sinf). Qolgan hammasi 17- va 18-jadval qatorlari **orqali**. Har qatorning manbasi 3-bo'limda jadval ko'rinishida.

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
| **2-daraja garovda** | Garovga berilgan qog'oz endi erkin emas, HQLA dan ayiriladi. | Lombarddagi uzuk sizniki, lekin sota olmaysiz. |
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
| 1 | 18 | 1.1.1.1 | 0 | 10 | 5 |
| 20 | 18 | 1.2.2.5 | 0 | 2 | 40 |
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

## 3. Har bir jadvalning mantig'i va hamma qatorlari

Quyida har jadvalning **hamma qatori** va u qayerdan olinishi yozilgan. O'qish usuli bir xil: "17 / 6.3" = 17-jadvalning 6.3-qatori. O'sha qator qaysi schotlardan ekanini [03-darsdan](03-aktivlar-17.md#2-har-qator-qaysi-schotlardan) (aktivlar) yoki [04-darsdan](04-majburiyatlar-18.md#3-har-qator-qaysi-schotlardan) (majburiyatlar) topasiz. Muhimlari shu yerda ham takrorlangan.

```mermaid
flowchart LR
    A["schot 20206"] --> B["18-jadval, 1.1.1.1"] --> C["16.4, 1-qator<br/>jami × 5%"] --> D["16.1, chiqim"] --> E["LCR"]
```

### 3.1. 16.2 HQLA: darajalar va cheklovlar

Hamma qatorda 17-jadvalning **jami** ustuni olinadi (3.3 dan tashqari).

| Qator | Nima | 17-jadval | Schotlar | Koef. |
|---|---|---|---|---|
| 1.1 | naqd pul | 1 | 101xx | 100% |
| 1.2 | MB dagi pul, majburiy zaxirasiz | 2 − 2.1 | 103xx − 10309 | 100% |
| **1.3** | O'zbekiston hukumati va MB qog'ozlari | 4.1 | 10701, 10705, 10709, 108xx, 159xx | 100% |
| 1.4 | investitsion reytingli xorijiy banklardagi hisob va overnayt | 3.1 + 3.4.1 | 10501, 10521 qismi | 100% |
| 1.5 | reytingli mahalliy banklardagi hisob | 3.2 | 10501 qismi | 100% |
| 1.6 | riski 0% xorijiy davlat, xalqaro tashkilot qog'ozi | 4.2 | 10715, 10817, 15911 ... qismi | 100% |
| 1.7 | ipoteka qayta moliyalashtirishning ta'minlangan qog'ozi | 4.5 | 10711, 10813, 15913 qismi | 100% |
| 1.8 | REPO bo'yicha olingan 1-darajali qog'oz | 4.11 | 11801, 11803, 11811, 11897 qismi | 100% |
| 1.9 | garovga qo'yilgan 1-darajali aktiv | 22.1 | | **ayiriladi** |
| **1.10** | ***1-daraja jami*** | | | |
| 2.1–2.4 | 2A: riski 20% davlat; AA− va yuqori korporativ; ipoteka tashkiloti korporativi; REPO 2A | 4.3, 4.4, 4.6, 4.12 | 107xx, 108xx, 159xx qismi; REPO 118xx | 85% |
| 2.5 | garovga qo'yilgan 2A | 22.2 | | ayiriladi |
| **2.6** | ***2A jami*** | | | |
| 3.1–3.3 | 2B: A+ … A− korporativ; riski 50% davlat; REPO 2B (30 kungacha) | 4.7, 4.8, 4.13 | 107xx, 108xx, 159xx qismi; REPO 118xx | 50% |
| 3.4 | garovga qo'yilgan 2B | 22.3 | | ayiriladi |
| **3.5** | ***2B jami*** | | | |

**Majburiy zaxira nega ayiriladi?** U MB da turibdi, lekin bank uni qiyin kunda ham ishlata olmaydi. Garovdagi qog'oz ham shunday: u allaqachon band.

**Cheklovlar** (bank HQLA ni "sifatsizroq" aktiv bilan to'ldirib qo'ymasligi uchun). Avval **jami** = 1-daraja + 2A + 2B (koeffitsientlardan keyin), so'ng:

- 2A dan ko'pi bilan jamining **40%** i olinadi: `LEAST(2A, 40% × jami)`
- 2B dan ko'pi bilan jamining **15%** i olinadi: `LEAST(2B, 15% × jami)`

O'ylab topilgan misol: 1-daraja = 100, 2A = 150, 2B = 50 (koeffitsientdan keyin).

| Qadam | Hisob | Natija |
|---|---|---|
| Jami (cheklovgacha) | 100 + 150 + 50 | 300 |
| 2A chegarasi | 300 × 40% = 120, 150 > 120 | 2A = **120** |
| 2B chegarasi | 300 × 15% = 45, 50 > 45 | 2B = **45** |
| **Yakuniy HQLA** | 100 + 120 + 45 | **265** |

> [!NOTE]
> Xalqaro Bazel III matnida formula qattiqroq: foiz **kesilgandan keyingi** jamiga nisbatan olinadi (2A + 2B ≤ 40/60 × 1-daraja). Bizning etalon shakli yuqoridagi oddiyroq usulni ishlatadi. Boshqa manbada boshqa formula ko'rsangiz, sababi shu: hisobot topshiriladigan shaklning formulasi olinadi.

**Muhim:** cheklov **har bir ustunga alohida** qo'llanadi: jami, milliy valyuta, chet el valyutasi. "Milliy = jami − chet el" deb hisoblash noto'g'ri bo'lishi mumkin, chunki cheklov qo'shilish qoidasiga bo'ysunmaydi.

### 3.2. 16.3 Kirim: 30 kun ichida qaytadigan pul

Savat belgilari: **30K** = muddatsiz + 1–7 + 8–30 (C, E, G); **1–30** = faqat 1–7 + 8–30 (E, G).

| Qator | Nima | 17-jadval | Asosiy schotlar | Savat | Koef. |
|---|---|---|---|---|---|
| 1 | Markaziy bankdan talablar, foizi | 6.1, 11.1 | 119xx, 16301 | 30K | 100% |
| 2 | banklardan: overnayt, depozit, boshqa | 3.4.2, 3.5, 3.6 | 10521, 10531, 10541 | 30K | 100% |
| 2 | banklarga kredit va foizi | 6.9, 11.3 | 12101, 14501, 16303 | 1–30 | 100% |
| 3 | qimmatbaho metallar | 5 | 109xx | 30K | 100% |
| 4 | hukumat, davlat korxonalari krediti | 6.2 | 12301, 12701, 14701 ... | 1–30 | 50% |
| 5 | **jismoniy shaxslar va tadbirkorlar krediti** | 6.3 + 6.4 | 12501, 14401, 14901, 12601 ... | 1–30 | 50% |
| 6, 7 | chet el investitsiyali; nodavlat notijorat | 6.5; 6.6 | 12901, 15301; 13001, 15201 | 1–30 | 50% |
| 8 | **xususiy korxonalar krediti** | 6.7 | 13101, 14403, 15501 ... | 1–30 | 50% |
| 9 | nobank moliya muassasalari | 6.8 | 13201, 15401 | 1–30 | 50% |
| 10 | nobanklardagi pul + boshqa kreditlar | 3.7 (30K) + 7 (1–30) | 105xx; 11101, 12803 | | 50% |
| 11 | akkreditiv, aksept | 10 | 115xx, 117xx | 1–30 | 50% |
| 12 | **mijozlardan olinadigan foiz** | 11.4 | 16305, 16307, 16309 ... | 1–30 | 50% |
| 13 | foizsiz daromad + ayrim debitorlar | 12 + kunlik qoldiq | 164xx + 19939, 19951 | 1–30 | 50% |
| 14, 15 | tranzit; derivativ foydasi | 13; 14 | 173xx, 174xx; 169xx | 30K | 100% |
| 16 | muddati uzaytirilgan soliqlar (oldindan to'langan soliq) | *kunlik qoldiq* | **19931, 19932** | jami | 100% |
| 17, 18 | boshqa qog'ozlar; likvid bo'lmagan REPO | 4.9; 4.10 | 1071x, 118xx | 1–30 | 100% |
| 19, 20 | REPO 2A; REPO 2B | 4.12; 4.13 | 118xx | 1–30 | 15%; 50% |
| 21 | qaram va shu'ba jamiyatlardagi ulush | 4.14 | 158xx | 1–30 | 0% |
| 22–26 | bino, mulk, nomoddiy, uzaytirilgan, muddati o'tgan, boshqa | 15–19, 199xx | 165–168, 199xx | jami | **0%** |
| **27** | ***jami kirim*** | | | | |

**Nega kreditda "muddatsiz" olinmaydi, bank hisobida olinadi?** Kreditda muddatsiz savat = muddati **o'tgan** qarz: u 30 kunda qaytishiga ishonib bo'lmaydi. Bank hisobida esa muddatsiz = istalgan payt olinadigan pul.

**Nega kredit uchun 50%?** Bank yaxshi mijozga keyin ham kredit berishda davom etadi, shuning uchun qaytgan pulning yarmi yana kreditga ketadi, deb taxmin qilinadi.

**4.1, 4.11 (davlat qog'ozi, 1-darajali REPO) nega bu jadvalda yo'q?** Ular 16.2 da HQLA sifatida to'liq hisoblangan. Kirimga ham yozilsa, bitta pul ikki marta sanaladi.

**Nega ba'zi bo'laklar kunlik qoldiqdan?** 17-jadvalda 199xx bitta umumiy qator (21). Bu yerda esa uning ichidan aniq schotlar kerak, shuning uchun ular hisob raqami bo'yicha to'g'ridan-to'g'ri qoldiqdan olinadi.

### 3.3. 16.4 Chiqim: talab qilib olinadigan → jami, muddatli → 30 kungacha

| Qator | Nima | 18-jadval | Schotlar | Savat | Koef. |
|---|---|---|---|---|---|
| 1, 2 | **aholi, kafolatlangan**: talab qilinadigan, muddatli | 1.1.1.1, 1.2.1.1 | 20206 ...; 20406, 20606 | jami | 5% |
| 3, 4 | tadbirkorlar, kafolatlangan | 1.1.1.3, 1.2.1.2 | 20218; 20418, 20618 | jami | 5% |
| 5, 6 | **aholi, kafolatlanmagan** | 1.1.1.2, 1.2.1.3 | shu schotlar | jami | 10% |
| 7 | aholining boshqa muddatli puli | 1.2.1.4 | 22628 | 30K | 10% |
| 8, 9 | tadbirkorlar, kafolatlanmagan | 1.1.1.4, 1.2.1.5 | shu schotlar | jami | 10% |
| 10, 12 | **korxona ≤ 15 mlrd, kafolatlangan** | 1.1.2.1, 1.2.2.1 | 20208; 20408, 20608 | jami | 5% |
| 11, 13 | korxona ≤ 15 mlrd, kafolatlanmagan | 1.1.2.2, 1.2.2.2 | shu schotlar | jami | 10% |
| 14, 15 | korxona > 15 mlrd, kafolatlangan | 1.1.2.3, 1.2.2.3 | shu schotlar | jami | 20% |
| 16, 17 | **korxona > 15 mlrd, kafolatlanmagan** | 1.1.2.4, 1.2.2.4 | shu schotlar | jami | 40% |
| 18 | operatsion depozitlar | 11 | 232xx, 22642 | 30K | 25% |
| 19, 20 | hukumat | 1.1.2.5; 1.2.2.5 | 20202–04; 20402–04, 20602–05 | jami; 30K | 40% |
| 21, 22 | davlat korxonalari | 1.1.2.6, 1.2.2.6 | 20210; 20410, 20610 | jami | 40% |
| 23–26 | nodavlat notijorat: kafolatlangan / kafolatlanmagan | 1.1.2.7–8; 1.2.2.7–8 | 20212; 20412, 20612 | jami; 30K | 20% / 40% |
| 27–30 | chet el investitsiyali: kafolatlangan / kafolatlanmagan | 1.1.2.9–10; 1.2.2.9–10 | 20214; 20414, 20614 | jami; 30K | 20% / 40% |
| 31, 32 | nobank moliya muassasalari | 1.1.2.11; 1.2.2.11 | 20216; 20416, 20616 | jami; 30K | 100% |
| 33 | eskrou va boshqa depozitlar | 1.1.1.5, 1.1.2.12, 1.2.2.12 | 22650, 20296, 226xx; 20496, 20696 | jami | 40% |
| 34 | Markaziy bank | 2, 4.4 | 208xx, 21602, 22002 ... | jami | 40% |
| 35, 36 | banklar; olingan kreditlar | 3, 4.3; 4.1, 4.2 | 210xx, 21606; 21604, 22004 ... | 30K | 100% |
| 37 | lizing | 4.5 | 22104 | 30K | 100% |
| 38–42 | REPO: 1-daraja, 2A, MB bilan, 2B, boshqa | 5.1–5.5 | 223xx | 30K | 0, 15, 25, 50, 100% |
| 43 | akseptlar | 6 | 214xx | 30K | 100% |
| 44 | to'lanadigan foizlar | 7.1, 7.3 | 224xx (22409 siz) | 30K | 100% |
| 45–47 | soliq; derivativ, uzaytirilgan; tranzit | 8; 9; 10 | 225xx; 228xx; 231xx | 47: jami | 100% |
| 48–51 | bank qog'ozlari, subordinar, akkreditiv depoziti, boshqa | 12, 13, 1.2.2.13, 14 | 236xx, 237xx, 22602, 298xx | 30K | 100% |
| 52 | boshqa majburiyatlar, alohida | 15 | 29830 | | 0% |
| 53–56 | ishlatilmagan kredit liniyalari | *kunlik qoldiq* | 91809 | | etalonda 0 |
| 57 | savdoni moliyalash | *kunlik qoldiq* | 909xx (90963, 90993 siz) | jami | 5% |
| 58 | **berilgan kafolatlar** | *kunlik qoldiq* | 90993 | jami | 5% |
| **59** | ***jami chiqim*** | | | | |

**Koeffitsient nimani bildiradi?** Yomon oyda pulning qancha qismi ketishini. Sug'urtalangan omonatchi xotirjam (5%), sug'urtasizi sergakroq (10%), yirik korxona moliyachisi birinchi kuniyoq olib ketadi (40%), boshqa bank esa hammasini (100%).

**Aholi muddatli depoziti nega "jami", 30 kungacha emas?** Yo'riqnomaning izohi: omonatchi pulini muddatidan oldin **foizini yo'qotmasdan** olib keta olsa, butun summa olinadi. Muddatli bo'lgani uni ushlab turmaydi. Shartnoma chinakam ushlab tursa, faqat 30 kun ichida tugaydigan qismi olinadi.

**Balansdan tashqari** schotlarda ishora hisob turiga bog'liq, shuning uchun **modul** (`ABS`) olinadi.

> [!WARNING]
> **"Ma'lumot yo'q" ni 0 bilan yashirmang.** Ishning birinchi bosqichida 53–58-qatorlarning manbasi tayyor emas edi. Ularga 0 emas, **NULL** yozildi: 0 "bunday majburiyat yo'q" degani bo'lardi, chiqim kam, LCR esa yaxshiroq ko'rinardi. Keyin 57 va 58 kunlik qoldiqdan to'ldirildi, 53–56 esa etalonda ham 0 ekani tasdiqlangach 0 bo'ldi.

### 3.4. 16.5 RSF: qancha barqaror pul kerak

Aktiv bankda qancha uzoq "qotib qolsa", shuncha ko'p barqaror pul talab qiladi. **≤6 oy** = savat 0–4, **6–12 oy** = 5, **≤1 yil** = 0–5, **>1 yil** = 6–10.

| Qator | Nima | 17-jadval | Savat | Koef. |
|---|---|---|---|---|
| 1–3 | naqd pul; MB dagi pul; MB krediti | 1; 2.2; 6.1 | jami | **0%** |
| 4 | 1-darajali HQLA qog'ozlari, bank hisoblari | 4.1, 3.1, 3.4.1, 3.2, 4.2, 4.5, 4.11 − 22.1 − 2.1 | jami | 5% |
| 5 | nobank va banklarga kredit (garovsiz qism) | 6.8, 6.9 (− .1 qismlari) | ≤6 oy | 10% |
| 6 | shundan 1-darajali qog'oz garovidagi | 6.8.1, 6.9.1 | ≤6 oy | 15% |
| 7 | banklardagi depozit, overnayt | 3.5, 3.4.2 | ≤6 oy | 15% |
| 8, 9 | 2A; 2B daraja HQLA (o'z koeffitsientidan keyin) | 16.2 dagi qatorlar | jami | 15%; 50% |
| 10 | garovda 6–12 oy band aktivlar | 22 | 6–12 oy | 50% |
| 11–13 | MB; nobank va banklar krediti; banklardagi depozit | 6.1; 6.8, 6.9; 3.5 | 6–12 oy | 50% |
| 14 | boshqa bank hisoblari; boshqa qog'ozlar | 3.3, 3.6; 4.9 | muddatsiz; ≤1 yil | 50% |
| **15–20** | **mijozlar krediti, qisqa** | 6.2; 6.3 + 6.4; 6.5; 6.6; 6.7; 3.7 + 7 | ≤1 yil | **50%** |
| 21–23 | past riskli kredit, uzoq (ipoteka va boshqa) | 6.3.1; 6.2.1; 6.7.1 | >1 yil | 65% |
| **24–29** | **mijozlar krediti, uzoq** (past risklilarsiz) | 6.2 … 7 | >1 yil | **85%** |
| 30, 31 | boshqa qog'ozlar; qimmatbaho metall | 4.9; 5 | >1 yil | 85% |
| 32–39 | uzoq bank depoziti va krediti; muddati o'tgan (8, 9, 11.5, 19); bino, mulk (15, 16); nomoddiy (17); 18; 4.14; 199xx | | | **100%** |
| 40 | 199xx ning qolgan qismi | *kunlik qoldiq* | | 0% |
| 41, 42 | uzoq garovdagi aktiv; olinadigan foizlar | 22; 11 − 11.2 − 11.5 + 12 | >1 yil; jami | 100% |
| 43, 44 | ishlatilmagan kredit liniyalari | 91809 | | 5% |
| 45, 46 | **savdoni moliyalash; kafolatlar** | 909xx; 90993 | jami | **10%** |
| 47 | derivativlar (sof) | | | 100% |
| **48** | ***jami RSF*** | | | |

> [!IMPORTANT]
> Kafolat 90993 ikki jadvalda ikki xil: 16.4 da **5%** (bir oyda ketishi mumkin bo'lgan pul), 16.5 da **10%** (uzoq muddatga kerak bo'lgan zaxira). Xato emas, savollar boshqa.

### 3.5. 16.6 ASF: bankda qancha barqaror pul bor

Teskari mantiq: majburiyat bankda qancha uzoq qolsa, shuncha barqaror.

| Qator | Manba | 18-jadval / schot | Savat | Koef. |
|---|---|---|---|---|
| **1** | **kapital** | *kunlik qoldiq*: 3xxxx + 4xxxx + 5xxxx | — | **100%** |
| 2–19 | hamma majburiyatning uzoq qismi | hamma qatorlar | >1 yil | 100% |
| 20 | derivativlar (sof) | | | 100% |
| 21–26 | **aholi, tadbirkor, kichik korxona, kafolatlangan** | 1.1.1.1, 1.1.1.3, 1.1.2.1; 1.2.1.1, 1.2.1.2, 1.2.2.1 | ≤1 yil | 95% |
| 27, 28, 31–34 | shular, kafolatlanmagan | 1.1.1.2, 1.1.1.4, 1.1.2.2; 1.2.1.3, 1.2.1.4, 1.2.1.5, 1.2.2.2 | ≤1 yil | 90% |
| 29, 30, 35–54 | yirik korxona, hukumat, davlat korxonasi, olingan kredit, REPO, bank qog'ozi | 1.1.2.3 dan boshlab, 4.x, 5.x, 12, 13 | ≤1 yil | 50% |
| 55–57 | MB, banklar, nobanklar | 2, 3, 4.2–4.4 | 6–12 oy | 50% |
| 59–70 | MB, banklar, nobanklar; aksept, foiz, soliq, tranzit, boshqa | shu qatorlar; 6–11, 14 | ≤6 oy; ≤1 yil | **0%** |
| **71** | ***jami ASF*** | | | |

**Kapital qayerdan?** 18-jadvalda kapital yo'q (u majburiyat emas). Etalonda u balansning "jami kapital" qatoridan olingan. Xuddi shu son 3-sinf (kapital), 4-sinf (yil boshidan daromad) va 5-sinf (xarajat, manfiy) qoldiqlari yig'indisidan chiqadi: yil davomidagi foyda hali kapitalga o'tkazilmagan, lekin u ham bankning o'z puli.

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
        ( 1, '1.1.1.1', 0, 10,   5),   -- aholi, kafolatlangan: jami
        ( 5, '1.1.1.2', 0, 10,  10),   -- aholi, kafolatlanmagan: jami
        (20, '1.2.2.5', 0,  2,  40),   -- hukumat, muddatli: 30 kungacha
        (36, '4.1',     0,  2, 100)    -- olingan kreditlar: 30 kungacha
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
)
-- har daraja cheklovgacha bo'lgan jamiga nisbatan kesiladi
SELECT report_date,
       ROUND(d1
             + LEAST(d2a, (d1 + d2a + d2b) * 0.40)
             + LEAST(d2b, (d1 + d2a + d2b) * 0.15)) AS hqla
FROM darajalar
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

## ❓ Tez-tez chiqadigan savollar

**LCR va NSFR farqi nima?** LCR = "bir oylik bo'ronga chidaymizmi" (tez pul). NSFR = "uyimiz qarzga qurilmaganmi" (uzoq aktivlar uzoq pul bilan qoplanganmi). Bank birida yaxshi, ikkinchisida yomon bo'lishi mumkin.

**17-jadval 1-darajali aktivlarni hisoblaydi, 16.2 ham. Farqi?** 17 hamma aktivni ko'rsatadi, 16.2 faqat tez sotiladiganini tanlab, foiz va cheklov qo'llaydi.

**Kredit 16.2 da bormi?** Yo'q. Kreditni ertaga sotib bo'lmaydi. U faqat 16.3 da, 30 kunda qaytadigan qismi bilan qatnashadi.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| 16.x tayyor 17/18 dan quriladi, noldan emas | Bitta manba, bitta haqiqat |
| Boshqa jamoaning jadvali o'zgartirilmaydi | Yetishmagan bo'lak kunlik qoldiqdan olinadi |
| Qoidalar alohida jadvalda: qator, manba, savat oralig'i, koeffitsient | Etalon o'zgarsa, SQL emas, ma'lumot o'zgaradi |
| Savatlar raqamlanadi va unpivot qilinadi | "Qaysi ustunlar" = `BETWEEN` |
| Erkin olinadigan pul → jami, chinakam muddatli → 30 kungacha | Faqat 30 kunda ketishi mumkin bo'lgan pul |
| HQLA cheklovi har bir ustunga alohida | Cheklov chiziqli emas |
| Sof chiqim har bir valyuta uchun alohida | `min()` har birida o'zicha ishlaydi |
| Tiyin ÷ 100 000, aktiv ishorasi teskari | Eng ko'p uchraydigan ikki xato |
| Tartib: 17, 18 → 16.2–16.6 → 16.1 | 16.1 boshqalarning jami qatorini o'qiydi |
| `INSERT OVERWRITE` + partition, sana parametrisiz | Qayta yuklash xavfsiz |

## ✍️ O'zingizni tekshiring

1. 1-daraja = 100, 2A (koeffitsientdan keyin) = 80, 2B (koeffitsientdan keyin) = 40. Jami HQLA nechaga teng?
2. 18-jadval qatorida: muddatsiz 10, 1-7 kun 20, 8-30 kun 30, 31-90 kun 40. "30 kungacha" oralig'i va 40% koeffitsient qancha beradi? "Jami" va 5% bo'lsa-chi?
3. Chiqim 200, kirim 190, HQLA 60. LCR nechaga teng? Cheklov bo'lmaganida-chi?
4. Nega 16.6 da kapital 18-jadvaldan olinmaydi?
5. Milliy valyutada chiqim 100, kirim 20; chet el valyutasida chiqim 100, kirim 180. Har biri uchun va jami uchun sof chiqimni toping.
6. 20208 schotidagi kafolatlanmagan 50 mlrd so'm (yirik mijoz) 16.4 ga qancha chiqim beradi? Yo'lini schotdan boshlab yozing.

<details markdown="1">
<summary>Javoblar</summary>

1. Jami 220. 2A chegarasi 88, 80 kesilmaydi. 2B chegarasi 220 × 15% = 33, 40 dan 33 olinadi. HQLA = 100 + 80 + 33 = **213**.
2. 30 kungacha: (10 + 20 + 30) × 0.4 = **24**. Jami: 100 × 0.05 = **5**.
3. min(190, 150) = 150; sof chiqim 50; LCR = 60 × 100 / 50 = **120%**. Cheklovsiz sof chiqim 10 va LCR 600% chiqardi.
4. Kapital bankning o'z puli, majburiyat emas. 18-jadval faqat majburiyatlarni ko'rsatadi. Kapital balansdagi 3, 4, 5-sinf hisoblar qoldig'idan olinadi.
5. Milliy: min(20, 75) = 20, sof 80. Chet el: min(180, 75) = 75, sof 25. Jami: chiqim 200, kirim 200, min(200, 150) = 150, sof **50** (80 + 25 = 105 emas).
6. 20208 → 18-jadval 1.1.2.4 (> 15 mlrd, kafolatlanmagan) → 16.4 ning 16-qatori, jami × 40% = **20 mlrd so'm**.

</details>

📁 **Haqiqiy hujjat va SQL:** `cb_reports/06_likvidlik_16_1_16_4/` (yopiq repo)

⬅️ [04 — 18-jadval](04-majburiyatlar-18.md) · ➡️ [Valyuta va operatsion risk: 6а, 6б](../w-crs055c/01-valyuta-riski.md), keyin [06 — Bozor riski: 6в, 6г, 6д](06-bozor-riski.md)
