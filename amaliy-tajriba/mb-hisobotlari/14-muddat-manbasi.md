# 14 — Muddatni manbadan olish: omonat, shartnoma, grafik

> ⏱️ O'qish: 1,5 soat · 📊 Daraja: o'rta-yuqori · 🧩 SQL: versiyali jadval, `ROW_NUMBER`, ulush bilan bo'lish, `DATEDIFF`

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

[4-dars](04-majburiyatlar-18.md) summani muddat savatlariga bo'lishni o'rgatadi. Bu dars undan oldingi savolga javob beradi: **hisob uchun tugash sanasi qayerda yozilgan va unga qanday yetib boriladi?**

**Qayerda ishlatiladi:** 17 va 18-jadval, likvidlik (LCR faqat 30 kunni, NSFR 1 yildan uzog'ini so'raydi) va [moliyaviy barqarorlik](12-barqarorlik-korsatkichlari.md)dagi "1 yilgacha majburiyat".

**Maqsadi:** jami summa to'g'ri bo'lib, faqat savatlari noto'g'ri bo'lgan holatni tuzata olish. Bu eng ko'p uchraydigan farq turi: jami teng, shuning uchun uni sezish qiyin.

**Qaysi schotlardan:**

| Hisoblar | Nima | Muddat manbasi |
|---|---|---|
| 20406, 20606, 22632 | aholi omonatlari | omonat daftari |
| 204xx, 206xx ning qolgani | korxona depozitlari | depozit shartnomasi |
| 216xx, 220xx | bank olgan kreditlar | qaytarish grafigi |
| 224xx | to'lanadigan foizlar | grafikdagi keyingi foiz sanasi |
| 22602 | akkreditiv qoplamasi | akkreditiv hujjati |
| 163xx | olinadigan foizlar | kreditning keyingi to'lov sanasi |

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Bog'lovchi jadval** | "Bu hisob shu shartnomaniki" degan ro'yxat. | Garderob raqami: raqam → palto. |
| **Versiyali jadval** | O'zgarishda eski qator o'chmaydi, yangisi qo'shiladi. | Pasport almashtirdingiz, eskisining nusxasi arxivda qoldi. |
| **Grafik** | Qarz qachon va qanchadan qaytarilishi. | Telefon uchun bo'lib to'lash jadvali. |
| **Hisob boshi** | Muddat qaysi kundan boshlab sanaladi. | "10 kundan keyin" desa, qaysi kundan? |

---

## 1. Yo'l: hisobdan sanagacha

Balansda faqat hisob raqami va qoldiq bor. Sana boshqa jadvalda, oraliqda bir yoki ikki bekat bo'ladi:

```mermaid
flowchart LR
    H["Hisob va qoldiq"] --> L["bog'lovchi jadval<br/>hisob → shartnoma"]
    L --> S["shartnoma<br/>tugash sanasi"]
    L --> G["qaytarish grafigi<br/>sana + summa"]
    H --> O["omonat daftari<br/>hisob → tugash sanasi"]
    H --> K["akkreditiv hujjati"]
```

> [!TIP]
> **Birinchi savol: "bu hisob qaysi modulda ochilgan?"** Aholi omonatlari depozit shartnomalari jadvalida umuman yo'q edi, chunki ular boshqa modulda ochiladi. Bog'lovchi jadvaldan "0 ta moslik" chiqsa, bu ma'lumot yo'q degani emas, noto'g'ri eshikni taqillatdingiz degani.

## 2. Shartnoma: sanadagi versiya

Shartnoma uzaytirilsa, tugash sanasi o'zgaradi. O'tgan kun uchun hisobotda **o'sha kunda amal qilgan** versiya kerak.

O'ylab topilgan misol. Bitta depozitning uch versiyasi:

| shartnoma | qachondan amal qiladi | tugash sanasi |
|---|---|---|
| 501 | 2025-02-01 | 2026-02-01 |
| 501 | 2026-01-20 | 2027-02-01 |
| 501 | 2026-08-10 | 2028-02-01 |

30-iyun 2026 uchun ikkinchi qator to'g'ri. Oxirgisi olinsa, avgustda qilingan uzaytirish iyun hisobotiga tushib qoladi.

```sql
SELECT report_date, hisob, shartnoma_id, tugash
FROM (
    SELECT b.report_date, b.hisob, l.shartnoma_id, v.tugash,
           ROW_NUMBER() OVER (
               PARTITION BY b.report_date, b.hisob
               ORDER BY CASE WHEN v.tugash > b.report_date THEN 0 ELSE 1 END,
                        v.amal_boshi DESC
           ) AS rn
    FROM hisob_qoldiqlari b
    JOIN hisob_shartnoma l ON l.hisob = b.hisob
    JOIN shartnoma_versiyalari v
      ON v.shartnoma_id = l.shartnoma_id
     AND v.amal_boshi <= b.report_date
) x
WHERE rn = 1
ORDER BY report_date, hisob;
```

