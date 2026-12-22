# 06 — Bozor riski: 6в, 6г, 6д (fond bozori va foiz riski)

> ⏱️ O'qish: 1,5 soat · 📊 Daraja: o'rta-yuqori · 🧩 SQL: `CROSS JOIN` bilan to'liq shakl, `LEAST` / `ABS`, bosqichma-bosqich netlash

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** bank ushlab turgan **qimmatli qog'ozlar** arzonlashsa qancha yo'qotish mumkinligini o'lchaydigan uch jadval. Valyuta riski (6а) va operatsion risk (6б) alohida bo'limda: [w_crs055C](../w-crs055c/README.md).

| Jadval | Savol | Oddiy misol |
|---|---|---|
| **6в** fond bozori riski | **Aksiya** narxi tushsa-chi? | 100 ga olgan aksiyangiz 80 bo'lib qoldi. |
| **6г** maxsus foiz riski | Obligatsiyani **chiqargan tashkilot** yomonlashsa-chi? | Do'stingizning tilxati bor, do'stingiz esa ishsiz qoldi. |
| **6д** umumiy foiz riski | **Bozordagi foiz** hamma uchun oshsa-chi? | 10% li qog'ozingiz bor, yangilari 15% beryapti: eskisini hech kim to'liq narxda olmaydi. |

**Qayerda ishlatiladi:** natijalari 5-jadvalga (kapital yetarliligi) boradi: risk katta bo'lsa, bankka ko'proq o'z kapitali kerak.

**Qaysi schotlardan:** qog'ozlar **107xx**, REPO bo'yicha olinganlari **118xx**, REPO bo'yicha sotilganlari **223xx**. 6г va 6д schotni to'g'ridan-to'g'ri o'qimaydi: 17-jadvalning 4-qatorlari va 18-jadvalning 5-qatorlaridan oladi, chunki u yerda muddat allaqachon bor.

```mermaid
flowchart LR
    S1["107xx, 108xx, 159xx<br/>118xx"] --> A["17-jadval, 4.1–4.13"]
    S2["223xx"] --> B["18-jadval, 5.1–5.5"]
    S1 -->|"faqat aksiyalar"| V["6в"]
    A -->|"uzun"| G["6г"]
    B -->|"qisqa"| G
    A -->|"uzun"| D["6д"]
    B -->|"qisqa"| D
    V --> K["5-jadval:<br/>kapital yetarliligi"]
    G --> K
    D --> K
```

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Savdo portfeli** | Tez sotish uchun olingan qog'ozlar. Narxi har kuni muhim. | Do'kon peshtaxtasidagi tovar. |
| **Uzun pozitsiya** | Bizda bor yoki bizga keladigan qog'oz. Narx tushsa zarar. | Omborda 100 qop un bor. |
| **Qisqa pozitsiya** | Sotilgan, lekin qaytarib olib berishimiz kerak bo'lgan qog'oz. Narx **oshsa** zarar. | Qo'shnidan qarzga un olib sotdingiz: qaytarish uchun qayta sotib olasiz. |
| **Jami (gross)** | uzun + qisqa | |
| **Sof (net)** | uzun − qisqa | |
| **REPO** | Qog'ozni qaytarib olish sharti bilan sotish. Sotganda (223xx) biz pul olamiz, qisqa pozitsiya; sotib olganda (118xx) biz pul beramiz, uzun pozitsiya. | Soatni lombardga qo'yish. |
| **Emitent** | Qog'ozni chiqargan tashkilot. | Tilxat yozgan odam. |
| **Muddat narvoni** | Muddatlar bo'yicha 13 zina, har birining o'z koeffitsienti. | Uzoqroq va'da, kattaroq xavf. |

---

## 1. 6в: aksiyalar

### Qatorlar va schotlar

| Qator | Nima | Schotlar |
|---|---|---|
| **1** | oddiy va imtiyozli aksiyalar | **10719** (korxonalar aksiyasi), **10725** (tijorat banklari aksiyasi) |
| 2 | ulush egaligini bildiradigan qog'ozlar | 107xx, bo'lsa |
| 3 | aksiyaga aylantiriladigan obligatsiya | 107xx, bo'lsa |
| 4 | aksiya bo'yicha derivativ | 925xx / 927xx, bo'lsa |
| 5 | REPO doirasidagi aksiya | 118xx (uzun), 223xx (qisqa), faqat aksiya bo'lsa |
| 6 | jami | 1–5 yig'indisi |
| 7 | **maxsus risk** | sof × 8% |
| 8 | **umumiy risk** | jami (gross) × 8% |
| 9 | jami risk | 7 + 8 |

Ustunlar: uzun, qisqa, jami (uzun + qisqa), sof (uzun − qisqa).

