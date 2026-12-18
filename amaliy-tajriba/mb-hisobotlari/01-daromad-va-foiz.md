# 01 — 3- va 4-jadval: daromad va foiz tahlili

> ⏱️ O'qish: 1 soat · 📊 Daraja: o'rta · 🧩 SQL: window `SUM`, moslik jadvali bilan `JOIN`, `CASE`, `ROUND`

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** bitta hisobotning ikki jadvali.

- **3-jadval (daromad va xarajatlar):** bank yil boshidan bugungacha qancha daromad qildi va qancha sarfladi. Har bir qator ikki ustunda: milliy valyutadagi operatsiyalardan va chet el valyutasidagi operatsiyalardan.
- **4-jadval (foiz tahlili):** 3-jadvaldagi "foiz daromadi" va "foiz xarajati" qatorlarini maydalab ko'rsatadi: foizni kimdan oldik (aholi, korxonalar, banklar), kimga to'ladik (depozitchilar, kreditorlar).

**Qayerda ishlatiladi:** MB bankning pulni qayerdan topayotganini kuzatadi. Masalan, bank daromadining katta qismi bitta mijoz turidan kelsa, bu risk.

**Maqsadi:** buxgalteriya hisoblaridagi kunlik aylanmalarni MB shaklidagi qatorlarga to'g'ri yig'ish.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Daromad hisobi, xarajat hisobi** | Buxgalteriyada har bir daromad yoki xarajat turi uchun alohida "quti". Milliy hisoblar rejasida daromad hisoblari bir raqamdan, xarajat hisoblari boshqa raqamdan boshlanadi. | Oila daftarida "maosh", "ijara", "oziq-ovqat" ustunlari. |
| **Aylanma** | Shu kuni hisobga tushgan yoki undan chiqqan summa. Qoldiq emas, harakat. | Kun davomida hamyonga kirgan pul. |
| **Yil boshidan** (YTD) | 1-yanvardan shu kungacha aylanmalar yig'indisi. | "Bu yil 12 mln ishladim." |
| **Storno** | Xato provodkani bekor qilish uchun teskari provodka. | Kassir noto'g'ri urgan chekni bekor qildi. |
| **Moslik jadvali** (mapping) | "Qaysi hisob qaysi qatorga ketadi" degan alohida jadval. SQL ichiga yozilmaydi. | Kutubxonadagi kitob → javon ro'yxati. |
| **Niqob** (mask) | Hisob raqamining boshi, oxiri esa "har qanday". Masalan "402 bilan boshlanadigan hammasi". | "A harfi bilan boshlanadigan familiyalar." |
| **Qarshi hisob** | Provodkaning ikkinchi tomoni: pul qayerdan keldi. | "Bu pul kimdan keldi?" |
| **Bazaviy qatorlar lug'ati** | Shakldagi barcha qatorlar ro'yxati, summasi bo'lmasa ham. | Bo'sh kataklari ham bor jadval shabloni. |

---

## 1. Umumiy yo'l

```mermaid
flowchart TD
    A["Kunlik aylanma<br/>(hisob, sana, summa, qarshi hisob)"] --> B["Yil boshidan yig'indi<br/>har kun uchun"]
    B --> C["Ishorani tuzatish<br/>daromad va xarajat musbat"]
    C --> D["Moslik jadvali:<br/>hisob → qator"]
    D --> E{"Ustun"}
    E -->|"valyuta bilan bog'liq"| F[Chet el ustuni]
    E -->|"aks holda"| G[Milliy ustun]
    F --> H["Har qator ming so'mda yaxlitlanadi"]
    G --> H
    H --> I["Jami qatorlar yaxlitlangan<br/>qatorlardan yig'iladi"]
    K["Bazaviy qatorlar lug'ati"] --> I
```

Har qadam alohida xato manbai. Quyida har birini ko'rib chiqamiz.

## 2. Kunlik aylanmadan "yil boshidan"ga

