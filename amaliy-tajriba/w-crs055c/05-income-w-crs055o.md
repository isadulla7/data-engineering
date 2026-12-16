# 05 — W_CRS055O, Income jadvali: ikki tuzatish

> ⏱️ O'qish: 45 daqiqa · 📊 Daraja: o'rta · 🧩 Mavzu: qatorlarni ustunlarga to'g'ri bo'lish, hisobni qo'shimcha belgi bo'yicha ajratish

Shu kuni yana bir hisobot bilan ishlandi: **W_CRS055O**, undagi **Income** jadvali. Bu darsda SQL yo'q. Faqat mantiq: nima noto'g'ri edi, qanday topildi va qoida qanday o'zgardi.

## 🎯 Bu darsdan keyin siz

- [ ] daromadlar hisobotida "valyuta operatsiyalaridan" va "milliy valyutadagi operatsiyalardan" ustunlari qanday to'ldirilishini tushunasiz;
- [ ] umumiy qoida ba'zi qatorlar uchun nega ishlamasligini ko'rasiz;
- [ ] bitta balans hisobini (45994) **mijoz hisobining oxirgi 3 raqami** bo'yicha turli qatorlarga bo'lishni tushunasiz;
- [ ] ikki hisobot bitta hisobni turlicha talqin qilganda nima qilish kerakligini bilasiz.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Daromadlar hisoboti** (income statement, P&L) | Davr ichida bank qancha daromad qilgani va qancha xarajat qilganini ko'rsatadigan hisobot. P&L = profit and loss, foyda va zarar. | Oilaning yillik "kirim-chiqim" daftari. |
| **Yil boshidan** (year-to-date, YTD) | 1-yanvardan shu kungacha yig'ilgan summa. Har kun yangilanadi. | "Yil boshidan beri 12 mln ishladim." |
| **gold qatlam** | Hisobot va tahlil uchun tayyor, biznes tilidagi jadvallar qatlami (silver'dan keyingi bosqich). | Tayyor, idishga solingan ovqat. |
| **`gold.management_pnl`** | Boshqaruv uchun tayyorlangan daromad/xarajat jadvali. Income jadvali shundan olinadi. | |
| **Korrespondent hisob** (counter account) | Provodkaning **ikkinchi** tomonidagi hisob. Daromad hisobi kreditlansa, pul qaysi hisobdan kelgani. | "Bu pul qayerdan keldi?" savolining javobi. |
| **17101** | Valyuta pozitsiyasi hisobi. Korrespondent hisob shu bo'lsa, operatsiya valyuta bilan bog'liq. | |
| **`from_foreign_oper_sum_eqv`** | "Chet el valyutasidagi operatsiyalardan" ustuni (so'm ekvivalentida). | |
| **`from_local_oper_sum_eqv`** | "Milliy valyutadagi (so'm) operatsiyalardan" ustuni. | |
| **Kurs farqi daromadi / zarari** | Valyuta kursi o'zgarishidan bankka kelgan foyda (454xx) yoki zarar (553xx). | Dollar qimmatlashdi, cho'ntakdagi dollar so'mda ko'proq turadi. |
| **Zaxira** (reserve) | Kredit qaytmasligi mumkinligi uchun oldindan chetga qo'yilgan pul. Xarajat sifatida yoziladi. | "Qaytmasa kerak" deb qarzni xayolan hisobdan chiqarish. |
| **Zaxirani tiklash** (reversal) | Kerak bo'lmay qolgan zaxira qaytariladi va **daromad** bo'ladi. | Qarz qaytdi: xayolan yo'qotilgan pul yana bor. |
| **Hisobdan chiqarilgan kredit** (write-off) | Qaytmaydi deb balansdan butunlay o'chirilgan kredit. Keyin undirilsa, daromad bo'ladi. | Unutilgan qarzni yillar o'tib qaytarishdi. |
| **Mijoz hisobi suffiksi** (oxirgi 3 raqam) | Uzun hisob raqamining oxirgi 3 raqami. Bir xil balans hisobi ichida hisoblarni turlarga ajratadi. | Bitta papka ichida rangli belgilar bilan ajratilgan varaqlar. |
| **Metodologiya egasi** | Hisobot qoidalarini belgilaydigan va tasdiqlaydigan mas'ul xodim yoki bo'lim. | Imtihon qoidalarini tuzgan o'qituvchi. |

---

## 1. Income jadvali qanday tuzilgan 🧾

Income jadvali — 2026 yil daromad va xarajatlari, **har kun uchun yil boshidan** yig'ilgan holda. Har bir qator (masalan 4b, 5b, 4e…) uchun summa ikki ustunga bo'linadi:

| Qator | Chet el valyutasidagi operatsiyalardan | Milliy valyutadagi operatsiyalardan |
|---|---|---|
| 4b. Kurs farqidan daromad | ? | ? |
| 5b. Kurs farqidan zarar | ? | ? |
| … | … | … |

Bo'lish uchun umumiy qoida bor edi:

```mermaid
flowchart LR
    A["Daromad/xarajat provodkasi"] --> B{"Korrespondent hisob<br/>17101 mi?"}
    B -->|"ha"| F["from_foreign_oper"]
    B -->|"yo'q"| L["from_local_oper"]
```

Mantiq: agar pul valyuta pozitsiyasi hisobi (17101) orqali kelgan bo'lsa, bu valyuta operatsiyasi. Ko'p qatorlar uchun bu to'g'ri ishlaydi.

## 2. 1-tuzatish: 4b va 5b butunlay "valyuta" ustuniga 💱

**Muammo.** 2026-11-30 holatida 5b qatori (kurs farqidan zarar) bunday chiqdi:

| Qator | Valyutadan | Milliydan |
|---|---|---|
| 5b | 81 796 487 | **2 653 084** |

Lekin kurs farqi zarari **ta'rifiga ko'ra** valyuta bilan bog'liq: kurs o'zgarmasa, bu zarar umuman bo'lmaydi. "Milliy valyutadagi operatsiyadan kurs farqi" degan narsa mantiqan mavjud emas. Demak 2 653 084 noto'g'ri ustunga tushgan.

**Sabab.** Umumiy qoida (17101 → valyuta, aks holda → milliy) **barcha qatorlarga** bir xil qo'llangan. 4b (454xx) va 5b (553xx) provodkalarining bir qismida korrespondent hisob 17101 emas edi (kurs farqi boshqa hisoblar orqali ham yoziladi). Qoida ularni "milliy" deb belgiladi.

**Yechim.**

| Qator | Hisoblar | Yangi qoida |
|---|---|---|
| 4b | 454xx | **butun summa** → `from_foreign_oper_sum_eqv`, `from_local_oper` = 0 |
| 5b | 553xx | **butun summa** → `from_foreign_oper_sum_eqv`, `from_local_oper` = 0 |
| qolgan qatorlar | — | eski qoida: 17101 → valyuta, aks holda → milliy |

Tuzatishdan keyin 2026-11-30 da 5b: valyutadan 81 796 487 + 2 653 084 = **84 449 571**, milliydan **0**. Qatorning jami summasi o'zgarmadi, faqat ustunlar orasida to'g'ri taqsimlandi.

**Jami qatorlar o'z-o'zidan tuzaldi.** 4h, 5f, 6, 8, 9, 10 — bular jami qatorlar: ular asosiy qatorlarni qo'shib chiqadi. Ularga alohida tuzatish kerak bo'lmadi, chunki ular formulaga ko'ra 4b va 5b dan **hisoblanadi**, alohida yozilmaydi.

> [!TIP]
> **Saboq:** umumiy qoida — yaxshi boshlang'ich nuqta, lekin har bir qatorning **ma'nosini** o'qib chiqing. "Bu qatorda milliy ustun umuman bo'lishi mumkinmi?" degan savol xatoni bir zumda ko'rsatadi. Va jami qatorlarni har doim asosiy qatorlardan **hisoblang**, qo'lda yozmang: bitta tuzatish butun hisobotga avtomatik tarqaladi.

## 3. 2-tuzatish: 45994 ni oxirgi 3 raqam bo'yicha bo'lish ✂️

**Muammo.** 459xx guruhi — "boshqa foizsiz daromadlar". Uning ichida **45994** hisobi bor, va u bitta ma'noga ega emas: bir hisob raqami ostida bir necha xil daromad yoziladi. Qaysi daromad ekanini **mijoz hisobining oxirgi 3 raqami** (suffiks) ko'rsatadi.

**Qoida:**

```mermaid
flowchart TD
    A["459xx daromadi"] --> B{"Balans hisobi?"}
    B -->|"45921, 45924"| F["4f. Hisobdan chiqarilgan<br/>kreditlar undirilishi"]
    B -->|"45994"| C{"Oxirgi 3 raqam?"}
    C -->|"110"| E["4e. Zarar zaxiralarini tiklash"]
    C -->|"006"| F
    C -->|"boshqa"| G["4g. Boshqa foizsiz daromadlar"]
    B -->|"boshqa 459xx"| G
```

| Shart | Qator | Ma'nosi |
|---|---|---|
| 45994, suffiks **110** | **4e** | Zarar zaxiralarini tiklash: kerak bo'lmay qolgan zaxira daromadga qaytdi |
| 45994, suffiks **006** | **4f** | Hisobdan chiqarilgan kreditlar undirilishi |
| 45921, 45924 | **4f** | (xuddi shu ma'no, alohida hisoblar) |
| 459xx ning qolgani, shu jumladan boshqa suffiksli 45994 | **4g** | Boshqa foizsiz daromadlar |

**Tartib muhim.** Avval aniq shartlar (110, 006, 45921, 45924), keyin "qolgan hammasi". Agar "459xx → 4g" qoidasi birinchi tekshirilsa, 45994 ning hamma summasi 4g ga tushib ketadi va 4e, 4f kam chiqadi. SQL'da bu `CASE WHEN` shartlari tartibiga to'g'ri keladi (SQL bo'limi, 2-dars): birinchi mos kelgan shart ishlaydi.

**w_crs055C bilan bog'liqlik.** Xuddi shu qoida w_crs055C dagi 6b jadvalining **6д / 6е / 6ж** qatorlari bo'linishini ham tushuntiradi. [Tekshiruv darsida](03-tekshiruv.md#etalondagi-ikki-marta-sanash) 45994 etalonda bir necha joyda uchragani aytilgan edi. Bir qismi shu bilan izohlanadi: 45994 bitta hisob emas, suffiksga qarab turli qatorlarga bo'linadigan **bir nechta** ma'no.

> [!WARNING]
> **Saboq:** balans hisobi (5 xonali kod) har doim ham yetarli emas. Ba'zi hisoblar ichida qo'shimcha belgi (suffiks, mijoz turi, valyuta) bo'yicha yana bo'linish bor. Etalonda bir hisob bir necha qatorda uchrasa, darhol "ikki marta sanash" deb xulosa qilmang: avval hisob raqamining **qolgan qismiga** qarang.

## 4. Ochiq savol: 56718 qaysi qatorga? ❓

Ikki hisobot bir hisobni turlicha talqin qiladi:

| Hisobot | Qator | Ma'nosi |
|---|---|---|
| W_CRS055O, Income | **7i** | Jarimalar va penyalar |
| w_crs055C, 6b | **9б** | Ichki operatsion risk yo'qotishlari |

Bu **OT** natijasini o'zgartirmaydi (6b dagi yakuniy hisobga ta'sir qilmaydi). Lekin bitta hisob ikki hisobotda ikki xil ma'noda turishi kelajakda chalkashlik keltiradi. To'g'ri talqinni **metodologiya egasi** tasdiqlashi kerak.

> [!NOTE]
> **Data engineer bu yerda nima qiladi?** O'zi qaror qilmaydi. Farqni aniq yozib (qaysi hisob, qaysi hisobotda qaysi qator, natijaga ta'siri bor-yo'qligi) mas'ul kishiga yuboradi va javobni kutadi. Javob kelguncha kod o'zgarmaydi, savol esa ochiq turadi.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Umumiy bo'lish qoidasini har qator ma'nosi bilan tekshiring | 4b/5b kabi qatorlar ta'rifiga ko'ra faqat bitta ustunga tegishli |
| Jami qatorlar = asosiy qatorlar yig'indisi | Bitta tuzatish hamma joyga o'zi tarqaladi |
| Ba'zi hisoblar suffiks bo'yicha bo'linadi | 45994: 110 → 4e, 006 → 4f, boshqasi → 4g |
| Shartlar tartibi: aniqdan umumiyga | "Qolgan hammasi" oxirida bo'lishi kerak |
| Hisobotlar orasidagi ziddiyatni hujjatlashtiring | Qarorni metodologiya egasi qiladi |

## ✍️ O'zingizni tekshiring

1. 4b qatori: korrespondenti 17101 bo'lgan qism 500, boshqa korrespondentli qism 40. Eski va yangi qoidada ustunlar qanday to'ladi?
2. 45994 hisobi, suffiksi 006, summa 120. Qaysi qatorga tushadi? Suffiksi 205 bo'lsa-chi?
3. Nega 4h, 5f kabi jami qatorlar uchun alohida tuzatish kerak bo'lmadi?

<details markdown="1">
<summary>Javoblar</summary>

1. Eski: valyutadan 500, milliydan 40. Yangi: valyutadan 540, milliydan 0.
2. 006 → **4f** (hisobdan chiqarilgan kreditlar undirilishi). 205 → **4g** (boshqa foizsiz daromadlar).
3. Ular asosiy qatorlar yig'indisidan hisoblanadi. 4b va 5b to'g'rilangani bilan jami qatorlar ham avtomatik to'g'ri bo'ldi.

</details>

⬅️ [Kirishga qaytish](README.md)
