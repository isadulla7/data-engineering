# w_crs055C — Kirish: vazifa, ma'lumotlar va atamalar

> 📅 Ish kuni: 2026-12-16 · 🏦 Soha: bank, prudensial hisobot · 🗃️ Platforma: StarRocks lakehouse · 📊 Daraja: o'rta

## 🎯 Bu bo'limdan keyin siz

- [ ] prudensial hisobot nima ekanini va data engineer unda nima qilishini tushunasiz;
- [ ] bank hisoblari (5 xonali balans hisobi), debet/kredit va qoldiq (saldo) nima ekanini bilasiz;
- [ ] provodkalar jadvalidan to'g'ri summani olish uchun qaysi filtrlar kerakligini bilasiz;
- [ ] tiyinni "ming so'm"ga to'g'ri o'girasiz;
- [ ] keyingi 4 darsdagi SQL'ni o'qishga tayyor bo'lasiz.

## Vazifa qisqacha

Markaziy bank (MB) banklardan muntazam **prudensial hisobotlar** talab qiladi. Ulardan biri **w_crs055C** shakli. Uning ikki bo'limi bilan ishladik:

| Bo'lim | Nomi | Nimani o'lchaydi | Batafsil |
|---|---|---|---|
| **6a** | FX_risk (valyuta riski) | Valyuta kursi o'zgarsa bank qancha yo'qotishi mumkin | [01-dars](01-valyuta-riski.md) |
| **6b** | Operation_risk (operatsion risk) | Ichki xato, firibgarlik, tizim nosozligidan yo'qotish uchun qancha kapital kerak | [02-dars](02-operatsion-risk.md) |

Vazifa: bu ikki bo'limni **lakehouse**dagi ma'lumotlardan SQL bilan hisoblash, natijani **etalon** Excel bilan qatorma-qator solishtirish va farqlarni topib tuzatish. Kun oxirida uchta tayyor SQL qoldi: [Yakuniy SQL](04-yakuniy-sql.md).

```mermaid
flowchart LR
    A["Bank tizimi (iABS)<br/>provodkalar, qoldiqlar"] --> B["Lakehouse (StarRocks)<br/>raw → silver"]
    B --> C["Bizning SQL<br/>6a va 6b hisobi"]
    C --> D["Hisobot jadvali"]
    E["Etalon Excel<br/>(to'g'ri deb qabul qilingan)"] -.->|"qatorma-qator<br/>solishtirish"| D
```

## 📖 Atamalar

Avval so'zlarni tushunib olamiz. Darslarda shular qayta-qayta uchraydi.

