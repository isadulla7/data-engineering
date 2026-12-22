# 02 — 3- va 4-jadval: daromad va foiz tahlili

> ⏱️ O'qish: 1,5 soat · 📊 Daraja: o'rta · 🧩 SQL: window `SUM`, moslik jadvali bilan `JOIN`, `CASE`, `ROUND`

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** bitta hisobotning ikki jadvali.

- **3-jadval (daromad va xarajatlar):** bank yil boshidan bugungacha qancha daromad qildi va qancha sarfladi. Har bir qator ikki ustunda: milliy valyutadagi operatsiyalardan va chet el valyutasidagi operatsiyalardan.
- **4-jadval (foiz tahlili):** 3-jadvaldagi "foiz daromadi" va "foiz xarajati" qatorlarini maydalab ko'rsatadi: foizni kimdan oldik (aholi, korxonalar, banklar), kimga to'ladik (depozitchilar, kreditorlar).

**Qayerda ishlatiladi:** MB bankning pulni qayerdan topayotganini kuzatadi. Masalan, bank daromadining katta qismi bitta mijoz turidan kelsa, bu risk.

**Maqsadi:** buxgalteriya schotlaridagi kunlik aylanmalarni MB shaklidagi qatorlarga to'g'ri yig'ish.

**Qaysi schotlardan:** faqat **4-sinf** (daromad) va **5-sinf** (xarajat). Boshqa sinf bu hisobotga kirmaydi. Aniq ro'yxat [2-bo'limda](#2-3-jadval-har-qator-qaysi-schotlardan).

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Daromad schoti, xarajat schoti** | Har bir daromad yoki xarajat turi uchun alohida "quti". Daromad schotlari **4** bilan, xarajat schotlari **5** bilan boshlanadi. | Oila daftarida "maosh", "ijara", "oziq-ovqat" ustunlari. |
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

## 2. 3-jadval: har qator qaysi schotlardan

Uch xonali kod "shu bilan boshlanadigan hammasi" degani: 402 = 40200–40299. Besh xonali kod aniq bitta schot.

### Foizli daromad (1) va foizli xarajat (2)

| Qator | Nomi | Schotlar |
|---|---|---|
| 1а | Markaziy bankdagi puldan foiz | 402 |
| 1б | boshqa banklardagi puldan foiz | 404 |
| 1в | so'ndirishgacha saqlanadigan qog'ozlardan foiz | 448 |
| 1г | savdo portfelidagi va sotish uchun mavjud qog'ozlardan foiz | 406, 407 |
| 1д | mijozlarning veksel va akkreditiv majburiyatlaridan | 410 |
| 1е | akseptlar bo'yicha | 412 |
| **1ж** | **kredit va lizingdan foiz** (eng katta qator) | 414–447, 451 |
| 1з | REPO bo'yicha sotib olingan qog'ozlardan | 450 |
| 1и | boshqa foizli daromad | 449 |
| 1к | *jami: 1а + ... + 1и* | hisoblanadi |
| 2а | talab qilib olinguncha depozitlarga to'langan foiz | 501 |
| **2б** | **muddatli depozitlarga foiz** | 506, 511, 54204, 54206 |
| 2в | Markaziy bankka foiz | 516 |
| 2г | boshqa banklarga foiz | 521 |
| 2д | *jami depozitlar: 2а + 2б + 2в + 2г* | hisoblanadi |
| 2е | olingan kreditlarga foiz | 531, 541 |
| 2ж | REPO bo'yicha sotilgan qog'ozlarga | 543 |
| 2з | boshqa foizli xarajat | 526, 549, 54202, 54208, 54210, 54222 |
| 2к | *jami foizli xarajat* | hisoblanadi |

**Nega 54204 va 54206 qarz qog'ozlari guruhidan (542) olinib, depozit qatoriga qo'yilgan?** Ular jamg'arma va depozit **sertifikatlari**. Shaklan qimmatli qog'oz, mazmunan esa muddatli omonat. Xuddi shu sabab bilan 1-jadvalda 23604 va 23606 ham muddatli depozitlarga qo'shiladi.

### Zaxira xarajati (3)

| Qator | Nima uchun zaxira | Schotlar |
|---|---|---|
| 3 | *1к − 2к: zaxiradan oldingi sof foiz daromadi* | hisoblanadi |
| 3а | kredit va lizing | 56802, 56803, 56814, 56838, 56842, 57701 |
| 3б | qimmatli qog'ozlar | 56806, 56818, 56822, 56824 |
| 3в | investitsiyalar | 56808, 56826, 56828 |
| 3г | boshqa aktivlar | 56804, 56810, 56830, 56832, 56834, 56839, 56840, 56895, 57703, 57705, 57707 |
| 3д | *3 − 3а − 3б − 3в − 3г* | hisoblanadi |

Yo'riqnomada 56895 va 57705 uchun "tegishli qismi" deyilgan: ular bir nechta qatorga bo'linishi mumkin. Schot ichida belgi bo'lmagani uchun biz ularni to'liq 3г ga qo'ydik. Jami natija bundan o'zgarmaydi.

### Foizsiz daromad (4) va foizsiz xarajat (5)

| Qator | Nomi | Schotlar |
|---|---|---|
| 4а | xizmat va komissiya | 452 |
| 4б | valyutadan foyda | 454 |
| 4в | savdo operatsiyalaridan foyda | 456 |
| 4г | investitsiya foydasi va dividend | 457, 458 |
| **4д** | zaxirani tiklash (kerak bo'lmay qolgan zaxira) | **45994, suffiks 110** |
| **4е** | hisobdan chiqarilgan kreditlar qaytishi | 45921, 45924 va **45994, suffiks 006** |
| **4ж** | boshqa foizsiz daromad | 459 ning qolgan hammasi |
| 4з | *jami 4* | hisoblanadi |
| 5а | xizmat va komissiya xarajati | 551 |
| 5б | valyutadan zarar | 553 |
| 5в | savdo operatsiyalaridan zarar | 556 |
| 5г | investitsiya zarari | 557, 558 |
| 5д | boshqa foizsiz xarajat | 559 |
| 5е | *jami 5* | hisoblanadi |
| 6 | *3д + 4з − 5е* | hisoblanadi |

### Operatsion xarajat (7) va foyda (8–10)

| Qator | Nomi | Schotlar |
|---|---|---|
| 7а | oylik va xodimlar xarajati | 561 |
| 7б | ijara va ta'minot | 562 |
| 7в | xizmat safari va transport | 563 |
| 7г | ma'muriy | 564 |
| 7д | reprezentatsiya va xayriya | 565 |
| 7е | eskirish (amortizatsiya) | 566 |
| 7ж | sug'urta | 56710 |
| 7з | soliqlar (foyda solig'idan tashqari) | 56714 |
| 7и | jarima va penya | 56718 |
| 7к | boshqa operatsion xarajat | 567 ning qolgani |
| 7л | *jami 7* | hisoblanadi |
| 8 | *6 − 7л: soliqqacha foyda* | hisoblanadi |
| 8а | foyda solig'i | 569 |
| 9 | *8 − 8а* | hisoblanadi |
| 9а, 9б | favqulodda daromad yoki zarar, tuzatishlar | odatda 0 |
| **10** | ***sof foyda*** | hisoblanadi |

```mermaid
flowchart TD
    A["1к foizli daromad<br/>4xx"] --> S3["3 = 1к − 2к"]
    B["2к foizli xarajat<br/>5xx"] --> S3
    S3 --> S3d["3д = 3 − zaxira (568, 577)"]
    S3d --> S6["6 = 3д + 4з − 5е"]
    C["4з foizsiz daromad<br/>452–459"] --> S6
    D["5е foizsiz xarajat<br/>551–559"] --> S6
    S6 --> S8["8 = 6 − 7л (561–567)"]
    S8 --> S10["10 = 8 − foyda solig'i (569)"]
```

> [!TIP]
> **Tekshiruv:** 10-qator (sof foyda) butun 4-sinf yig'indisidan 5-sinf yig'indisini ayirganga teng bo'lishi kerak. Teng bo'lmasa, qaysidir schot birorta qatorga tushmagan yoki ikki qatorga tushgan.

## 3. Kunlik aylanmadan "yil boshidan"ga

Manba jadvalda har kun, har hisob uchun bitta aylanma bor. Hisobot esa **har kuni yil boshidan yig'ilgan** summani so'raydi.

O'ylab topilgan misol (ming so'm), bitta hisob:

| Sana | Kunlik aylanma | Yil boshidan |
|---|---|---|
| 01-02 | 10 | 10 |
| 01-03 | 0 (yozuv yo'q) | **10** |
| 01-04 | 5 | 15 |

Tuzoq: 01-03 da aylanma yo'q, jadvalda **qator ham yo'q**. Agar faqat mavjud qatorlardan hisoblasak, 01-03 kuni hisobotda umuman chiqmaydi. Yechim w_crs055C darsidagidek: **kalendar jadvali** (har kun bitta qator) bilan birlashtirish, keyin window `SUM(...) OVER (PARTITION BY hisob, yil ORDER BY sana)`.

## 4. Ishora: storno qatorni kamaytirishi kerak

Daromad kredit tomonida o'sadi (bazada musbat), xarajat debet tomonida o'sadi (bazada manfiy). Hisobotda esa daromad ham, xarajat ham **musbat** ko'rinishi kerak.

Birinchi variant xato edi: har hisob juftligi uchun `ABS(summa)` olindi. Misol:

| Provodka | Bazada | `ABS` bilan | To'g'ri |
|---|---|---|---|
| Daromad yozildi | +100 | 100 | 100 |
| Xato, storno qilindi | −30 | **+30** | **−30** |
| Jami | +70 | **130** | **70** |

`ABS` stornoni ham daromad qilib qo'shib yubordi.

**To'g'ri yo'l:** ishorani **hisob sinfi** bo'yicha bir marta normallashtirish. Daromad (4-sinf) `+1` ga, xarajat (5-sinf) `−1` ga ko'paytiriladi. Shunda asosiy provodka musbat, storno esa manfiy bo'lib qoladi va qatorni kamaytiradi.

> [!NOTE]
> Ba'zi tayyor daromad-xarajat jadvallarida ishora teskari saqlangan bo'ladi (daromad manfiy). Yangi jadval bilan ishlashdan oldin bitta tanish schotga qarang, masalan kredit foizi (425xx): manfiy bo'lsa, koeffitsientlarni almashtiring.

> [!TIP]
> **Saboq:** `ABS` — "ishorani yo'qot" degani. Agar ma'lumotda ma'noli manfiy qiymatlar (storno, qaytarish) bo'lsa, `ABS` ularni buzadi. Ishorani qoida bilan almashtiring, yo'qotmang.

## 5. Moslik jadvali: hisob → qator

Hisobotda 50 dan ortiq qator, bankda yuzlab hisob bor. Bog'lanishni `CASE WHEN` ichiga yozib qo'yish mumkin, lekin:

- qoida o'zgarsa SQL ni qidirib o'zgartirish kerak;
- ikkinchi hisobot xuddi shu bog'lanishni ishlatsa, ikki joyda farqlanib ketadi;
- biznes xodimi `CASE` ni o'qiy olmaydi, jadvalni esa o'qiy oladi.

Shuning uchun alohida moslik jadvali:

| niqob | aniq schot | suffiks | qator |
|---|---|---|---|
| `402%` | | | 1а |
| `425%` | | | 1ж |
| `459%` | | | 4ж |
| | `45921` | | 4е |
| | `45994` | `110` | 4д |
| | `45994` | `006` | 4е |

**Tartib qoidasi: aniqdan umumiyga.** `45921` ham `459%` niqobiga tushadi. Agar ikkalasi bir vaqtda ishlasa, summa ikki marta sanaladi. Shuning uchun aniq hisob niqobdan **ustun** turadi: avval aniq moslik qidiriladi, topilmasa eng uzun niqob.

**Bitta schot ichida bo'linish.** 45994 bitta raqam ostida bir necha ma'noni saqlaydi, shuning uchun u 20 xonali hisobning oxirgi 3 raqami (suffiks) bo'yicha uch qatorga bo'linadi. Bu [w_crs055C, 5-darsda](../w-crs055c/05-income-w-crs055o.md) batafsil.

## 6. Ustunga ajratish

Daromad va xarajat schotlarining o'zi **doim so'mda** yuritiladi (hisob raqamidagi valyuta kodi `000`). Shuning uchun 1-darsdagi "6–8-belgiga qara" usuli bu yerda ishlamaydi. O'rniga provodkaning ikkinchi tomoniga qaraladi: qarshi schot **17101** (valyuta pozitsiyasi) bo'lsa, daromad valyutadagi operatsiyadan kelgan va chet el ustuniga tushadi. Aks holda milliy ustunga.

Mantiqan bahsli joy: 4б (454) va 5б (553) **ta'rifiga ko'ra** valyutadan kelgan foyda va zarar. Ularning qarshi schoti 17101 bo'lmagan qismi umumiy qoida bilan milliy ustunga tushib qoladi. Buni qanday hal qilish [w_crs055C, 5-darsda](../w-crs055c/05-income-w-crs055o.md) muhokama qilingan. Qaysi variant tanlansa ham jami ustun o'zgarmaydi.

> [!WARNING]
> Jami summa etalonga mos, lekin ustunlar orasida farq bor bo'lsa, xato **summada emas, taqsimotda**. Bunda qatorlarni qayta yig'ishga emas, ustun qoidasini tekshirishga vaqt sarflang.

## 7. Yaxlitlash tartibi

Shakl ming so'mda. Savol: avval yig'ib keyin yaxlitlaymizmi, yoki har qatorni yaxlitlab keyin yig'amizmi?

| Qator | Aniq summa | Yaxlitlangan |
|---|---|---|
| 1a | 1.4 | 1 |
| 1b | 1.4 | 1 |
| 1c | 1.4 | 1 |
| **Jami** | 4.2 → **4** | 1 + 1 + 1 = **3** |

Ikki usul turli javob beradi. MB shaklida jami qator **yaxlitlangan qatorlar yig'indisi** (aks holda shakldagi arifmetika tekshiruvi buziladi). Demak: avval har bir asosiy qatorni yaxlitlang, keyin jamilarni shu yaxlitlangan qiymatlardan yig'ing.

## 8. Bo'sh qatorlar ham chiqishi kerak

Agar biror qatorga shu kuni hech qanday hisob tushmasa, `GROUP BY` uni umuman chiqarmaydi. Shaklda esa u qator **0** bilan turishi kerak. Yechim: **bazaviy qatorlar lug'ati** (shakldagi hamma qator) va unga natijani `LEFT JOIN` qilish, bo'sh joyni `COALESCE(..., 0)` bilan to'ldirish. 4-jadvalda summasiz **sarlavha qatorlari** ham bor: ular ham lug'atdan chiqadi.

## 9. Umumiy skelet (o'quv SQL)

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
           ROUND(SUM(CASE WHEN y.qarshi_hisob <> '17101'
                          THEN y.summa_ytd ELSE 0 END) / 100000) AS milliy,
           ROUND(SUM(CASE WHEN y.qarshi_hisob = '17101'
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

## 10. 4-jadval: foiz kimdan va kimga

4-jadval mantiqan 3-jadval bilan bir xil (yil boshidan, ishora, moslik, yaxlitlash). Farqlari:

| | 3-jadval | 4-jadval |
|---|---|---|
| Hisoblar | barcha daromad va xarajat | faqat foiz daromadi va foiz xarajati |
| Ustunlar | milliy / chet el | bitta summa |
| Qatorlar | ~50 | ko'proq, mijoz turi bo'yicha maydalangan |
| Qiyin joy | ustunga ajratish | **qisman hisoblar** |

### 4-jadval qatorlari va schotlari

Bu yerda asosiy savol "nimadan" emas, "**kimdan** va **kimga**". Kredit foizi schotlari ham qarz oluvchi turi bo'yicha ajratilgan.

| Qator | Kimdan foiz oldik | Schotlar |
|---|---|---|
| 1а | Markaziy bank | 414 |
| 1б | boshqa banklar | 416, 440, 45101 |
| 1в | hukumat | 418, 442 |
| **1г** | **jismoniy shaxslar** | 420, 443, 447 |
| 1д | davlat korxonalari | 422, 444, 45107 |
| 1е | qo'shma va chet el investitsiyali korxonalar | 424, 445, 45109, 45117 |
| **1ж** | **xususiy korxonalar** | 426, 446, 45105, 45113 |
| 1з | boshqalar (tadbirkorlar, NNT, nobank tashkilotlar ...) | 419, 421, 423, 425, 431, 436, 437, 439, 441, 45111, 45115, 45119, 45121 |
| 2а, 2б | Markaziy bank va boshqa banklardagi pul | 402; 404 |
| 3а | davlat qog'ozlari | 40601, 40605, 40701, 40705 |
| 3б | Markaziy bank qog'ozlari | 40609, 40709 |
| 3в | davlat korxonalari qog'ozlari | alohida schot yo'q, 0 |
| 3г | yevroobligatsiyalar | 40617, 40717 |
| 3д | xususiy korxonalar qog'ozlari | 40613, 40713 |
| 3е | boshqa qog'ozlar | 40694, 40794 |
| 4а–4д | so'ndirishgacha saqlanadigan qog'ozlar | 44801, 44805; 44809; 44813; 44817; 44894 |
| 5а, 5б | REPO; boshqa foizli daromad | 450; 410, 412, 449 |
| **6** | ***jami foizli daromad*** | 3-jadvaldagi **1к** ga teng |

| Kimga foiz to'ladik | Talab qilib olinguncha (7А) | Muddatli (7Б) |
|---|---|---|
| hukumat | 50101, 50103, 50104 | 50601, 50603, 50604, 51101, 51103–51105 |
| **jismoniy shaxslar** | 50106, 50110 | **50606, 51106** |
| davlat korxonalari | 50111 | 50611, 51111 |
| chet el investitsiyali korxonalar | 50114 | 50614, 51114 |
| **xususiy korxonalar** | 50108 | **50608, 51108** |
| boshqalar | 50116, 50118, 50121, 50126 | 50616–50626, 51116–51126, 54204, 54206 |

| Qator | Boshqa majburiyatlar bo'yicha foiz | Schotlar |
|---|---|---|
| 8а | to'lanmagan akseptlar | 526 |
| 8б | olingan kreditlar | 531, 541 |
| 8в | REPO bo'yicha sotilgan qog'ozlar | 543 |
| 8г | banklar, Markaziy bank va boshqalar | 516, 521, 549, 54202, 54208, 54210, 54222 |
| **9** | ***jami foizli xarajat*** | 3-jadvaldagi **2к** ga teng |

> [!IMPORTANT]
> **Ikki tayyor tekshiruv:** 4-jadvalning 6-qatori = 3-jadvalning 1к, 9-qatori = 2к. Bir xil pul ikki xil kesimda ko'rsatilgan, jami farq qilishi mumkin emas. Farq chiqsa, qaysidir schot bitta jadvalda bor, ikkinchisida yo'q.

**Qisman schot** — yo'riqnomada bir nechta qatorga taalluqli bo'lishi mumkin bo'lgan schot. Masalan, 40613 va 40713 (korxonalar qog'ozlari foizi) ham davlat korxonalari (3в), ham xususiy korxonalar (3д) uchun yozilgan; 447 (lizing foizi) bir nechta qatorda "qisman" deb uchraydi. Schotning o'zida egasi haqida belgi yo'q, shuning uchun ular etalonda qaysi qatorda bo'lsa, o'sha yerga qo'yildi va ochiq savol sifatida yozib qo'yildi.

## ❓ Tez-tez chiqadigan savollar

**Bu hisobot qoldiqdan olinadimi, provodkadanmi?** Ikkalasidan ham bo'ladi. Daromad va xarajat schotlari yil boshida noldan boshlanadi, shuning uchun ularning kun oxiridagi **qoldig'i** = yil boshidan yig'ilgan aylanma. Provodka esa faqat ustunga ajratish uchun kerak: qarshi schot faqat o'sha yerda ko'rinadi.

**Yil yopilgandan keyin nima bo'ladi?** 31-dekabrda daromad va xarajat schotlari foyda schotiga (312xx) o'tkazilib, nolga tushadi. Bu texnik provodka hisobotdan chiqarib tashlanadi, aks holda yillik daromad nol ko'rinadi.

**Nega zaxira (568) operatsion xarajatlarda emas?** Bank uchun zaxira kredit berishning narxi. Shuning uchun u foiz daromadidan darhol keyin, alohida bo'limda (3) ayriladi.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Kalendar jadvali bilan har kun chiqarish | Aylanmasi yo'q kun ham hisobotda bo'lishi kerak |
| Ishora sinf bo'yicha, `ABS` emas | Storno qatorni kamaytirishi kerak |
| 4-sinf daromad, 5-sinf xarajat, boshqasi kirmaydi | 10-qator = 4-sinf − 5-sinf |
| Hisob → qator alohida jadvalda | Bir joyda o'zgartiriladi, biznes o'qiy oladi |
| Aniq hisob niqobdan ustun | Ikki marta sanash bo'lmaydi |
| Avval qator yaxlitlanadi, keyin jami | Shakl arifmetikasi shunday |
| Bazaviy qatorlar lug'ati | Bo'sh qator 0 bilan chiqadi |

## ✍️ O'zingizni tekshiring

1. Daromad schotida: asosiy provodka +200, storno −50. `ABS` usuli va sinf ishorasi usuli qanday natija beradi?
2. Qatorlar: 2.6, 2.6, 2.6 (ming so'm). Shakldagi jami qator nechaga teng bo'lishi kerak?
3. Jami summa etalonga mos, lekin milliy ustunda −9, chet el ustunida +9 farq. Qayerdan qidirasiz?
4. Aholining muddatli depozitiga to'langan foiz 3-jadvalning va 4-jadvalning qaysi qatoriga, qaysi schotdan tushadi?

<details markdown="1">
<summary>Javoblar</summary>

1. `ABS`: 200 + 50 = **250** (xato). Sinf ishorasi (+1): 200 − 50 = **150** (to'g'ri).
2. Har qator 3 ga yaxlitlanadi, jami 3 + 3 + 3 = **9** (7.8 ni yaxlitlab 8 emas).
3. Ustunga ajratish qoidasida: qarshi schot 17101 qoidasi, ayniqsa 4б va 5б qatorlarida.
4. Schotlar 50606 va 51106. 3-jadvalda 2б, 4-jadvalda 7Б ning "jismoniy shaxslar" qatori.

</details>

📁 **Haqiqiy hujjat:** `cb_reports/04_3jadval_daromad/` va `cb_reports/05_4jadval_foiz/` (yopiq repo)

⬅️ [01 — Schotlar rejasi](01-schotlar-rejasi.md) · ➡️ [03 — 17-jadval: aktivlar muddati](03-aktivlar-17.md)
