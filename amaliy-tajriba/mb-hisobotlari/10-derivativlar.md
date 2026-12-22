# 10 — Derivativlar: forward va svop bitimlari

> ⏱️ O'qish: 45 daqiqa · 📊 Daraja: o'rta · 🧩 SQL: provodkalardan bitim tiklash, oyoqlarni juftlash, qo'lda to'ldiriladigan qo'shimcha jadval

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** bankning valyuta **forward** va **svop** bitimlari haqida ikki ma'lumotnoma:

- **shartnomalar:** har bir bitim: sanasi, summasi, valyutalari, kursi, holati (27 ga yaqin maydon);
- **kontragentlar:** bitimning ikkinchi tomoni: kim, qaysi davlatdan, qanday reytingi bor (11 ga yaqin maydon).

**Qayerda ishlatiladi:** MB banklarning bir-biriga va chet el banklariga nisbatan valyuta majburiyatlarini kuzatadi: kurs keskin o'zgarsa kim kimga qancha qarzdor bo'lib qoladi.

**Qaysi schotlardan:** balansdan tashqari **927xx** (va spot uchun 925xx). To'liq jadval [1-bo'limda](#1-bitim-tizimda-qanday-korinadi).

**Maqsadi:** buxgalteriya provodkalaridan har bir bitimni to'liq tiklash va uni to'g'ri kontragentga bog'lash.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Derivativ** (hosila instrument) | Narxi boshqa narsaga (bu yerda valyuta kursiga) bog'liq shartnoma. | Kelasi oyga kelishilgan narxda un sotib olish shartnomasi. |
| **Forward** | Bugun kelishib, kelajakdagi sanada belgilangan kursda valyuta almashish. | "Bir oydan keyin 1000 dollarni 12 600 dan olaman." |
| **Svop** | Ikki teskari almashuv birga: bugun dollarni so'mga, bir oydan keyin so'mni dollarga. | Do'stingizga bugun dollar berib so'm olasiz, oy oxirida qaytarib almashasiz. |
| **Oyoq** (leg) | Bitimning bir tomoni: sotib olinadigan valyuta yoki sotiladigan valyuta. Svopda oyoqlar ko'proq. | |
| **Balansdan tashqari hisob** | Hali pul ko'chmagan, lekin bank va'da bergan majburiyat yoziladigan hisob. | Kalendardagi "kelasi oy to'lov" eslatmasi. |
| **Kontragent** | Bitimning ikkinchi tomoni. | Kim bilan kelishdingiz. |
| **Kredit reytingi** | Reyting agentliklarining kontragent ishonchliligiga bahosi (AAA, BB+ ...). | Kredit tarixi bahosi. |

---

## 1. Bitim tizimda qanday ko'rinadi

Bankda "derivativlar" degan alohida jadval yo'q. Bitim **balansdan tashqari hisoblarda** provodka bo'lib yashaydi: har oyoq uchun alohida hisob guruhi bor (forward sotib olish, forward sotish, svop sotib olish, svop sotish).

| Bitim turi | Bank **sotadi** (majburiyat) | Bank **sotib oladi** (talab) |
|---|---|---|
| spot (2 ish kunigacha) | 92501 | 92503 |
| fyuchers | 92701 | 92705 |
| **forward** | **92709** | **92716** |
| yetkazib berilmaydigan forward (NDF) | 92710 | 92717 |
| opsion | 92724 | 92728 |
| **svop** | **92732** | **92736** |

Shu schotlar 6а jadvalida ham bor: o'ng ustun l2 (talab), chap ustun l3 (majburiyat), ya'ni [valyuta riski](../w-crs055c/01-valyuta-riski.md) bir manbadan oladi. Har bitim ikki provodka: masalan, forwardda dollar sotib olinsa, 92716 ga dollar, 92709 ga so'm yoziladi.

| Hodisa | Provodka |
|---|---|
| Bitim tuzildi | balansdan tashqari hisobga "ochilish" provodkasi |
| Bitim bajarildi | o'sha hisobdan "yopilish" provodkasi |

Demak bitimni tiklash = **ochilish provodkalarini topish va ularni bitimga yig'ish**.

```mermaid
flowchart TD
    A["Balansdan tashqari hisoblar<br/>(oxirgi 6 oy)"] --> B["Ochilish provodkalari"]
    B --> C["Hujjat ma'lumoti:<br/>raqam, to'lov maqsadi"]
    C --> D["Oyoqlarni juftlash:<br/>sotib olish + sotish"]
    D --> E["Shartnoma qatori"]
    C --> F["Kontragent nomi → mijoz"]
    F --> G["Kontragent qatori"]
    X["Qo'shimcha jadval:<br/>reyting"] --> G
    Y["Qo'shimcha jadval:<br/>maqsad va boshqalar"] --> E
    A --> Z{"Barcha oyoqlarda<br/>yopilish bormi?"}
    Z -->|"ha"| ST["Holat: yopilgan"]
    Z -->|"yo'q"| ST2["Holat: amalda"]
    ST --> E
    ST2 --> E
```

## 2. Oyoqlarni juftlash

Forward bitta bitim, lekin tizimda **ikki** provodka: bank 1000 dollar sotib oladi va 12 600 000 so'm sotadi. MB esa bitta qator so'raydi: "sotib olinadigan valyuta, summa; sotiladigan valyuta, summa; kurs".

Juftlash kaliti: bitta hujjat raqami yoki bitimga xos belgi ikkala oyoqda bir xil.

| Hujjat | Oyoq | Valyuta | Summa |
|---|---|---|---|
| F-001 | sotib olish | USD | 1 000 |
| F-001 | sotish | UZS | 12 600 000 |

→ bitta qator: USD 1 000 / UZS 12 600 000, kurs = 12 600.

(Sonlar o'ylab topilgan.)

Juftlanmagan oyoq qolsa, bu xato signali: provodka yo'qolgan yoki kalit noto'g'ri. DQ so'rovi "juftsiz oyoqlar" sonini 0 deb kutadi.

## 3. Holat: barcha oyoqlar yopilganmi

Svopda to'rt oyoq bo'lishi mumkin. Bitim **faqat** hamma oyog'ida yopilish provodkasi bo'lganda yopilgan hisoblanadi. Bitta oyoq yopilib, ikkinchisi ochiq bo'lsa, bitim hali amalda.

```sql
CASE WHEN COUNT(*) = COUNT(yopilish_sana) THEN 1 ELSE 0 END AS yopilgan
```

`COUNT(ustun)` NULL larni sanamaydi: hamma oyoqda yopilish sanasi bo'lsa, ikki son teng.

## 4. Ikki ma'lumotnoma, bitta kalit

Shartnomada "kontragent ID" maydoni bor, kontragent ma'lumotnomasida esa "ID" maydoni. MB ularni bir-biriga ulaydi. Ikkalasi **bir xil manbadan** (bankdagi mijozning yagona ID si) olinishi shart. Bitta faylda mijoz kodi, ikkinchisida ichki ID yozilsa, platforma bog'lanishni topa olmaydi va ikkala faylni rad etadi.

Kontragent ko'pincha boshqa bank. U bankning mijozlar bazasida bank nomi bo'yicha topiladi. Kontragent bank bo'lsa, faoliyat turi kodi har doim "bank faoliyati" bo'ladi.

## 5. Tizimda yo'q maydonlar: qo'shimcha jadval

Ba'zi maydonlar bankning asosiy tizimida umuman saqlanmaydi:

- kontragentning xalqaro reytingi (uchta agentlik shkalasi bo'yicha);
- bitim maqsadi (xedjlash, savdo va hokazo).

Ularni SQL ichiga qattiq yozib qo'yish xato: ertaga yangi kontragent kelsa SQL ni o'zgartirish kerak bo'ladi. Buning o'rniga kichik **qo'shimcha jadval** yaratildi: kontragent ID → reyting; bitim ID → maqsad. Uni mas'ul xodim qo'lda to'ldiradi, SQL esa undan o'qiydi.

```mermaid
flowchart LR
    U["Mas'ul xodim"] -->|"qo'lda to'ldiradi"| X["Qo'shimcha jadval"]
    T["Asosiy tizim"] --> S["SQL"]
    X --> S
    S --> R["Ma'lumotnoma"]
```

**Ishga tushirish tartibi:** avval qo'shimcha jadvallar yaratilib to'ldiriladi, keyin shartnomalar va kontragentlar so'rovlari.

Bitim maqsadi uchun tizimda hech qanday manba yo'q edi, shuning uchun hamma bitimga bitta qiymat qo'yildi. Bu **bank qarori** va hujjatda ochiq savol sifatida turibdi: bank tasdiqlashi kerak.

> [!TIP]
> **Saboq:** "tizimda yo'q" maydonni hech qachon jim to'ldirmang. Qo'shimcha jadval + kim to'ldirishi + hujjatdagi ochiq savol: uchalasi birga.

## ❓ Tez-tez chiqadigan savollar

**Bitim foydasi yoki zarari qayerda?** Balansda: qayta baholash foydasi 169xx (17-jadval, 14-qator), zarari 228xx (18-jadval, 9-qator). 927xx faqat bitim summasini saqlaydi.

**Bitim yo'q oyda nima topshiriladi?** Bo'sh fayl. "Bitim yo'q" ham javob, lekin u schotlar qoldig'i va aylanmasi 0 ekani bilan tasdiqlanadi.

**Spot nega derivativ ro'yxatida yo'q?** Spot ikki kun ichida yopiladi, bu oddiy ayirboshlash. Lekin valyuta riskida u ham hisobga olinadi.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Bitim balansdan tashqari provodkalardan tiklanadi | Alohida derivativlar jadvali yo'q |
| Oyoqlar bitta kalit bilan juftlanadi | MB bitimni bitta qatorda so'raydi |
| Juftsiz oyoqlar = 0 | Aks holda provodka yo'qolgan |
| Yopilgan = barcha oyoqlar yopilgan | Bitta oyoq yopilishi yetmaydi |
| Ikki ma'lumotnomada bitta ID manbasi | Platforma ularni ulaydi |
| Tizimda yo'q maydon → qo'shimcha jadval | Qo'lda to'ldiriladi, SQL o'zgarmaydi |

## ✍️ O'zingizni tekshiring

1. Svopning 4 oyog'idan 3 tasida yopilish provodkasi bor. Holat qanday?
2. Shartnomada kontragent sifatida mijoz kodi, kontragent faylida esa ichki ID yozildi. Nima bo'ladi?
3. Nega reytingni `CASE WHEN kontragent = ... THEN 'BB+'` deb SQL ga yozib qo'ymadik?

<details markdown="1">
<summary>Javoblar</summary>

1. Amalda (yopilmagan): hamma oyoq yopilishi kerak.
2. Platforma ikki faylni bog'lay olmaydi va rad etadi.
3. Yangi kontragent yoki reyting o'zgarishi har safar SQL ni o'zgartirishni talab qiladi. Qo'shimcha jadvalni biznes o'zi yangilaydi.

</details>

📁 **Haqiqiy hujjat:** `cb_reports/10_derivativlar/` (yopiq repo; maydonlar xaritasi shu yerda)

⬅️ [09 — Bog'liq shaxslar](09-bogliq-shaxslar.md) · ➡️ [11 — Kredit modeli (CRED)](11-kredit-modeli.md)