**10821, 10825 (sotish uchun boshqa portfel) nega kirmaydi?** 6в faqat **savdo portfeli** (107xx) haqida. 108xx uzoqroq ushlanadigan portfel, u kapital va RWA hisobida ko'riladi.

O'ylab topilgan misol: uzun 100, qisqa 40.

| | Hisob | Natija |
|---|---|---|
| Jami (gross) | 100 + 40 | 140 |
| Sof | 100 − 40 | 60 |
| Maxsus risk | 60 × 8% | 4,8 |
| Umumiy risk | 140 × 8% | 11,2 |
| **Jami risk** | | **16,0** |

> [!NOTE]
> Xalqaro Bazel matnida teskari: maxsus risk jami (gross) dan, umumiy risk sof (net) dan olinadi. Bu yerda topshiriladigan shaklning formulasi ishlatilgan.

**Bankda aksiya bo'lmasa-chi?** 10719 va 10725 qoldig'i yo'q bo'lsa, jadval **nollar bilan** topshiriladi. Bu holatda 0 to'g'ri javob: "ma'lumot yo'q" emas, "aksiya yo'q", va bu qoldiqlardan tekshirilgan.

## 2. 6г: maxsus foiz riski (kim chiqargan?)

Formula: **MFT = Σ | sof pozitsiya | × k**. k emitent turi, reytingi va qolgan muddatiga bog'liq.

### Qaysi qator qaysi guruhga

| Guruh | Emitent | Uzun (17-jadval) | Qisqa (18-jadval) |
|---|---|---|---|
| **1** | O'zbekiston hukumati, Markaziy bank | 4.1, REPO 4.11 | 5.1, 5.3 |
| 2 | ipotekani qayta moliyalashtirish tashkiloti | 4.5, 4.6 | — |
| 3 | xorijiy davlatlar va markaziy banklar | 4.2, 4.3, 4.8 | — |
| 4 | xalqaro tashkilot, banklar, korxonalar | 4.4, 4.7, REPO 4.12, 4.13, 4.10 | 5.2, 5.4, 5.5 |

### k koeffitsientlari (foizda)

| Reyting | Muddat | 1-guruh | 2-guruh | 3-guruh | 4-guruh |
|---|---|---|---|---|---|
| AAA … AA− | har qanday | 0 | 0,25 | 0 | 0,25 |
| A+ … BBB− | 6 oygacha | 0 | 0,25 | 0,25 | 1 |
| A+ … BBB− | 6–24 oy | 0 | 1 | 1 | 1,6 |
| A+ … BBB− | 24 oydan ko'p | 0 | 1,6 | 1,6 | 8 |
| BB+ … B− | har qanday | 0 | 8 | 8 | 8 |
| B− dan past | har qanday | 12 | 8 | 12 | 12 |
| reytingsiz | har qanday | 12 | 12 | 12 | 12 |

Jadvalni o'qish: guruh ishonchliroq va muddat qisqaroq bo'lsa, k kichik.

17-jadval savatlaridan 6г ustunlariga: muddatsiz … 91–180 kun → **6 oygacha**; 181–365 va 366–730 kun → **6–24 oy**; 2 yildan ko'p → **24 oydan ko'p**.

O'ylab topilgan misol, mln so'm:

| Qog'oz | Uzun | Qisqa | Sof | k | Risk |
|---|---|---|---|---|---|
| davlat obligatsiyasi (BB−) | 1 000 | 300 | 700 | 0% | 0 |
| ipoteka tashkiloti, A, 10 oy | 100 | 0 | 100 | 1% | 1,0 |
| xalqaro tashkilot, AA | 200 | 0 | 200 | 0,25% | 0,5 |
| reytingsiz korxona | 50 | 10 | 40 | 12% | 4,8 |
| **Jami** | | | **1 040** | | **6,3** |

**Portfel faqat davlat qog'ozi bo'lsa, risk 0. Hisobot kerakmi?** Kerak. MB 0 ni emas, **pozitsiyani** ham ko'radi. Va ertaga bank korporativ obligatsiya olsa, SQL o'zi hisoblaydi.

**Derivativlar kirmaydi:** 17-jadvalda ular qog'oz qatorlarida yo'q. Foiz derivativi paydo bo'lsa, alohida qo'shish kerak bo'ladi.

## 3. 6д: umumiy foiz riski (muddat narvoni)

6г "kim chiqargan" deb so'raydi, 6д esa faqat "**qancha uzoq**". Foiz oshganda uzoq qog'oz ko'proq arzonlashadi, shuning uchun koeffitsient muddat bilan o'sadi.

