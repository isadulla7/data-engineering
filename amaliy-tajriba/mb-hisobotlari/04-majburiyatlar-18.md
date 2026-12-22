# 04 — 18-jadval: majburiyatlar muddati bo'yicha

> ⏱️ O'qish: 2 soat · 📊 Daraja: o'rta-yuqori · 🧩 SQL: `CASE` bilan savatga ajratish, grafikni bo'laklash, ulush bilan bo'lish, parametr bloki

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** bankning barcha majburiyatlari (depozitlar, olingan kreditlar, chiqarilgan qog'ozlar va boshqalar) **qachon qaytarilishi kerakligi** bo'yicha muddat savatlariga bo'lingan jadval. Qatorlar majburiyat turi, ustunlar muddat.

**Qayerda ishlatiladi:**

- MB ga oylik shakl tarkibida topshiriladi;
- likvidlik hisobotining (16.4 va 16.6, keyingi dars) hamda 6г va 6д bozor riskining **manbasi**: "30 kun ichida qancha pul chiqib ketishi mumkin" degan savol shu jadvaldan javob oladi.

**Maqsadi:** bank qaysi haftada, qaysi oyda qancha pul qaytarishi kerakligini ko'rish. Masalan, keyingi 7 kunda muddati tugaydigan depozitlar ko'p bo'lsa, shu hafta naqd pul tayyor turishi kerak.

**Qaysi schotlardan:** faqat **2-sinf** (majburiyatlar). Kapital (3-sinf) bu yerga kirmaydi. Jami qator 1-jadvaldagi jami majburiyatlarga teng bo'lishi shart. Har qatorning schotlari [3-bo'limda](#3-har-qator-qaysi-schotlardan).

**17-jadvaldan farqi:** u "bizga qachon qaytadi" deydi, bu esa "biz qachon qaytaramiz" deydi. Savatlar bir xil, shuning uchun ikkalasini yonma-yon qo'yib, qaysi oyda pul yetishmasligini ko'rish mumkin.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Majburiyat** | Bank boshqalarga qaytarishi kerak bo'lgan pul. Depozit bank uchun majburiyat. | Do'stingizdan olgan qarzingiz. |
| **Muddat savati** (maturity bucket) | Muddat oralig'i: "1-7 kun", "8-30 kun", "1-2 yil"... Har bir summa bittasiga tushadi. | Pochta saralash qutilari: "shu hafta", "shu oy", "keyinroq". |
| **Talab qilib olinadigan** (muddatsiz) | Mijoz istalgan kuni olib ketishi mumkin bo'lgan pul. | Hamyondagi pul. |
| **Muddatli** | Shartnomada tugash sanasi bor. | Bir yilga qo'yilgan omonat. |
| **Qaytarish grafigi** | Qarzni bir necha bo'lakda, belgilangan sanalarda qaytarish jadvali. | Telefonni 12 oyga bo'lib to'lash. |
| **Depozitlarni kafolatlash** | Bank bankrot bo'lsa, maxsus fond aholiga ma'lum chegaragacha pulni qaytaradi. | Sug'urta: zarar chegaragacha qoplanadi. |
| **Kafolatlangan ulush** | Mijoz pulining fond qaytaradigan qismi. | 300 ning 200 tasi sug'urtalangan: ulush 2/3. |
| **Katta mijoz** | Majburiyati belgilangan chegaradan oshgan mijoz; alohida qatorda ko'rsatiladi. | Bankning eng yirik 10 ta depozitchisi. |
| **Parametr bloki** | So'rov boshida "sozlash tugmalari": sana, rejim, limitlar. | Kir yuvish mashinasidagi rejim tanlagich. |
| **Sverka fayli** | Etalon bilan solishtirish uchun Excel shablon. | Javoblar kaliti. |

---

## 1. Umumiy yo'l

```mermaid
flowchart TD
    S["Hisobot sanasidagi qoldiqlar<br/>(faqat majburiyat hisoblari)"] --> R{"Qoidalar jadvali:<br/>bu hisob turi uchun usul"}
    R -->|"Muddatsiz"| NT[Muddatsiz savat]
    R -->|"Belgilangan savat"| FIX["1-7 kun yoki 8-30 kun"]
    R -->|"Shartnoma"| T["Tugash sanasi → savat"]
    R -->|"Foiz"| I["Keyingi foiz to'lovi → savat"]
    R -->|"Kredit"| C["Grafik bo'yicha<br/>bo'laklarga bo'linadi"]
    NT --> G{"Kafolat:<br/>ulush bilan bo'lish"}
    FIX --> G
    T --> G
    I --> G
    C --> G
    G --> L["Qator: kafolatlangan / kafolatlanmagan /<br/>katta mijoz"]
    L --> A["Sverka qatorlari bo'yicha yig'ish,<br/>ming so'm"]
```

## 2. Muddat savatlari

| Savat | Shart (hisobot sanasidan necha kun) |
|---|---|
| Muddatsiz | talab qilib olinadi |
| 1-7 kun | 1 ≤ kun ≤ 7 |
| 8-30 kun | 8 ≤ kun ≤ 30 |
| 31-90 kun | ... |
| 91-180, 181-365, 366-730 kun | ... |
| 2-3 yil, 3-5, 5-10 yil | ... |
| 10 yildan ortiq | |

Savatga ajratish bitta `CASE`:

```sql
CASE
    WHEN usul = 'MUDDATSIZ'          THEN 'NT'
    WHEN tugash <= hisobot_sana      THEN 'NT'   -- muddati o'tgan
    WHEN tugash - hisobot_sana <= 7  THEN 'D1_7'
    WHEN tugash - hisobot_sana <= 30 THEN 'D8_30'
    -- ...
    ELSE 'Y10_PLUS'
END
```

**Tuzoq: muddati o'tgan shartnoma.** Tugash sanasi hisobot sanasidan oldin, lekin pul hali qaytmagan. Kunlar soni manfiy chiqadi va `CASE` uni "1-7 kun" ga tashlab yuboradi. Aslida muddati o'tgan pulni mijoz istalgan payt talab qilishi mumkin, ya'ni u **muddatsiz** savatga qo'yildi. Shuning uchun `CASE` ning birinchi shartlaridan biri `tugash <= hisobot_sana → 'NT'`. Bir nechta hisob turi uchun yo'riqnoma bu holatni aniq "1-7 kun" deb belgilagan: ular qoidalar jadvalida alohida.

## 3. Har qator qaysi schotlardan

"Usul" ustuni muddat qayerdan olinishini bildiradi, keyingi bo'limda tushuntiriladi.

### 1. Depozitlar: talab qilib olinguncha (1.1)

| Kimniki | Schotlar | Kafolatlangan qator | Kafolatlanmagan qator |
|---|---|---|---|
| **jismoniy shaxslar** | 20206, 22616, 22617, 22618, 22621, 22644 | 1.1.1.1 | 1.1.1.2 |
| yakka tartibdagi tadbirkorlar | 20218, 22619 | 1.1.1.3 | 1.1.1.4 |
| eskrou hisoblar | 22650 | 1.1.1.5 | — |
| **xususiy korxona**, jami puli ≤ 15 mlrd so'm | 20208 | 1.1.2.1 | 1.1.2.2 |
| **xususiy korxona**, jami puli > 15 mlrd so'm | 20208 | 1.1.2.3 | 1.1.2.4 |
| hukumat | 20202, 20203, 20204 | — | 1.1.2.5 |
| davlat korxonalari | 20210 | — | 1.1.2.6 |
| nodavlat notijorat tashkilotlar | 20212 | 1.1.2.7 | 1.1.2.8 |
| chet el investitsiyali korxonalar | 20214 | 1.1.2.9 | 1.1.2.10 |
| nobank moliya muassasalari | 20216 | — | 1.1.2.11 |
| boshqalar | 20296, 202xx va 226xx ning qolgani | — | 1.1.2.12 |

Usul: **muddatsiz**, chunki mijoz istalgan kuni olib ketishi mumkin.

### 1. Depozitlar: muddatli (1.2)

| Kimniki | Schotlar | Kafolatlangan qator | Kafolatlanmagan qator |
|---|---|---|---|
| **jismoniy shaxslar** | 20406, 20606, 22632 | 1.2.1.1 | 1.2.1.3 |
| yakka tartibdagi tadbirkorlar | 20418, 20618 | 1.2.1.2 | 1.2.1.5 |
| jismoniy shaxslarning boshqa muddatli puli | 22628 | — | 1.2.1.4 |
| jamg'arma va depozit sertifikatlari | 23604, 23606 | — | 1.2.1.3 |
| **xususiy korxona** ≤ 15 mlrd | 20408, 20608 | 1.2.2.1 | 1.2.2.2 |
| **xususiy korxona** > 15 mlrd | 20408, 20608 | 1.2.2.3 | 1.2.2.4 |
| hukumat | 20402–20404, 20602–20605 | — | 1.2.2.5 |
| davlat korxonalari | 20410, 20610 | — | 1.2.2.6 |
| nodavlat notijorat tashkilotlar | 20412, 20612 | 1.2.2.7 | 1.2.2.8 |
| chet el investitsiyali korxonalar | 20414, 20614 | 1.2.2.9 | 1.2.2.10 |
| nobank moliya muassasalari | 20416, 20616 | — | 1.2.2.11 |
| boshqalar | 20496, 20696 | — | 1.2.2.12 |
| akkreditiv depozitlari | 22602 | — | 1.2.2.13 |

Usul: **shartnoma** (tugash sanasi).

Sertifikatlar (23604, 23606) yo'riqnomada ham 1.2.1.5, ham 12.2 / 12.3-qatorlarda tilga olingan. Etalonda ular 1.2.1.3 da edi, biz ham shunday qildik. Muhimi: ular **bitta** joyda bo'lsin.

### 2–16. Qolgan majburiyatlar

| Qator | Nomi | Schotlar | Usul |
|---|---|---|---|
| 2 | Markaziy bankka qarz | 208xx | shartnoma |
| 3 | boshqa banklarning bizdagi puli | 210xx (uzoq muddatlisi 21042 → 3.1) | shartnoma |
| 4.1 | olingan kreditlar | 21604, 21605, 21610, 21696, 22004, 22005, 22010, 22012, 22026, 22096 | **grafik** |
| 4.2 | nobank tashkilotlardan kredit | 21624, 22024 | grafik |
| 4.3 | banklardan kredit | 21606, 22006, 22102 | grafik |
| 4.4 | Markaziy bankdan kredit | 21602, 21612, 21613, 22002, 22013 | grafik |
| 4.5 | lizing majburiyati | 22104 | grafik |
| 5.1–5.5 | REPO bo'yicha **sotilgan** qog'ozlar (daraja bo'yicha: 1, 2A, MB va hukumat, 2B, boshqa) | 223xx | belgilangan: 8–30 kun |
| 6 | to'lanmagan akseptlar | 214xx | shartnoma |
| 7.1 | to'lanadigan foizlar | 224xx ning qolgani | keyingi foiz sanasi |
| 7.2 | bosh ofis–filialga foiz | 22409 | keyingi foiz sanasi |
| 7.3 | banklarga foiz | 22406, 22407 | keyingi foiz sanasi |
| 8 | soliqlar | 225xx | belgilangan: 1–7 kun |
| 9 | derivativ zarari, uzaytirilgan daromad | 228xx | muddatsiz |
| 10 | bank kartalariga o'tadigan tranzit pul | 231xx | belgilangan: 1–7 kun |
| 11 | operatsion depozitlar, kliring | 232xx, 22642 | muddatsiz |
| 12 | bank chiqargan qimmatli qog'ozlar | 236xx (604, 606 dan tashqari) | shartnoma |
| 13 | subordinar qarz | 237xx | shartnoma |
| 14 | boshqa majburiyatlar | 234xx, 235xx, 298xx (29830 siz) | 29807, 29842 muddatsiz; 29802, 29810 1–7; qolgani 8–30 kun |
| 15 | boshqa majburiyatlar, alohida | 29830 | belgilangan: 8–30 kun |
| **16** | ***jami majburiyatlar*** | hammasi | 1-jadvalning 29-qatoriga teng |

> [!NOTE]
> **Nega 226xx bir necha qatorga sochilgan?** 226 "mijozlarning boshqa pullari" guruhi: karta, elektron hamyon, akkreditiv, eskrou. Egasi har xil bo'lgani uchun har schot alohida ko'rib chiqiladi. Avval aniq schotlar (22616, 22650 ...), keyin "226 ning qolgani". Yangi 226xx schoti ochilsa, u "boshqalar"ga tushadi: vaqti-vaqti bilan ro'yxatni yangilash kerak.

## 4. Besh xil usul

Har xil majburiyatning muddati har xil aniqlanadi. Qaysi hisob qaysi usul bilan ishlashi **qoidalar jadvalida**:

| Usul | Qachon | Muddat qayerdan |
|---|---|---|
| **Muddatsiz** | joriy hisoblar, talab qilib olinadigan depozitlar | savat doim "muddatsiz" |
| **Belgilangan savat** | yo'riqnoma shu turni aniq savatga qo'ygan | qoidada yozilgan |
| **Shartnoma** | muddatli depozitlar | shartnoma tugash sanasi |
| **Foiz** | hisoblangan, lekin to'lanmagan foizlar | foiz to'lash grafigidagi keyingi sana |
| **Kredit** | bank olgan kreditlar | qaytarish grafigi, bo'laklab |

**Aholi depoziti uchun "kutilgan yopilish sanasi".** Ko'p omonatlar avtomatik uzaytiriladi. Shartnomadagi birinchi tugash sanasi o'tib ketgan, lekin omonat davom etyapti. Shuning uchun tizimdagi "kutilgan yopilish sanasi" (uzaytirishlarni hisobga olgan) ishlatiladi.

### Kreditni grafik bo'yicha bo'laklash

Bank boshqa bankdan 120 birlik qarz olgan, grafik bo'yicha har 3 oyda 30 qaytaradi. Hisobot sanasida qoldiq 120:

| To'lov sanasi | Summa | Savat |
|---|---|---|
| 20 kundan keyin | 30 | 8-30 kun |
| 110 kundan keyin | 30 | 91-180 |
| 200 kundan keyin | 30 | 181-365 |
| 290 kundan keyin | 30 | 181-365 |

Qoldiq bitta savatga emas, to'rt bo'lakda uch savatga tushdi.

**Grafikning qaysi versiyasi?** Grafik vaqt o'tishi bilan o'zgaradi (qayta tuzilish, muddatidan oldin to'lov). O'tgan sana uchun hisobot qurilganda **o'sha sanada amal qilgan** versiya kerak: joriy grafik yoki arxivdagi versiya. Hozirgi grafikni olsa, natija o'tmishni noto'g'ri ko'rsatadi.

**Grafigi yo'q kredit.** Ikki yo'l bor, ikkalasi ham asosli:

- butun qoldiq tugash sanasiga;
- tugash sanasigacha oyma-oy teng bo'laklarga.

Yo'riqnoma aniq javob bermagani uchun bu **parametr** qilindi (7-bo'lim).

## 5. Kafolat ulushi

Depozitlarni kafolatlash fondi bitta egaga ma'lum **limit**gacha qaytaradi. Shu sababli hisobotda depozitlar "kafolatlangan" va "kafolatlanmagan" qatorlarga bo'linadi. Bizning ishda chegara bitta egaga **200 mln so'm** edi.

**Bu bo'linish nimaga kerak?** Sug'urtalangan omonatchi vahima paytida ham bankka yugurmaydi, sug'urtalanmagani esa yuguradi. Shuning uchun 16.4 da birinchisiga 5%, ikkinchisiga 10% chiqim koeffitsienti qo'yiladi.

O'ylab topilgan misol: limit 200, mijozda ikki omonat:

| Omonat | Qoldiq | Savat |
|---|---|---|
| A | 100 | 1-7 kun |
| B | 200 | 91-180 |
| **Jami egada** | **300** | |

Kafolatlangan ulush = limit / jami = 200 / 300 = **2/3**. Har omonat shu ulush bilan bo'linadi:

| Omonat | Kafolatlangan | Kafolatlanmagan |
|---|---|---|
| A (1-7 kun) | 66.7 | 33.3 |
| B (91-180) | 133.3 | 66.7 |
| **Jami** | **200** | **100** |

Jami egada 200 dan kam bo'lsa, ulush 1 (hammasi kafolatlangan).

**Qiyin savol: "ega" kim?** Bitta odam:

- bir nechta valyutada omonat ochgan bo'lishi mumkin;
- turli filiallarda turli mijoz kodi bilan turishi mumkin;
- talab qilib olinadigan va muddatli omonatlarni alohida yoki birga hisoblash mumkin.

Limitni qaysi guruh bo'yicha qo'llash natijani sezilarli o'zgartiradi. Etalon qaysi qoidani ishlatganini bilmaganimiz uchun bu ham parametr qilindi.

**Katta mijozlar.** Xususiy korxonaning **hamma** hisoblaridagi puli birga 15 mlrd so'mdan oshsa, u boshqa qatorga (1.1.2.3 / 1.1.2.4, 1.2.2.3 / 1.2.2.4) tushadi. Yirik mijoz ketsa bankka og'irroq, shuning uchun 16.4 da unga 20% va 40% koeffitsient qo'yiladi. Diqqat: chegara bitta hisobga emas, mijozning hisoblari **yig'indisiga** qo'llanadi. Bir korxonada 9 mlrd va 8 mlrd bo'lsa, ikkalasi ham "katta" qatorga ketadi.

## 6. Qoidalar jadvali

Har bir hisob niqobi uchun bitta qator:

| niqob | usul | kafolatlangan | kafolatlanmagan | katta, kafolatlangan | katta, kafolatlanmagan |
|---|---|---|---|---|---|
| `20206` | Muddatsiz | 1.1.1.1 | 1.1.1.2 | | |
| `20608` | Shartnoma | 1.2.2.1 | 1.2.2.2 | 1.2.2.3 | 1.2.2.4 |
| `22406` | Foiz | 7.3 | | | |
| `21606` | Kredit | 4.3 | | | |
| `223%` | Belgilangan savat | 5.1 | | | |
| `202%` | Muddatsiz | 1.1.2.12 | | | |

Aniq schot niqobdan ustun, 2-darsdagidek: `20206` avval o'z qatorini topadi, `202%` faqat ro'yxatda yo'q schotlarga ishlaydi.

Qoidalar jadvali SQL ichida, bitta blokda. Boshqa joyga nusxalanmaydi: ikki joyda saqlansa, bir kun albatta farqlanib qoladi.

## 7. Parametr bloki: hal qilinmagan savollar uchun "tugma"

So'rov boshida bitta qatorli blok:

| Parametr | Qiymatlar | Nima o'zgaradi |
|---|---|---|
| Hisobot sanasi | sana | hamma narsa |
| Grafiksiz kredit rejimi | `END` / `MONTHLY` | 4-bo'lim |
| Kafolat doirasi | `OWNER` / `TYPE` | talab va muddatli birga yoki alohida |
| Kafolat egasi kaliti | mijoz / mijoz+valyuta / hisob / filial+mijoz | 5-bo'lim |
| Kafolat limiti | summa | |
| Katta mijoz chegarasi | summa | |

Nega parametr? Chunki etalon qaysi variantda qurilganini bilmaymiz. Parametr bilan har variantni bir necha soniyada sinab, qaysi biri etalonga yaqinroq ekanini ko'rish mumkin. Qaror esa metodologiya egasiniki: data engineer variantlar va har birining natijasini ko'rsatadi.

```mermaid
flowchart LR
    P["Parametr bloki"] --> Q["Bitta so'rov"]
    Q --> R1["Variant 1 natijasi"]
    Q --> R2["Variant 2 natijasi"]
    R1 --> F["Farq kitobi"]
    R2 --> F
    E["Etalon"] --> F
    F --> D["Metodologiya egasi<br/>qaror qiladi"]
```

## 8. Natija va solishtirish

Ichki qatorlar (masalan, 1.1.1.1 ... 1.2.2.4) sverka faylidagi tartibda yig'iladi; jami qatorlar ichki qatorlar yig'indisi. Natija ming so'mda, sverka faylidagi aniq kataklarga qo'yiladigan tartibda chiqadi: nusxalab qo'yish bilan tamom.

**Farq kitobi** (Excel) uchta varaqdan:

| Varaq | Nima |
|---|---|
| Bizniki | SQL natijasi |
| Etalon | topshirilgan hisobotdan shu kataklar |
| Farq | faqat farqi ruxsat etilgan chegaradan (bir necha ming so'm, yaxlitlash shovqini) katta qatorlar |

Natija: qatorlarning taxminan uchdan ikki qismi mos. Qolgan farqlarning ko'pi ikki joyda to'plangan: kafolat egasi qoidasi va bitta bitim turining ikki qatorda sanalishi. Ikkalasi ham metodologik savol, SQL xatosi emas.

> [!TIP]
> **Saboq:** farqlarni "SQL xatosi" va "qoida noaniq" guruhlariga ajrating. Birinchisini o'zingiz tuzatasiz, ikkinchisini variantlar bilan birga mas'ul kishiga olib borasiz.

## ❓ Tez-tez chiqadigan savollar

**Schot bitta (20206), qator ikkita. Pul qanday bo'linadi?** Schot faqat "bu aholi puli" deydi. Kafolatlangan va kafolatlanmagan qism egasining jami puliga qarab hisoblanadi (5-bo'lim). Ya'ni qator = schot + hisob-kitob.

**Kredit bu yerda majburiyatmi? Bank kredit beradi-ku.** 216, 220, 221 bank **olgan** kreditlar (boshqa bankdan, Markaziy bankdan). Bank **bergan** kreditlar aktiv, ular 17-jadvalda.

**17-jadvalda grafik oxiridan qoplanadi, bu yerda ham shundaymi?** Yo'q. Olingan kreditda etalon grafikni **boshidan** (eng yaqin to'lovdan) to'ldiradi, ortiqchasi muddatsizga ketadi. Mantiqi: bankning o'zi to'lovchi, eng yaqin to'lovni ehtiyot bilan to'liq ko'rsatadi. Ikki jadvalda ikki xil qoida ekanini eslab qoling.

**Nega REPO doim 8–30 kunda?** Bankda bunday bitimlar qisqa muddatli va etalonda hammasi shu savatda edi. Uzunroq bitim paydo bo'lsa, bitim sanasini ishlatish kerak bo'ladi.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Faqat 2-sinf; oxirgi ikki raqam egasini bildiradi (06 aholi, 08 korxona) | Qator schotdan topiladi |
| 200 mln: kafolat; 15 mlrd: katta mijoz | Ikkalasi ham mijozning **jami** puliga qo'llanadi |
| Har hisob turi uchun usul qoidalar jadvalida | Usul o'zgarsa bir joyda tuzatiladi |
| Muddati o'tgan summa muddatsiz savatga | Istalgan payt talab qilinishi mumkin |
| Kredit grafik bo'yicha bo'laklanadi | Bitta qoldiq bir necha savatga tushadi |
| Grafikning hisobot sanasidagi versiyasi | Hozirgi grafik o'tmishni buzadi |
| Kafolat ulushi = limit / egadagi jami | Har bo'lak shu ulush bilan bo'linadi |
| Noaniq qoida → parametr | Variantlarni tez solishtirish mumkin |

## ✍️ O'zingizni tekshiring

1. Shartnoma tugash sanasi hisobot sanasidan 40 kun keyin. Qaysi savat? 5 kun **oldin** bo'lsa-chi?
2. Limit 100. Mijozda 50 (muddatsiz) va 150 (1 yil) omonat. Har biri qanday bo'linadi?
3. Nega grafigi yo'q kredit uchun bitta qoida tanlab qo'ya qolmadik?
4. Korxonaning 20208 da 10 mlrd, 20608 da 7 mlrd so'mi bor. Qaysi qatorlarga tushadi?

<details markdown="1">
<summary>Javoblar</summary>

1. 40 kun → **31-90 kun**. Muddati 5 kun oldin o'tgan → **muddatsiz** (istalgan payt talab qilinadi), agar yo'riqnoma shu hisob turi uchun boshqacha yozmagan bo'lsa.
2. Jami 200, ulush 100 / 200 = 1/2. 50 → 25 kafolatlangan + 25 kafolatlanmagan; 150 → 75 + 75.
3. Yo'riqnoma aniq javob bermaydi, ikkala usul ham asosli. Parametr bilan ikkalasini etalonga solishtirib ko'rsatish va qarorni mas'ul kishiga qoldirish mumkin.
4. Jami 17 mlrd > 15 mlrd, demak "katta" qatorlar: 20208 → 1.1.2.3 va 1.1.2.4, 20608 → 1.2.2.3 va 1.2.2.4. Kafolatlangan qismi birga faqat 200 mln so'm.

</details>

📁 **Haqiqiy hujjat:** `cb_reports/07_980_18jadval/` (yopiq repo; to'liq so'rov va farq kitobi shu yerda)

⬅️ [03 — 17-jadval](03-aktivlar-17.md) · ➡️ [05 — Likvidlik bloki 16.1–16.6](05-likvidlik.md)
