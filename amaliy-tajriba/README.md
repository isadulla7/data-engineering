# 🏦 Amaliy tajriba: haqiqiy ishdan darslar

Bu bo'lim kursning boshqa bo'limlaridan farq qiladi. Bu yerda o'quv bazasi (`dvdrental`) emas, **haqiqiy ish kunida** bajarilgan vazifa bosqichma-bosqich, xatolari va tekshiruvlari bilan yozilgan.

Maqsad: SQL darslarida o'rganilgan narsalar (`WHERE`, `CASE`, `GROUP BY`, window funksiyalar) real bank hisobotida qanday ishlatilishini ko'rish va **data engineer qanday fikrlashini** his qilish.

> [!NOTE]
> Bu darslarni SQL bo'limining 1–3 darslaridan keyin o'qish qulay. Ba'zi joylarda hali o'tilmagan mavzular (JOIN, CTE, window funksiya `LEAD`) uchraydi. Ular har gal oddiy tilda tushuntirilgan, keyinroq SQL bo'limida chuqur o'rganiladi.

## Ishlar ro'yxati

| Sana | Vazifa | Darslar |
|---|---|---|
| 2026-12-16 | [MB prudensial hisoboti **w_crs055C**: valyuta va operatsion risk](w-crs055c/README.md) | [Kirish](w-crs055c/README.md) · [6a. Valyuta riski](w-crs055c/01-valyuta-riski.md) · [6b. Operatsion risk](w-crs055c/02-operatsion-risk.md) · [Tekshiruv va xatolar](w-crs055c/03-tekshiruv.md) · [Yakuniy SQL](w-crs055c/04-yakuniy-sql.md) · [W_CRS055O Income](w-crs055c/05-income-w-crs055o.md) |
| 2026-11 – 12 | [MB hisobotlari: daromad, likvidlik, RegTech ma'lumotnomalari](mb-hisobotlari/README.md) | [Kirish](mb-hisobotlari/README.md) · [Daromad va foiz](mb-hisobotlari/01-daromad-va-foiz.md) · [18-jadval](mb-hisobotlari/02-majburiyatlar-muddati.md) · [Likvidlik](mb-hisobotlari/03-likvidlik.md) · [Xizmat nuqtalari](mb-hisobotlari/04-xizmat-nuqtalari.md) · [Bog'liq shaxslar](mb-hisobotlari/05-bogliq-shaxslar.md) · [Derivativlar](mb-hisobotlari/06-derivativlar.md) · [Kredit modeli](mb-hisobotlari/07-kredit-modeli.md) · [Xulosalar va test](mb-hisobotlari/08-xulosalar.md) |

## Har bir "amaliy tajriba" qanday tuzilgan

| № | Qism | Nima uchun |
|---|---|---|
| 1 | Vazifa va atamalar | Nima so'raldi, qaysi so'zlar nimani anglatadi |
| 2 | Ma'lumot manbalari | Qaysi jadvaldan, qaysi ustundan, qaysi birlikda olinadi |
| 3 | Mantiq va SQL | Har qator qanday tanlandi, formula qanday SQL'ga aylandi |
| 4 | Tekshiruv | Natija etalon bilan qanday solishtirildi, qanday farqlar topildi |
| 5 | Xatolar va saboqlar | Keyingi safar nimaga e'tibor berish kerak |