`ORDER BY` dagi ikki bo'lak:

1. avval hali **tugamagan** shartnoma (bitta hisobga eski va yangi shartnoma bog'langan bo'lishi mumkin);
2. keyin eng so'nggi versiya.

`rn = 1` har hisobga bitta sana qoldiradi. Busiz summa ikki marta sanaladi.

## 3. Omonat daftari

Aholi omonatlari jadvalida hisob raqami to'g'ridan-to'g'ri yozilgan bo'ladi, bog'lovchi jadval kerak emas. Uchta shart qo'yiladi:

| Shart | Nega |
|---|---|
| boshlanish ≤ hisobot sanasi | keyin ochilgan omonat bu kunda yo'q edi |
| haqiqiy yopilish bo'sh yoki hisobot sanasidan keyin | muddatidan oldin yopilgan bo'lishi mumkin |
| bitta hisobga bitta qator, eng so'nggi boshlangani | hisob qayta ishlatiladi |

## 4. Olingan kredit: qoldiqni grafik ulushi bilan bo'lish

4-darsda qoldiq grafik bo'yicha **ketma-ket** to'ldirilgan edi: birinchi to'lovga, keyin ikkinchisiga, qoldiq tugaguncha. Bu usul grafikdagi summalar qoldiqqa teng bo'lsa ishlaydi.

Amalda grafik jadvalidagi summalar qoldiqdan o'nlab barobar katta chiqqan holat bo'ldi (sababi topilmagan, balki birligi yoki takrorlanishi boshqa). Ketma-ket to'ldirilsa, birinchi to'lovning o'zi butun qoldiqni yutib yuboradi va hamma qarz "yaqin" savatga tushadi.

Yechim: grafikdan summani emas, faqat **nisbatini** olish.

> savat summasi = qoldiq × (shu savatdagi to'lovlar / hamma kelgusi to'lovlar)

Misol: qoldiq **90**, grafikdagi kelgusi to'lovlar:

| To'lov | Summa | 1 yil ichidami? |
|---|---|---|
| 150 kundan keyin | 1 000 | ha |
| 330 kundan keyin | 1 000 | ha |
| 600 kundan keyin | 1 000 | yo'q |

- Ketma-ket usul: 90 < 1 000, demak hammasi birinchi to'lovda. 1 yilgacha **90**.
- Ulush usuli: 2 000 / 3 000 = 2/3, demak 1 yilgacha **60**, undan keyin **30**.

```sql
SELECT q.hisob,
       q.qoldiq,
       ROUND(q.qoldiq * g.ulush_1y, 2)       AS yil_ichida,
       ROUND(q.qoldiq * (1 - g.ulush_1y), 2) AS yildan_keyin
FROM olingan_kreditlar q
JOIN (
    SELECT hisob,
           SUM(CASE WHEN DATEDIFF(tolov_kuni, DATE '2026-11-30') <= 365 THEN summa ELSE 0 END)
             / SUM(summa) AS ulush_1y
    FROM grafik
    WHERE tolov_kuni > DATE '2026-11-30'
      AND tolov_turi = 1
    GROUP BY hisob
) g ON g.hisob = q.hisob
ORDER BY q.hisob;
```

`tolov_turi = 1` faqat asosiy qarz. Foiz to'lovlari ham shu jadvalda turadi va ular aralashsa, nisbat buziladi.

**Grafigi yo'q kredit.** Shartnoma oxirigacha oyma-oy teng qaytariladi deb olinadi. Misol: qoldiq 200, 600 kundan keyin tugaydi.

- jami oylar: 600 / 30,4375 = 19,7 → yuqoriga **20**;
- 1 yildan keyingi oylar: (600 − 365) / 30,4375 = 7,7 → **8**;
- 1 yil ichida: 200 × (1 − 8/20) = **120**.

## 5. Qaysi kundan sanaymiz?

Oyning oxirgi kuni dam olishga tushsa, hisobot sanasi bilan kalendar oxiri farq qiladi. 2026-yil may: oxirgi ish kuni 29-may (juma), kalendar oxiri 31-may.

30-may 2027 da tugaydigan katta depozit:

| Qayerdan sanaladi | Kunlar | Savat |
|---|---|---|
| 29-may 2026 dan | 366 | 1 yildan uzoq |
| 31-may 2026 dan | 364 | 1 yil ichida |

Bitta depozit, ikki xil javob. Katta depozitlar ko'pincha roppa-rosa bir yilga ochiladi, shuning uchun 365-kun chegarasida ko'p pul turadi.

