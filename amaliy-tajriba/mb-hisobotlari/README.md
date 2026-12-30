# MB hisobotlari — Kirish: qaysi hisobotlar, qanday bog'langan

> 📅 Ish davri: 2026-yil noyabr–dekabr · 🏦 Soha: bank, regulyator hisobotlari · 📊 Daraja: o'rta

## Bu bo'lim nima haqida

**Nima:** Markaziy bank (MB) uchun tayyorlangan bir nechta hisobotning **mantig'i**: har biri nimani ko'rsatadi, ma'lumot qayerdan keladi, qanday hisoblanadi va qayerda xato chiqishi mumkin.

**Qayerda ishlatiladi:** bank har oy, ba'zilarini har kuni, MB ga majburiy hisobotlar topshiradi. Data engineer bu hisobotlarni bank bazasidagi xom ma'lumotdan SQL bilan quradi va oldin topshirilgan hisobot (**etalon**) bilan solishtirib tekshiradi.

**Maqsadi:** keyinroq xuddi shunday hisobotni noldan qurish kerak bo'lsa, qaysi qadamlar va qaysi tuzoqlar borligini bilish.

> [!IMPORTANT]
> Bu ochiq sayt. Shuning uchun bu yerda **faqat mantiq** bor: bank nomi, haqiqiy jadval va sxema nomlari, haqiqiy SQL va haqiqiy summalar yo'q. Misollardagi sonlar o'ylab topilgan. Haqiqiy hujjatlar, SQL va solishtirish fayllari muallifning yopiq repozitoriysida: `cb_reports`. Har darsning oxirida tegishli papka ko'rsatilgan.