Manba jadvalda har kun, har hisob uchun bitta aylanma bor. Hisobot esa **har kuni yil boshidan yig'ilgan** summani so'raydi.

O'ylab topilgan misol (ming so'm), bitta hisob:

| Sana | Kunlik aylanma | Yil boshidan |
|---|---|---|
| 01-02 | 10 | 10 |
| 01-03 | 0 (yozuv yo'q) | **10** |
| 01-04 | 5 | 15 |

Tuzoq: 01-03 da aylanma yo'q, jadvalda **qator ham yo'q**. Agar faqat mavjud qatorlardan hisoblasak, 01-03 kuni hisobotda umuman chiqmaydi. Yechim w_crs055C darsidagidek: **kalendar jadvali** (har kun bitta qator) bilan birlashtirish, keyin window `SUM(...) OVER (PARTITION BY hisob, yil ORDER BY sana)`.

## 3. Ishora: storno qatorni kamaytirishi kerak

Buxgalteriyada daromad kredit tomonida, xarajat debet tomonida o'sadi. Bazada esa bitta "summa" ustuni bor: bir tomon musbat, boshqasi manfiy. Hisobotda esa daromad ham, xarajat ham **musbat** ko'rinishi kerak.

Birinchi variant xato edi: har hisob juftligi uchun `ABS(summa)` olindi. Misol:

| Provodka | Bazada | `ABS` bilan | To'g'ri |
|---|---|---|---|
| Daromad yozildi | −100 | 100 | 100 |
| Xato, storno qilindi | +30 | **+30** | **−30** |
| Jami | −70 | **130** | **70** |

`ABS` stornoni ham daromad qilib qo'shib yubordi.

**To'g'ri yo'l:** ishorani **hisob sinfi** bo'yicha bir marta normallashtirish. Daromad sinfi uchun `−1`, xarajat sinfi uchun `+1` ga ko'paytiriladi. Shunda asosiy provodka musbat, storno esa manfiy bo'lib qoladi va qatorni kamaytiradi.

> [!TIP]
> **Saboq:** `ABS` — "ishorani yo'qot" degani. Agar ma'lumotda ma'noli manfiy qiymatlar (storno, qaytarish) bo'lsa, `ABS` ularni buzadi. Ishorani qoida bilan almashtiring, yo'qotmang.

## 4. Moslik jadvali: hisob → qator

Hisobotda 50 dan ortiq qator, bankda yuzlab hisob bor. Bog'lanishni `CASE WHEN` ichiga yozib qo'yish mumkin, lekin:

- qoida o'zgarsa SQL ni qidirib o'zgartirish kerak;
- ikkinchi hisobot xuddi shu bog'lanishni ishlatsa, ikki joyda farqlanib ketadi;
- biznes xodimi `CASE` ni o'qiy olmaydi, jadvalni esa o'qiy oladi.

Shuning uchun alohida moslik jadvali:

| niqob | aniq hisob | qator | ustun qoidasi |
|---|---|---|---|
| `A1%` | | 1a | umumiy |
| `A2%` | | 1b | umumiy |
| | `A2905` | 1c | umumiy |
| `B3%` | | 4b | **faqat chet el** |

(Kodlar o'ylab topilgan.)

**Tartib qoidasi: aniqdan umumiyga.** `A2905` ham `A2%` niqobiga tushadi. Agar ikkalasi bir vaqtda ishlasa, summa ikki marta sanaladi. Shuning uchun aniq hisob niqobdan **ustun** turadi: avval aniq moslik qidiriladi, topilmasa eng uzun niqob.

**Bitta hisob ichida bo'linish.** Ba'zi hisoblar bitta raqam ostida bir necha ma'noni saqlaydi. Ular hisob raqamining qo'shimcha qismi (masalan, oxirgi 3 raqam) bo'yicha turli qatorlarga bo'linadi. Bu [w_crs055C, 5-darsda](../w-crs055c/05-income-w-crs055o.md) batafsil.

## 5. Ustunga ajratish

Umumiy qoida: qarshi hisob valyuta pozitsiyasi hisobi bo'lsa, operatsiya valyuta bilan bog'liq, chet el ustuniga. Aks holda milliy ustunga.

Istisno: ba'zi qatorlar **ta'rifiga ko'ra** faqat valyutaga tegishli (masalan, kurs farqidan daromad va zarar). Ular moslik jadvalida "faqat chet el" deb belgilanadi va qarshi hisobga qaralmaydi.

> [!WARNING]
> Jami summa etalonga mos, lekin ustunlar orasida farq bor bo'lsa, xato **summada emas, taqsimotda**. Bunda qatorlarni qayta yig'ishga emas, ustun qoidasini tekshirishga vaqt sarflang.

## 6. Yaxlitlash tartibi

Shakl ming so'mda. Savol: avval yig'ib keyin yaxlitlaymizmi, yoki har qatorni yaxlitlab keyin yig'amizmi?

| Qator | Aniq summa | Yaxlitlangan |
|---|---|---|
| 1a | 1.4 | 1 |
| 1b | 1.4 | 1 |
| 1c | 1.4 | 1 |
| **Jami** | 4.2 → **4** | 1 + 1 + 1 = **3** |

Ikki usul turli javob beradi. MB shaklida jami qator **yaxlitlangan qatorlar yig'indisi** (aks holda shakldagi arifmetika tekshiruvi buziladi). Demak: avval har bir asosiy qatorni yaxlitlang, keyin jamilarni shu yaxlitlangan qiymatlardan yig'ing.

## 7. Bo'sh qatorlar ham chiqishi kerak

Agar biror qatorga shu kuni hech qanday hisob tushmasa, `GROUP BY` uni umuman chiqarmaydi. Shaklda esa u qator **0** bilan turishi kerak. Yechim: **bazaviy qatorlar lug'ati** (shakldagi hamma qator) va unga natijani `LEFT JOIN` qilish, bo'sh joyni `COALESCE(..., 0)` bilan to'ldirish. 4-jadvalda summasiz **sarlavha qatorlari** ham bor: ular ham lug'atdan chiqadi.

## 8. Umumiy skelet (o'quv SQL)

Jadval nomlari o'ylab topilgan, haqiqiy SQL yopiq repoda.

```sql
INSERT INTO hisobot_daromad (sana, qator, milliy, chet_el)
WITH ytd AS (
    -- Har kun uchun yil boshidan aylanma, ishora sinf bo'yicha
    SELECT k.sana, h.hisob, h.qarshi_hisob,
           SUM(COALESCE(a.summa, 0) * s.sinf_ishora)
               OVER (PARTITION BY h.hisob, h.qarshi_hisob, YEAR(k.sana)
                     ORDER BY k.sana) AS summa_ytd
    FROM kalendar k
    CROSS JOIN (SELECT DISTINCT hisob, qarshi_hisob FROM kunlik_aylanma) h
    LEFT JOIN kunlik_aylanma a
           ON a.sana = k.sana AND a.hisob = h.hisob
          AND a.qarshi_hisob = h.qarshi_hisob
    JOIN sinf_ishorasi s ON s.sinf = LEFT(h.hisob, 1)
),
qatorlar AS (
    -- Hisob → qator, ustunga ajratish, keyin qatorni yaxlitlash
    SELECT y.sana, m.qator,
           ROUND(SUM(CASE WHEN m.faqat_chet_el = 0
                           AND y.qarshi_hisob <> 'VALYUTA_POZ'
                          THEN y.summa_ytd ELSE 0 END) / 100000) AS milliy,
           ROUND(SUM(CASE WHEN m.faqat_chet_el = 1
                            OR y.qarshi_hisob = 'VALYUTA_POZ'
                          THEN y.summa_ytd ELSE 0 END) / 100000) AS chet_el
    FROM ytd y
    JOIN hisob_qator m ON y.hisob LIKE m.niqob
    GROUP BY y.sana, m.qator
)
-- Bazaviy qatorlar lug'ati: summasi yo'q qator ham 0 bilan chiqadi
SELECT k.sana, b.qator,
       COALESCE(q.milliy, 0), COALESCE(q.chet_el, 0)
FROM kalendar k
CROSS JOIN bazaviy_qatorlar b
LEFT JOIN qatorlar q ON q.sana = k.sana AND q.qator = b.qator
ORDER BY k.sana, b.tartib;
```

Soddalik uchun bu yerda "aniq hisob niqobdan ustun" qoidasi va jami qatorlar hisobi tushirib qoldirilgan. Diqqat qiling: `ORDER BY` `INSERT` ichida, oxirgi `SELECT` da.

## 9. 4-jadvalning farqi

4-jadval mantiqan 3-jadval bilan bir xil (yil boshidan, ishora, moslik, yaxlitlash). Farqlari:

| | 3-jadval | 4-jadval |
|---|---|---|
| Hisoblar | barcha daromad va xarajat | faqat foiz daromadi va foiz xarajati |
| Ustunlar | milliy / chet el | bitta summa |
| Qatorlar | ~50 | ko'proq, mijoz turi bo'yicha maydalangan |
| Qiyin joy | ustunga ajratish | **qisman hisoblar** |

**Qisman hisob** — yo'riqnomada bir nechta qatorga taalluqli bo'lishi mumkin bo'lgan hisob. Masalan, bitta hisob ham aholi, ham yakka tadbirkorlardan foizni saqlaydi. Bunday hisoblar etalonda qaysi qatorga qo'yilgan bo'lsa, shunga qarab joylashtirildi va ochiq savol sifatida yozib qo'yildi.

> [!NOTE]
> 4-jadvalning yangi versiyasi yozilgan, lekin hali ishga tushirilmagan. Navbatdagi qadam: natija jadvalini qayta yaratish (ustunlar o'zgargan), `INSERT` ni bajarish va ikki oy oxiri sanasida etalon bilan solishtirish.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Kalendar jadvali bilan har kun chiqarish | Aylanmasi yo'q kun ham hisobotda bo'lishi kerak |
| Ishora sinf bo'yicha, `ABS` emas | Storno qatorni kamaytirishi kerak |
| Hisob → qator alohida jadvalda | Bir joyda o'zgartiriladi, biznes o'qiy oladi |
| Aniq hisob niqobdan ustun | Ikki marta sanash bo'lmaydi |
| Avval qator yaxlitlanadi, keyin jami | Shakl arifmetikasi shunday |
| Bazaviy qatorlar lug'ati | Bo'sh qator 0 bilan chiqadi |

## ✍️ O'zingizni tekshiring

1. Daromad hisobida: asosiy provodka −200, storno +50. `ABS` usuli va sinf ishorasi usuli qanday natija beradi?
2. Qatorlar: 2.6, 2.6, 2.6 (ming so'm). Shakldagi jami qator nechaga teng bo'lishi kerak?
3. Jami summa etalonga mos, lekin milliy ustunda −9, chet el ustunida +9 farq. Qayerdan qidirasiz?

<details markdown="1">
<summary>Javoblar</summary>

1. `ABS`: 200 + 50 = **250** (xato). Sinf ishorasi (−1): 200 − 50 = **150** (to'g'ri).
2. Har qator 3 ga yaxlitlanadi, jami 3 + 3 + 3 = **9** (7.8 ni yaxlitlab 8 emas).
3. Ustunga ajratish qoidasida: qarshi hisob qoidasi yoki "faqat chet el" belgisi.

</details>

📁 **Haqiqiy hujjat:** `cb_reports/04_3jadval_daromad/` va `cb_reports/05_4jadval_foiz/` (yopiq repo)

⬅️ [Kirishga qaytish](README.md) · ➡️ [18-jadval: majburiyatlar muddati](02-majburiyatlar-muddati.md)