Belgisi: farq **faqat** oxirgi ish kuni kalendar oxiriga teng bo'lmagan oylarda chiqadi, qolgan oylarda 0. Shunday naqsh ko'rinsa, birinchi navbatda hisob boshini tekshiring.

```sql
SELECT ish_kuni,
       CASE WHEN keyingi_ish_kuni >= DATE_ADD(DATE_TRUNC('month', ish_kuni), INTERVAL 1 MONTH)
            THEN LAST_DAY(ish_kuni)
            ELSE ish_kuni
       END AS hisob_boshi
FROM ish_kunlari
ORDER BY ish_kuni;
```

Oy o'rtasidagi kunlarda hisob boshi kunning o'zi bo'lib qoladi.

## 6. Muddati topilmasa

| Holat | Nima qilinadi |
|---|---|
| Hisob boshqa modulda | shu modul jadvalini toping (omonat, akkreditiv) |
| Jadval omborda yo'q | yuklashni so'rang: jadval nomi va kerakli ustunlar ro'yxati bilan |
| Shartnoma muddati o'tgan, pul turibdi | odatda "muddatsiz": pul istalgan kuni ketishi mumkin |
| Hech narsa yo'q | "muddatsiz" va izohga yozing |

> [!IMPORTANT]
> "Muddatsiz" ko'rinishidan zararsiz, lekin likvidlikda eng qattiq savat: 30 kun ichida ketadi deb hisoblanadi. Bitta akkreditiv guruhining sanasi yo'qligi bitta oyda LCR ni o'nlab punktga tushirib yuborishi mumkin.

## 7. Boshqa jamoaning jadvali noto'g'ri bo'lsa

17 va 18-jadvalni boshqa odamlar yuritadi, sizniki undan o'qiydi. Ularda muddat xato bo'lsa:

1. Xatoni **dalil bilan** ko'rsating: hisob, qoldiq, bor sana, bo'lishi kerak bo'lgan sana.
2. Ularning jadvaliga o'zingiz yozmang.
3. Kutib turolmasangiz, tuzatishni **o'z so'rovingizda** qiling: ularning noto'g'ri qatorini ayirib, o'zingiz hisoblaganini qo'shing.
4. Ular tuzatganda sizniki ikki marta tuzatib yubormasin. Qaysi qatorlarni almashtirayotganingizni izohga yozing.

## ❓ Tez-tez chiqadigan savollar

**Omonat avtomatik uzaytirilsa, qaysi sana?** Hisobot kunida amal qilayotgan tugash sanasi. Kelajakdagi uzaytirish hali bo'lmagan voqea.

**Ulush usuli aniqmi?** Yo'q, taxmin. Grafik nisbati to'g'ri, summasi ishonchsiz bo'lganda eng asosli yo'l. Grafik summasi qoldiqqa teng bo'lsa, ikkala usul bir xil natija beradi.

**Foizlar qaysi savatga?** Keyingi to'lov sanasiga qarab. Grafik bo'lmasa, odatda 30 kun ichida.

**30,4375 nima?** Bir oyning o'rtacha kuni: 365,25 / 12.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Avval modul, keyin jadval | omonat, depozit va akkreditiv alohida yashaydi |
| Sanadagi versiya, oxirgisi emas | kelajakdagi uzaytirish o'tmishga tushmasin |
| Hisobga bitta sana (`rn = 1`) | summa ko'paymasin |
| Grafik summasi ishonchsiz bo'lsa, nisbati | birinchi to'lov hammasini yutmasin |
| Hisob boshini aniqlab oling | 365-kun chegarasida katta pul turadi |

## ✍️ O'zingizni tekshiring

1. 2-bo'limdagi shartnoma uchun 31-yanvar 2026 da tugash sanasi qaysi?
2. Qoldiq 120. Kelgusi to'lovlar: 60 kundan keyin 500, 200 kundan keyin 500, 400 kundan keyin 1 000. 1 yil ichida qancha?
3. Qoldiq 240, grafik yo'q, 730 kundan keyin tugaydi. 1 yil ichida qancha?
4. Farq faqat yanvar, fevral, may va oktabrda chiqyapti, qolgan oylarda 0. Nimadan shubhalanasiz?

<details markdown="1">
<summary>Javoblar</summary>

1. **2027-02-01**: 20-yanvarda kiritilgan versiya amalda.
2. Ulush 1 000 / 2 000 = 1/2 → **60**.
3. Jami 24 oy (730 / 30,4375 = 23,98), keyingisi 12 oy → 240 × 1/2 = **120**.
4. Shu oylarning oxirgi kuni dam olishga tushgan: muddat **qaysi kundan** sanalayotganini tekshiraman.

</details>

⬅️ [13 — Xodimlar, filiallar, mijozlar](13-xodim-filial-mijoz.md) · ➡️ [15 — Kunlik yuklash](15-kunlik-yuklash.md)
