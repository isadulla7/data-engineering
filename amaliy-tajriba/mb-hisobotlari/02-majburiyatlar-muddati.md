# 02 — 18-jadval: majburiyatlar muddati bo'yicha

> ⏱️ O'qish: 1,5 soat · 📊 Daraja: o'rta-yuqori · 🧩 SQL: `CASE` bilan savatga ajratish, grafikni bo'laklash, ulush bilan bo'lish, parametr bloki

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** bankning barcha majburiyatlari (depozitlar, olingan kreditlar, chiqarilgan qog'ozlar va boshqalar) **qachon qaytarilishi kerakligi** bo'yicha muddat savatlariga bo'lingan jadval. Qatorlar majburiyat turi, ustunlar muddat.

**Qayerda ishlatiladi:**

- MB ga oylik shakl tarkibida topshiriladi;
- likvidlik hisobotining (16.4, keyingi dars) **manbasi**: "30 kun ichida qancha pul chiqib ketishi mumkin" degan savol shu jadvaldan javob oladi.

**Maqsadi:** bank qaysi haftada, qaysi oyda qancha pul qaytarishi kerakligini ko'rish. Masalan, keyingi 7 kunda muddati tugaydigan depozitlar ko'p bo'lsa, shu hafta naqd pul tayyor turishi kerak.

**Muhit:** bu hisobot lakehouse'da emas, to'g'ridan-to'g'ri bankning asosiy tizimida (Oracle) yozildi.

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

## 3. Besh xil usul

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

Yo'riqnoma aniq javob bermagani uchun bu **parametr** qilindi (6-bo'lim).

## 4. Kafolat ulushi

Depozitlarni kafolatlash fondi bitta egaga ma'lum **limit**gacha qaytaradi. Shu sababli hisobotda depozitlar "kafolatlangan" va "kafolatlanmagan" qatorlarga bo'linadi.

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

**Katta mijozlar.** Majburiyati katta chegaradan oshgan mijozlar alohida qatorga ("_katta" varianti) chiqadi: MB yirik depozitchilarga bog'liqlikni ko'rmoqchi.

## 5. Qoidalar jadvali

Har bir hisob niqobi uchun bitta qator:

| niqob | usul | kafolatlangan qator | kafolatlanmagan qator | katta mijoz qatori |
|---|---|---|---|---|
| `Q1%` | Muddatsiz | 1.1.1.1 | 1.1.1.2 | 1.1.1.3 |
| `Q2%` | Shartnoma | 1.2.1.1 | 1.2.1.2 | 1.2.1.3 |
| `Q2715` | Foiz | 1.4 | 1.4 | 1.4 |
| `Q5%` | Kredit | 3.1 | 3.1 | 3.1 |

(Kodlar va qatorlar o'ylab topilgan.) Aniq hisob niqobdan ustun, 1-darsdagidek.

Qoidalar jadvali SQL ichida, bitta blokda. Boshqa joyga nusxalanmaydi: ikki joyda saqlansa, bir kun albatta farqlanib qoladi.

## 6. Parametr bloki: hal qilinmagan savollar uchun "tugma"

So'rov boshida bitta qatorli blok:

| Parametr | Qiymatlar | Nima o'zgaradi |
|---|---|---|
| Hisobot sanasi | sana | hamma narsa |
| Grafiksiz kredit rejimi | `END` / `MONTHLY` | 3-bo'lim |
| Kafolat doirasi | `OWNER` / `TYPE` | talab va muddatli birga yoki alohida |
| Kafolat egasi kaliti | mijoz / mijoz+valyuta / hisob / filial+mijoz | 4-bo'lim |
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

## 7. Natija va solishtirish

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

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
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

<details markdown="1">
<summary>Javoblar</summary>

1. 40 kun → **31-90 kun**. Muddati 5 kun oldin o'tgan → **muddatsiz** (istalgan payt talab qilinadi), agar yo'riqnoma shu hisob turi uchun boshqacha yozmagan bo'lsa.
2. Jami 200, ulush 100 / 200 = 1/2. 50 → 25 kafolatlangan + 25 kafolatlanmagan; 150 → 75 + 75.
3. Yo'riqnoma aniq javob bermaydi, ikkala usul ham asosli. Parametr bilan ikkalasini etalonga solishtirib ko'rsatish va qarorni mas'ul kishiga qoldirish mumkin.

</details>

📁 **Haqiqiy hujjat:** `cb_reports/07_980_18jadval/` (yopiq repo; to'liq so'rov va farq kitobi shu yerda)

⬅️ [Daromad va foiz](01-daromad-va-foiz.md) · ➡️ [Likvidlik bloki 16.1–16.6](03-likvidlik.md)
