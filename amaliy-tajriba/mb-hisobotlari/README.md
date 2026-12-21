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
    subgraph ABS["Bankning asosiy tizimi (ABS)"]
        P[Provodkalar]
        Q[Qoldiqlar]
        D[Shartnomalar: depozit, kredit, bitim]
        C[Mijozlar]
        T[Karta tranzaksiyalari]
    end
    subgraph LH["Lakehouse"]
        PNL[Daromad-xarajat jadvali]
    end
    P --> PNL
    PNL --> H3["3-jadval: daromad va xarajat"]
    PNL --> H4["4-jadval: foiz tahlili"]
    Q --> H18["18-jadval: majburiyatlar muddati"]
    D --> H18
    Q --> H17["17-jadval: aktivlar muddati"]
    H17 --> LIK["16.2 HQLA, 16.3 kirim, 16.5 RSF"]
    H18 --> LIK2["16.4 chiqim, 16.6 ASF"]
    Q -.->|"yetishmagan bo'laklar"| LIK
    Q -.-> LIK2
    LIK --> H161["16.1: LCR va NSFR"]
    LIK2 --> H161
    T --> AC["Xizmat nuqtalari va kanallari"]
    C --> RP["Bog'liq shaxslar"]
    D --> DV["Derivativlar"]
    D --> CR["Kredit modeli (CRED)"]
    C --> CR
```

Strelka "shundan quriladi" degani. Masalan, 16.1 ni 18-jadval tayyor bo'lmaguncha to'g'ri hisoblab bo'lmaydi.

## Darslar tartibi

| № | Dars | Asosiy g'oya |
|---|---|---|
| 1 | [3- va 4-jadval: daromad va foiz tahlili](01-daromad-va-foiz.md) | yil boshidan yig'indi, ishora, hisob → qator moslik jadvali, yaxlitlash tartibi |
| 2 | [18-jadval: majburiyatlar muddati](02-majburiyatlar-muddati.md) | muddat savatlari, kredit grafigini bo'laklash, kafolat ulushi, parametrlar |
| 3 | [Likvidlik bloki 16.1–16.6 (HQLA, kirim, chiqim, RSF, ASF, LCR, NSFR)](03-likvidlik.md) | nima qayerdan keladi, qoidalar jadvali + savat oralig'i, HQLA cheklovi, valyuta bo'yicha sof chiqim, idempotent yuklash |
| 4 | [Xizmat nuqtalari va kanallari](04-xizmat-nuqtalari.md) | ID prefiksi, faollik oynasi, joriy + arxiv jadval, zaxira koordinata |
| 5 | [Bank bilan bog'liq shaxslar](05-bogliq-shaxslar.md) | kalitlar zanjiri bilan moslashtirish, to'liqlik tekshiruvi, maskalash |
| 6 | [Derivativlar: forward va svop](06-derivativlar.md) | bitim oyoqlarini juftlash, ikki ma'lumotnoma bitta kalit bilan |
| 7 | [Kredit modeli (CRED), 1-bosqich](07-kredit-modeli.md) | qatlamli view'lar, sozlamalar va kod lug'ati, aylanma tengligi |
| 8 | [Xulosalar va test](08-xulosalar.md) | butun bo'lim bitta sahifada + mustahkamlash testi |

## To'xtatilgan ish: 6в (ulushli qog'ozlar riski)

w_crs055C hisobotida 6a va 6b dan keyin **6в** jadvali ham bor: bank ushlab turgan aksiyalar narxi tushsa qancha yo'qotishi mumkin. Ish to'xtatildi, chunki MB yo'riqnomasida bu bo'lim hali yozilmagan (qaysi hisoblar, qanday koeffitsient), etalonda esa qatorlar nolga teng.

> [!TIP]
> **Saboq:** qoida yozilmagan joyda o'zingiz qoida o'ylab topmang. "Nima uchun to'xtatildi va qaytganda nimadan boshlash kerak" degan qisqa izoh qoldiring. Qaytganda 6a dagi kalendar va qoldiq mantig'ini qayta ishlatish mumkin.

## Har bir darsning tuzilishi

| Qism | Nima uchun |
|---|---|
| Bu nima, qayerda ishlatiladi, maqsadi | Hisobot kimga va nima uchun kerakligini bilmasdan qoida tanlab bo'lmaydi |
| Atamalar | Har bir yangi so'z oddiy tilda va hayotiy misol bilan |
| Mantiq | Qadamma-qadam, sxema bilan, o'ylab topilgan sonlar bilan misol |
| Tekshiruv va saboqlar | Etalon bilan qanday solishtirildi, qanday tuzoqlar chiqdi |
| Haqiqiy hujjat | Yopiq repodagi papka |

⬅️ [Amaliy tajriba bo'limiga qaytish](../README.md)