[w_crs055C bo'limi](../w-crs055c/README.md) bilan farqi: u yerda bitta ish kuni SQL bilan birga batafsil yozilgan. Bu bo'limda qolgan hisobotlar yig'ilgan, urg'u SQL sintaksisida emas, **qaror qabul qilish**da: qoida qanday tanlandi, nega shunday.

## Hisobotlar xaritasi

```mermaid
flowchart LR
    subgraph SCH["Schotlar (balans rejasi)"]
        S1["1-sinf: aktivlar"]
        S2["2-sinf: majburiyatlar"]
        S3["3-sinf: kapital"]
        S45["4, 5-sinf: daromad, xarajat"]
        S9["9-sinf: balansdan tashqari"]
    end
    S1 --> A17["17-jadval"]
    S2 --> M18["18-jadval"]
    S45 --> D34["3 va 4-jadval"]
    A17 --> L["16.2, 16.3, 16.5"]
    M18 --> L2["16.4, 16.6"]
    S3 --> L2
    S9 --> L2
    L --> R161["16.1: LCR, NSFR"]
    L2 --> R161
    S9 --> FX["6а valyuta riski"]
    S1 -->|"17101"| FX
    S45 --> OP["6б operatsion risk"]
    A17 --> BR["6г, 6д foiz riski"]
    M18 --> BR
    S1 --> RWA["6, 6.1, 6.2: RWA"]
    S9 --> RWA
    FX --> K5["5-jadval:<br/>kapital yetarliligi"]
    OP --> K5
    BR --> K5
    RWA --> K5
    S3 --> K5
    K5 --> PF["Moliyaviy barqarorlik:<br/>12 ta nisbat"]
    A17 --> PF
    M18 --> PF
    D34 --> PF
    FX --> PF
```

Strelka "shundan quriladi" degani. Masalan, 16.1 ni 17- va 18-jadval tayyor bo'lmaguncha hisoblab bo'lmaydi. Xizmat nuqtalari, bog'liq shaxslar, derivativlar va kredit modeli alohida turadi: ular MB ning boshqa (RegTech) platformasiga boradi.

## Darslar tartibi

Tartib tasodifiy emas: har dars oldingisining natijasini ishlatadi. **1-darsdan boshlang**, u qolganlarining kaliti.

| № | Dars | Qaysi schotlardan | Nimani o'rganasiz |
|---|---|---|---|
| **1** | [Schotlar rejasi: qaysi schot qaysi hisobotga](01-schotlar-rejasi.md) | hammasi | hisob raqamini o'qish, ishora, birlik, umumiy xarita, 1-jadval |
| **2** | [3- va 4-jadval: daromad va foiz](02-daromad-va-foiz.md) | 4xxxx, 5xxxx | yil boshidan yig'indi, moslik jadvali, yaxlitlash tartibi |
| **3** | [17-jadval: aktivlar muddati](03-aktivlar-17.md) | 1-sinf | muddat savatlari, kredit grafigini oxiridan qoplash |
| **4** | [18-jadval: majburiyatlar muddati](04-majburiyatlar-18.md) | 2-sinf | besh usul, kafolat ulushi, parametrlar |
| **5** | [16.1–16.6: likvidlik, LCR va NSFR](05-likvidlik.md) | 17 va 18 orqali, 3-sinf, 9-sinf | qoidalar jadvali, cheklovlar, har qatorning manbasi |
| 5a | [6а: valyuta riski](../w-crs055c/01-valyuta-riski.md) | 17101, 925xx, 927xx | kalendar, `LEAD` |
| 5b | [6б: operatsion risk](../w-crs055c/02-operatsion-risk.md) | 4xxxx, 5xxxx | 3 yillik o'rtacha, pog'onali stavka |
| **6** | [6в, 6г, 6д: bozor riski](06-bozor-riski.md) | 107xx, 118xx, 223xx | uzun va qisqa pozitsiya, muddat narvoni |
| **7** | [6, 6.1, 6.2: riskka tortilgan aktivlar](07-rwa.md) | 1-sinf, 9-sinf | risk foizlari, QYK, KGN, 5-jadval |
| **7a** | [Kredit sinfi va tekshiruvchi savollari](07a-kredit-sinfi.md) | kredit portfeli | 5 ta sinf, shartlar tartibi, savol-javob |
| **7b** | [C-blok noldan, interaktiv sahifa](c-blok.html) | hammasi | 6, 6а–6д va 5 bitta sahifada, simulyator, savol-javob |
| **7c** | [Bitta raqamning yo'li, interaktiv sahifa](raqam-yoli.html) | hammasi | kichik bankda har son manbadan 5-jadvalgacha, bosib izini ko'rish |
| **7d** | [Selectlarni o'qish, interaktiv sahifa](selectlarni-oqish.html) | hammasi | beshta tekshiruv selecti, har qadamdan keyin jadval qanday ko'rinishi |
| **7e** | [6-jadval: har katak qayerdan keladi, interaktiv sahifa](katak-yoli.html) | 1-sinf, 9-sinf | 13 ta kredit, har hisobning qatori va foizi, katak tarkibini chiqaruvchi SQL, tekshiruvchi savollari |
| 8 | [Xizmat nuqtalari va kanallari](08-xizmat-nuqtalari.md) | schot yo'q | ID prefiksi, faollik oynasi |
| 9 | [Bank bilan bog'liq shaxslar](09-bogliq-shaxslar.md) | schot yo'q | kalitlar zanjiri, maskalash |
| 10 | [Derivativlar: forward va svop](10-derivativlar.md) | 925xx, 927xx | bitim oyoqlarini juftlash |
| 11 | [Kredit modeli (CRED)](11-kredit-modeli.md) | kredit kartochkasi, 12xxx–157xx | qatlamli view'lar, kod lug'ati |
| **12** | [Moliyaviy barqarorlik ko'rsatkichlari](12-barqarorlik-korsatkichlari.md) | 1–5-sinf, 5, 17, 18, 3-jadval va 6а | 12 ta nisbat, yillikka keltirish, o'rtacha |
| 13 | [23-jadval: xodimlar, filiallar, mijozlar](13-xodim-filial-mijoz.md) | faollik uchun 101, 202–234 | sanadagi holat, "mijoz" ta'rifi |
| **14** | [Muddatni manbadan olish](14-muddat-manbasi.md) | 204, 206, 216, 220, 224, 226 | shartnoma versiyasi, grafik ulushi, hisob boshi |
| **15** | [Kunlik yuklash](15-kunlik-yuklash.md) | umumiy | job, bo'limlar, 12 oyni yuklash, og'ir so'rov |
| **16** | [Farq sababini topish](16-farq-sababi.md) | umumiy | naqsh, faraz, dalil, izoh yozish |
| **17** | [Xulosalar va test](17-xulosalar.md) | hammasi bitta jadvalda | takrorlash va 28 savol |

> [!TIP]
> Savol tug'ilsa: **"bu schot qayerga boradi?"** → 1-dars. **"Bu qator qayerdan olinadi?"** → shu hisobot darsining "Har qator qaysi schotlardan" bo'limi. **"Bu so'z nima degani?"** → darsning atamalar jadvali yoki 17-darsdagi lug'at.

**Holati:** C-blok jadvallari (6а–6д, 6.1, 6.2, 6, 5) qurilgan. 2026-yil yanvar–noyabr oylari etalon bilan solishtirilgan va tekshiruvchi qabul qilgan. Bankdan kutiladigan aniqliklar: QYK, bankning o'z yirik qarzdorlar ro'yxati, kafolat summalari.

## Har bir darsning tuzilishi

| Qism | Nima uchun |
|---|---|
| Bu nima, qayerda ishlatiladi, maqsadi | Hisobot kimga va nima uchun kerakligini bilmasdan qoida tanlab bo'lmaydi |
| Atamalar | Har bir yangi so'z oddiy tilda va hayotiy misol bilan |
| **Har qator qaysi schotlardan** | Hisobotning har qatori uchun schot kodlari yoki manba jadval qatori |
| Mantiq | Qadamma-qadam, sxema bilan, o'ylab topilgan sonlar bilan misol |
| Tekshiruv va saboqlar | Etalon bilan qanday solishtirildi, qanday tuzoqlar chiqdi |
| Tez-tez chiqadigan savollar | "Nega bunday?" degan savollarga qisqa javob |
| Haqiqiy hujjat | Yopiq repodagi papka |

⬅️ [Amaliy tajriba bo'limiga qaytish](../README.md) · ➡️ [01 — Schotlar rejasi](01-schotlar-rejasi.md)
