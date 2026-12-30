# 🏦 Amaliy tajriba: haqiqiy ishdan darslar

Bu bo'lim kursning boshqa bo'limlaridan farq qiladi. Bu yerda o'quv bazasi (`dvdrental`) emas, **haqiqiy ish kunida** bajarilgan vazifa bosqichma-bosqich, xatolari va tekshiruvlari bilan yozilgan.

Maqsad: SQL darslarida o'rganilgan narsalar (`WHERE`, `CASE`, `GROUP BY`, window funksiyalar) real bank hisobotida qanday ishlatilishini ko'rish va **data engineer qanday fikrlashini** his qilish.

> [!NOTE]
> Bu darslarni SQL bo'limining 1–3 darslaridan keyin o'qish qulay. Ba'zi joylarda hali o'tilmagan mavzular (JOIN, CTE, window funksiya `LEAD`) uchraydi. Ular har gal oddiy tilda tushuntirilgan, keyinroq SQL bo'limida chuqur o'rganiladi.

## Ishlar ro'yxati

| Sana | Vazifa | Darslar |
|---|---|---|
| 2026-12-16 | [MB prudensial hisoboti **w_crs055C**: valyuta va operatsion risk](w-crs055c/README.md) | [Kirish](w-crs055c/README.md) · [6a. Valyuta riski](w-crs055c/01-valyuta-riski.md) · [6b. Operatsion risk](w-crs055c/02-operatsion-risk.md) · [Tekshiruv va xatolar](w-crs055c/03-tekshiruv.md) · [Yakuniy SQL](w-crs055c/04-yakuniy-sql.md) · [W_CRS055O Income](w-crs055c/05-income-w-crs055o.md) |
| 2026-11 – 12 | [MB hisobotlari: daromad, likvidlik, risk, RegTech ma'lumotnomalari](mb-hisobotlari/README.md) | [Kirish](mb-hisobotlari/README.md) · [Schotlar rejasi](mb-hisobotlari/01-schotlar-rejasi.md) · [Daromad va foiz](mb-hisobotlari/02-daromad-va-foiz.md) · [17-jadval](mb-hisobotlari/03-aktivlar-17.md) · [18-jadval](mb-hisobotlari/04-majburiyatlar-18.md) · [Likvidlik 16.1–16.6](mb-hisobotlari/05-likvidlik.md) · [Bozor riski 6в, 6г, 6д](mb-hisobotlari/06-bozor-riski.md) · [RWA 6, 6.1, 6.2](mb-hisobotlari/07-rwa.md) · [Xizmat nuqtalari](mb-hisobotlari/08-xizmat-nuqtalari.md) · [Bog'liq shaxslar](mb-hisobotlari/09-bogliq-shaxslar.md) · [Derivativlar](mb-hisobotlari/10-derivativlar.md) · [Kredit modeli](mb-hisobotlari/11-kredit-modeli.md) · [Moliyaviy barqarorlik](mb-hisobotlari/12-barqarorlik-korsatkichlari.md) · [23-jadval](mb-hisobotlari/13-xodim-filial-mijoz.md) · [Muddat manbasi](mb-hisobotlari/14-muddat-manbasi.md) · [Kunlik yuklash](mb-hisobotlari/15-kunlik-yuklash.md) · [Farq sababi](mb-hisobotlari/16-farq-sababi.md) · [Xulosalar va test](mb-hisobotlari/17-xulosalar.md) |

## Har bir "amaliy tajriba" qanday tuzilgan

| № | Qism | Nima uchun |
|---|---|---|
| 1 | Vazifa va atamalar | Nima so'raldi, qaysi so'zlar nimani anglatadi |
| 2 | Ma'lumot manbalari | Qaysi jadvaldan, qaysi ustundan, qaysi birlikda olinadi |
| 3 | Mantiq va SQL | Har qator qanday tanlandi, formula qanday SQL'ga aylandi |
| 4 | Tekshiruv | Natija etalon bilan qanday solishtirildi, qanday farqlar topildi |
| 5 | Xatolar va saboqlar | Keyingi safar nimaga e'tibor berish kerak |