| Zina | Muddat | Koef. | Zona | 17/18-jadval savati |
|---|---|---|---|---|
| 1 | 1 oygacha | 0% | I | muddatsiz, 1–7, 8–30 kun |
| 2 | 1–3 oy | 0,20% | I | 31–90 kun |
| 3 | 3–6 oy | 0,40% | I | 91–180 kun |
| 4 | 6–12 oy | 0,70% | I | 181–365 kun |
| 5 | 1–2 yil | 1,25% | II | 366–730 kun |
| 6 | 2–3 yil | 1,75% | II | 2–3 yil |
| 7 | 3–4 yil | 2,25% | II | — |
| 8 | 4–5 yil | 2,75% | III | **3–5 yil** |
| 9 | 5–7 yil | 3,25% | III | — |
| 10 | 7–10 yil | 3,75% | III | **5–10 yil** |
| 11, 12 | 10–15, 15–20 yil | 4,50%, 5,25% | III | — |
| 13 | 20 yildan ko'p | 6,00% | III | **10 yildan ko'p** |

**Nega 7, 9, 11, 12 bo'sh?** 17-jadvalda "3–5 yil" bitta savat, 6д esa 3–4 va 4–5 ni alohida so'raydi. Bo'lib bo'lmaydi, shuning uchun **ehtiyotkor** yo'l tanlandi: hammasi uzoqroq zinaga. Risk biroz oshiq chiqadi, kam emas. Qog'ozlarning aniq sanasi olinsa, to'g'ri zinaga qo'yish mumkin.

**Uzun:** 17-jadval 4.1–4.8 va 4.10–4.13. **Qisqa:** 18-jadval 5.1–5.5.

### To'rt qadam

Uzun va qisqa pozitsiyalar bir-birini yopadi: foiz oshsa birida zarar, ikkinchisida foyda. Lekin muddatlari har xil bo'lsa, **to'liq yopmaydi**. Shuning uchun yopilgan qismga ham "jarima" foizi qo'yiladi.

```mermaid
flowchart TD
    A["1. Har zina: uzun × koef, qisqa × koef"] --> B["2. Zina ichida<br/>yopilgan = kichigi × 10%<br/>qolgan = ayirma moduli"]
    B --> C["3. Zona ichida<br/>kichigi × 40 / 30 / 30%"]
    C --> D["4. Zonalar orasida, sof summalarning kichigi:<br/>I–II 40%, II–III 40%, I–III 100%"]
    D --> E["Risk = hammasining yig'indisi"]
```

O'ylab topilgan misol, mln so'm:

**1–2-qadam, zinalar:**

| Zina | Uzun | Qisqa | Koef. | Uzun × koef | Qisqa × koef | Yopilgan (kichigi × 10%) | Qolgan (ayirma moduli) |
|---|---|---|---|---|---|---|---|
| 1 | 90 000 | 60 000 | 0% | 0 | 0 | 0 | 0 |
| 4 | 50 000 | 0 | 0,70% | 350 | 0 | 0 | 350 |
| 5 | 40 000 | 20 000 | 1,25% | 500 | 250 | 25 | 250 |
| 6 | 20 000 | 0 | 1,75% | 350 | 0 | 0 | 350 |
| 10 | 0 | 8 000 | 3,75% | 0 | 300 | 0 | 300 |
| **Jami** | | | | | | **25** | **1 250** |

**3-qadam, zonalar:**

| Zona | Uzun | Qisqa | Kichigi × foiz | Sof (modul) |
|---|---|---|---|---|
| I | 350 | 0 | 0 | 350 |
| II | 500 + 350 = 850 | 250 | 250 × 30% = 75 | 600 |
| III | 0 | 300 | 0 | 300 |

**4-qadam, zonalar orasi:**

| Juftlik | Kichigi | Foiz | Natija |
|---|---|---|---|
| I–II | min(350, 600) = 350 | 40% | 140 |
| II–III | min(600, 300) = 300 | 40% | 120 |
| I–III | min(350, 300) = 300 | 100% | 300 |

**Risk** = 25 + 1 250 + 75 + (140 + 120 + 300) = **1 910**.

E'tibor bering: 1-zinadagi 90 000 va 60 000 riskka umuman ta'sir qilmadi (koeffitsient 0%). Shuning uchun qisqa REPO 6д ga pozitsiya sifatida kiradi, risk qo'shmaydi.

> [!IMPORTANT]
> Bazel III da zonalar orasidagi yopish faqat **ishorasi har xil** (biri uzun, biri qisqa) zonalarga qo'llanadi. Etalon shaklda ishoraga qaralmaydi: sof summalarning **moduli** olinadi. Bu farq tekshiruvda topildi: avval Bazel bo'yicha yozilgan SQL etalondan kam chiqdi, formula etalonga moslangach natija aynan mos keldi.

## 4. SQL: soddalashtirilgan