### Bank va buxgalteriya

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Prudensial hisobot** | Bank "sog'lom"ligini nazorat qilish uchun regulyatorga (MB) beriladigan majburiy hisobot. "Prudensial" = ehtiyotkorlik. | Shifokorga har yili topshiriladigan tibbiy ko'rik varaqasi. |
| **Regulyator** | Banklar uchun qoida chiqaradigan va nazorat qiladigan tashkilot. Bizda Markaziy bank. | Yo'l harakati qoidalarini chiqaradigan va jarima soladigan idora. |
| **Hisob** (account, `acc`) | Pul harakati yoziladigan "daftar varag'i". Bankda har bir hisobning uzun raqami bor. | Har bir mijozning alohida daftar varag'i. |
| **Balans hisobi** (5 xonali kod) | Hisob raqami ichidagi 5 raqam: hisob **turini** bildiradi (kassa, kredit, daromad, xarajat…). Hamma bir turdagi hisoblar bir xil kod bilan boshlanadi. | "Kommunal xarajatlar" papkasi: ichida gaz, svet, suv varaqlari. |
| **Hisoblar rejasi** | Barcha 5 xonali kodlar va ularning ma'nosi ro'yxati. | Kutubxona katalogi: qaysi raqamli javonda qanday kitob. |
| **Debet / Kredit** | Har bir pul o'tkazmasining ikki tomoni: qaysi hisobga **kirdi** (debet) va qaysidan **chiqdi** (kredit). | Cho'ntakdan hamyonga 10 000 so'm: hamyon debet, cho'ntak kredit. |
| **Provodka** (posting) | Bitta buxgalteriya yozuvi: "debet hisob X, kredit hisob Y, summa Z, sana D". | Daftardagi bitta qator: "12-dekabr, kassadan bankka 1 mln". |
| **Qoldiq** (saldo) | Ma'lum kun oxirida hisobda qancha pul turgani. | Kun oxirida hamyonda qolgan pul. |
| **Aylanma** (oborot) | Davr ichida hisobdan o'tgan pul yig'indisi (qoldiq emas!). | Bir oyda hamyonga kirgan barcha pul. |
| **Operatsion kun** (`oper_day`) | Bank yozuvlarni rasmiy qayd etgan kun. Kalendar kundan farq qilishi mumkin (dam olish kunlari ish bo'lmaydi). | Do'kon kassasi yopilgan kun. |
| **Yilni yopish** (312xx) | Yil oxirida daromad va xarajat hisoblari nolga tushirilib, natija foydaga o'tkaziladi. Bu haqiqiy daromad emas, **texnik** provodka. | Yil oxirida "kirim-chiqim" daftarini yopib, natijani "jami foyda" daftariga ko'chirish. |
| **So'm ekvivalenti** (`sum_eqv`) | Valyutadagi summa so'mga o'girilgani. Bir xil birlikda qo'shish uchun kerak. | 100 dollarni bugungi kurs bilan so'mga hisoblash. |
| **Tiyin** | So'mning yuzdan bir qismi. Bazada summalar ko'pincha tiyinda saqlanadi (kasr bo'lmasligi uchun). | 1 so'm = 100 tiyin. |

### Data engineering

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Lakehouse** | Katta hajmli xom fayllar ombori (data lake) va tartibli tahliliy baza (warehouse) birlashgan platforma. | Ham omborxona, ham tartibli do'kon peshtaxtasi bir binoda. |
| **StarRocks** | Tez tahliliy SQL so'rovlar uchun mo'ljallangan baza. SQL'i MySQL'ga o'xshaydi. | Katta hisob-kitoblar uchun tez kalkulyator. |
| **raw qatlam** | Manba tizimdan **o'zgartirilmasdan** ko'chirilgan ma'lumot. | Bozordan olib kelingan, hali yuvilmagan sabzavot. |
| **silver qatlam** | Tozalangan, nomlari va turlari tartibga keltirilgan ma'lumot. | Yuvilgan va to'g'ralgan sabzavot. |
| **iABS** | Bankning asosiy operatsion tizimi (core banking). Lakehouse ma'lumotlari shundan keladi. | Asl daftar. Lakehouse esa uning nusxasi. |
| **Etalon** | To'g'ri deb qabul qilingan namunaviy natija. Biz o'z natijamizni shu bilan solishtiramiz. | Imtihon javoblari kaliti. |
| **Kalendar jadvali** | Har bir kun uchun bitta qator bor jadval. Kunlik hisob kerak bo'lganda "bo'sh kun"larni ham ko'rsatish uchun. | Devordagi kalendar: hech narsa bo'lmagan kunlar ham bor. |
| **`INSERT … SELECT`** | `SELECT` natijasini to'g'ridan-to'g'ri jadvalga yozish. | Hisoblangan javobni daftarga ko'chirish. |
| **Window funksiya** (`LEAD`) | Har qator uchun **qo'shni qatorga** qarab qiymat olish. `LEAD` keyingi qatorni ko'radi. | Navbatda turib, orqangizdagi odamning ismini bilish. (SQL bo'limi, 6-dars.) |
| **CTE** (`WITH`) | So'rov ichida vaqtinchalik nomli natija. Uzun SQL'ni bo'laklarga bo'lib o'qishni osonlashtiradi. | Retseptdagi "avval xamir tayyorlang", "keyin qiyma" bosqichlari. (SQL bo'limi, 5-dars.) |

## Ma'lumot manbalari

Ikkala bo'lim uchun ikkita asosiy jadval ishlatildi.

### 1. `silver.f_posting` — provodkalar

Har qator = bitta provodka. Biz ishlatgan ustunlar:

| Ustun | Ma'nosi | Qanday ishlatdik |
|---|---|---|
| `oper_day` | Operatsion kun | Davr bo'yicha filtr (3 yil) |
| `cl_acc` | Odatda **debet** hisob | `SUBSTR(cl_acc, 8, 5)` → balans hisobi |
| `co_acc` | Odatda **kredit** hisob | `SUBSTR(co_acc, 8, 5)` → balans hisobi |
| `op_dc` | Yo'nalish belgisi | `op_dc = 4` bo'lsa, debet va kredit **almashadi** |
| `state_id` | Provodka holati | Faqat `41` (o'tkazilgan, yakunlangan) |
| `sum_eqv` | So'm ekvivalenti, **tiyinda** | `/ 100000` → ming so'm |

> [!IMPORTANT]
> **To'rtta qoida, bittasini unutsangiz natija noto'g'ri bo'ladi:**
>
> 1. **Debet/kredit almashishi.** `cl_acc` odatda debet, `co_acc` kredit. Lekin `op_dc = 4` bo'lgan qatorlarda teskari: `cl_acc` kredit, `co_acc` debet. Buni `CASE` bilan hal qilamiz.
> 2. **Faqat `state_id = 41`.** Boshqa holatlar: bekor qilingan, kutilayotgan va hokazo. Ular hisobotga kirmaydi.
> 3. **Yilni yopish provodkalari chiqarib tashlanadi.** Yil oxirida daromad/xarajat hisoblari 312xx hisoblariga yopiladi. Bu provodkalarni qoldirsangiz, yillik daromad **ikki marta** yoki **nol** bo'lib chiqadi.
> 4. **Balans hisobi = `SUBSTR(acc, 8, 5)`.** Bu bazada hisob raqamining 8-belgisidan boshlab 5 ta belgi balans hisobi kodi. `SUBSTR(matn, boshlanish, uzunlik)` matndan bo'lak kesib oladi.

**Debet/kredit almashishi** `CASE` bilan (SQL bo'limi, 2-dars):

```sql
SELECT
    oper_day,
    -- при op_dc = 4 дебет и кредит меняются местами
    CASE WHEN op_dc = 4 THEN SUBSTR(co_acc, 8, 5) ELSE SUBSTR(cl_acc, 8, 5) END AS dt_bal,
    CASE WHEN op_dc = 4 THEN SUBSTR(cl_acc, 8, 5) ELSE SUBSTR(co_acc, 8, 5) END AS ct_bal,
    -- тийины -> тысячи сумов
    sum_eqv / 100000 AS amount_th
FROM silver.f_posting
WHERE state_id = 41;
```

**Nega `/ 100000`?** Hisobot **ming so'm**da topshiriladi. 1 so'm = 100 tiyin, 1 ming so'm = 1000 so'm. Demak 1 ming so'm = 100 × 1000 = **100 000 tiyin**.

| Bazada (`sum_eqv`, tiyin) | So'm | Ming so'm (hisobotda) |
|---|---|---|
| 250 000 000 | 2 500 000 | **2 500** |
| 100 000 | 1 000 | **1** |

### 2. `raw.saldo` — qoldiqlar

Har qator = bitta hisobning ma'lum kundan boshlab qoldig'i. Muhim nuqta: qoldiq **har kuni yozilmaydi**, faqat o'zgargan kuni yoziladi. Shuning uchun "15-dekabrdagi qoldiq" = "15-dekabrgacha yoki shu kuni yozilgan eng oxirgi qator".

| Ustun | Ma'nosi |
|---|---|
| `acc` | Hisob raqami |
| `oper_day` | Shu qoldiq qaysi kundan amal qila boshlagan |
| `saldo_eqv` | Qoldiqning so'm ekvivalenti (tiyinda) |
| `next_date` | "Keyingi o'zgarish kuni". **Ishonchsiz**, ishlatmadik. Sababi [01-darsda](01-valyuta-riski.md#raw-saldo-qoldiq-qaysi-kungacha-amal-qiladi). |

> [!NOTE]
> Bu darslardagi SQL'da jadval va ustun nomlari ish kunidagi mantiqni saqlagan holda soddalashtirilgan. Hisobot jadvallari (`report.*`) va moslik jadvallari (`ref.*`) nomlari ham o'quv uchun tanlangan.

## Darslar tartibi

| № | Dars | Asosiy SQL g'oyalar |
|---|---|---|
| 1 | [6a. Valyuta riski (FX_risk)](01-valyuta-riski.md) | kalendar jadvali, `LEAD`, intervalli `JOIN`, `ABS` |
| 2 | [6b. Operatsion risk (Operation_risk)](02-operatsion-risk.md) | `CASE`, `GROUP BY` yil bo'yicha, 3 yillik o'rtacha, `LEAST`/`GREATEST`, pog'onali stavka |
| 3 | [Tekshiruv va topilgan xatolar](03-tekshiruv.md) | etalon bilan solishtirish, farqni bitta kungacha toraytirish |
| 4 | [Yakuniy SQL](04-yakuniy-sql.md) | `INSERT … SELECT … ORDER BY`, etalon ko'rinishidagi `SELECT` |
| 5 | [W_CRS055O, Income: ikki tuzatish](05-income-w-crs055o.md) | faqat mantiq: 4b/5b valyuta ustuni, 45994 ni suffiks bo'yicha bo'lish |

Barcha yakuniy SQL bitta faylda: [`queries.sql`](queries.sql).

📁 **Haqiqiy hujjat:** `cb_reports/01_6a_valyuta_riski/`, `cb_reports/02_6b_operatsion_risk/`, `cb_reports/04_3jadval_daromad/` (yopiq repo). Qolgan MB hisobotlari: [MB hisobotlari bo'limi](../mb-hisobotlari/README.md).