```sql
-- 6д, 1 va 2-qadam: har zina bo'yicha vaznlangan summa, yopilgan va qolgan qism
WITH zina_hisob AS (
    SELECT z.zina, z.zona,
           COALESCE(u.summa, 0) * z.koef / 100 AS uzun_v,
           COALESCE(q.summa, 0) * z.koef / 100 AS qisqa_v
    FROM zinalar z                                  -- 13 qatorli ma'lumotnoma
    LEFT JOIN uzun_zina  u ON u.zina = z.zina       -- 17-jadvaldan
    LEFT JOIN qisqa_zina q ON q.zina = z.zina       -- 18-jadvaldan
)
SELECT zina, zona, uzun_v, qisqa_v,
       LEAST(uzun_v, qisqa_v) * 0.10 AS yopilgan,
       ABS(uzun_v - qisqa_v)         AS qolgan
FROM zina_hisob
ORDER BY zina;
```

`zinalar` dan boshlab `LEFT JOIN` qilish muhim: qog'oz bo'lmagan zina ham 0 bilan chiqadi, shaklda 13 qator to'liq turadi.

## 5. Tekshiruv va tuzoqlar

| Tekshiruv | Kutilgan |
|---|---|
| 6г jami sof pozitsiya = 17 (4.1–4.8, 4.10–4.13) − 18 (5.1–5.5) | teng |
| 6д uzun jami = 17 dagi shu qatorlar jami | teng |
| 6д, 1-zina riski | doim 0 |
| Davlat qog'ozi REPO da ham, 4.1 da ham bormi | 4.1 bizniki, 4.11 vaqtincha olingan: ikkalasi ham kerak |

> [!WARNING]
> **REPO ni unutmang.** Birinchi variantda faqat 4.1–4.8 olingan edi va 6г etalondan kam chiqdi. Farq aynan "REPO sotib olingan − REPO sotilgan" ga teng edi. Saboq: farqni qatorlar kombinatsiyasi bilan tushuntirib ko'ring, ko'pincha u bitta unutilgan manbaga teng bo'ladi.

## ❓ Tez-tez chiqadigan savollar

**6г va 6д bitta qog'ozni ikki marta hisoblamaydimi?** Hisoblaydi va bu to'g'ri: 6г emitent xavfi, 6д bozor foizi xavfi. Bitta uyga ham o'g'ri, ham yong'in xavfi bor, sug'urtasi alohida.

**Kreditlar nega yo'q?** Kredit bozorda har kuni sotilmaydi, uning riski 6-jadvalda (RWA) o'lchanadi: [07-dars](07-rwa.md).

**Aniq qaysi schotdan?** Bankda bor eng tipik holat: 10705, 10709 (davlat va MB qog'ozi), 10791 / 10793 (diskont va mukofoti), 11801 va 11897 (REPO sotib olingan), 223xx (REPO sotilgan).

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| 6в: faqat 10719, 10725 va aksiya REPO/derivativi | Savdo portfelidagi aksiya |
| 6г = modul(sof) × k, k emitent + reyting + muddat | Emitent xavfi |
| 6д = 13 zina, 3 zona, 4 qadam | Muddat xavfi |
| Uzun 17-jadvaldan, qisqa 18-jadvaldan (223xx) | Muddat u yerda tayyor |
| Aniq zina noma'lum → uzoqrog'i | Ehtiyotkorlik |
| Shakl formulasi Bazeldan farq qilsa, shakl olinadi | Topshiriladigan hisobot shu |

## ✍️ O'zingizni tekshiring

1. Aksiya: uzun 200, qisqa 200. 6в da jami risk qancha? Nega 0 emas?
2. A− reytingli korxona obligatsiyasi, 3 yil qolgan, sof 50. 6г riski?
3. Davlat obligatsiyasi, 400 kun qolgan, uzun 10 000. 6г va 6д ga qancha risk beradi (boshqa pozitsiya yo'q)?
4. 223xx schoti 6д ga qaysi yo'l bilan keladi?

<details markdown="1">
<summary>Javoblar</summary>

1. Sof 0 → maxsus 0; jami 400 × 8% = 32. Risk **32**: turli aksiyalar bir xil harakatlanmaydi, shakl shuni hisobga oladi.
2. 4-guruh, A+ … BBB−, 24 oydan ko'p → 8%: **4**.
3. 6г: 1-guruh, k = 0 (BB− da) → **0**. 6д: 5-zina 1,25% → qolgan **125**; boshqa zonada pozitsiya yo'q, qo'shimcha 0.
4. 223xx → 18-jadval 5.x → qisqa pozitsiya → savati bo'yicha zina.

</details>

📁 **Haqiqiy SQL:** muallifning yopiq fayllarida (6в, 6г, 6д uchun alohida so'rovlar)

⬅️ [Operatsion risk 6б](../w-crs055c/02-operatsion-risk.md), [05 — Likvidlik](05-likvidlik.md) · ➡️ [07 — Riskka tortilgan aktivlar: 6, 6.1, 6.2](07-rwa.md)
