# 13 — 23-jadval: xodimlar, filiallar, mijozlar, reyting

> ⏱️ O'qish: 45 daqiqa · 📊 Daraja: boshlang'ich-o'rta · 🧩 SQL: sanadagi holat, `COUNT(DISTINCT)`, tartibli `CASE`

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** bank haqida **pul bo'lmagan** ma'lumotlar: shtat va haqiqiy xodimlar soni, filial va kassalar soni, mijozlar soni turlari bo'yicha, bankning xalqaro reytingi.

**Qayerda ishlatiladi:** MB bankning kattaligini va tarmog'ini ko'radi. Masalan, bitta xodimga nechta mijoz to'g'ri keladi.

**Maqsadi:** oddiy "nechta?" degan savolga aniq qoidasi bor javob berish.

**Nega qiyin:** summani balans bilan tekshirish mumkin, sonni esa hech narsa bilan. "Mijozlarimiz nechta?" degan savolga uch bo'lim uch xil javob beradi va uchalasi ham haq, chunki har biri "mijoz" ni o'zicha tushunadi.

**Qaysi schotlardan:** asosan schot yo'q. Faqat ikki joyda schot yordam beradi:

| Nima | Manba |
|---|---|
| Xodimlar | kadrlar moduli: xodimlar va shtat birliklari |
| Filial, markaz, kassa | bo'linmalar ma'lumotnomasi, faollik uchun **101xx** kassa schoti |
| Mijozlar | mijozlar ma'lumotnomasi, faollik uchun **202, 204, 206, 226, 234** schotlari |
| Reyting | bank bazasida yo'q, sozlamalar jadvaliga kiritiladi |

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Shtat (reja)** | Bankda ko'zda tutilgan ish o'rinlari. | Sinfda 30 ta parta. |
| **Haqiqiy xodim** | Shu kuni ishlayotgan odamlar. | Partalarda o'tirgan 27 o'quvchi. |
| **Sanadagi holat** | "Hozir" emas, hisobot kunida qanday edi. | Eski surat: unda ketib qolgan sinfdosh ham bor. |
| **Faol mijoz** | Ro'yxatda bori emas, ochiq hisobi bori. | Kutubxona kartasi bor, lekin 5 yil kelmagan odam. |

---

## 1. Xodimlar: reja va haqiqat

**Haqiqiy son.** Hisobot kunida ishga kirgan va hali ketmagan odam:

```sql
SELECT s.report_date,
       COUNT(DISTINCT x.xodim_id) AS xodimlar
FROM sanalar s
JOIN xodimlar x
  ON x.kirgan_kun <= s.report_date
 AND (x.ketgan_kun IS NULL OR x.ketgan_kun > s.report_date)
GROUP BY s.report_date
ORDER BY s.report_date;
```

| Xodim | Kirgan | Ketgan | 31-oktabr | 30-noyabr |
|---|---|---|---|---|
| 1 | 2020 | — | ✓ | ✓ |
| 2 | 2023 | 15-noyabr | ✓ | — |
| 3 | 10-noyabr | — | — | ✓ |
| 4 | 2021 | 30-noyabr | ✓ | — |
| **Jami** | | | **3** | **2** |

4-xodim shu kuni ketgan. `>` yozilgani uchun u sanalmaydi, `>=` yozilsa sanaladi. Bitta belgi javobni o'zgartiradi, shuning uchun "ketgan kun oxirgi ish kunimi yoki ishlamagan birinchi kunmi?" deb kadrlar bo'limidan so'raladi.

**Reja.** Bitta shtat birligi yarim yoki ikki stavka bo'lishi mumkin. To'g'ri yo'l: birliklar sonini emas, **stavkalar yig'indisini** olish.

> [!TIP]
> **Tug'ruq ta'tilidagi xodim-chi?** U haqiqiy ro'yxatda bor, o'rniga vaqtincha odam olingan bo'lsa, bitta o'rinda ikki kishi turadi. Shuning uchun haqiqiy son rejadan katta chiqishi mumkin va bu xato emas.

**Tekshiruv.** Xodimlar sonini oylik ro'yxati bilan solishtiring. Farqning har bir kishisi izohlanishi kerak: tug'ruqdagi oylik olmaydi, oy o'rtasida ketgan esa oylik oladi, lekin ro'yxatda yo'q.

## 2. Filial, markaz, kassa

Bo'linmalar ma'lumotnomasida **kod turi** bor, hisobotdagi guruh shundan chiqadi: bosh ofis, filial, xizmat ko'rsatish markazi, kassa.

Tuzoq: yopilgan kassa ma'lumotnomada ko'pincha "faol" bo'lib qolaveradi, chunki uni o'chirish hech kimning esiga kelmaydi. Shuning uchun faollik belgidan emas, **harakatdan** aniqlanadi: oxirgi 12 oyda 101xx (kassadagi naqd pul) hisobida aylanma bo'lganmi?

```mermaid
flowchart TD
    A["Bo'linma"] --> B{"Bosh ofis yoki filial?"}
    B -->|"ha"| OK["sanaladi"]
    B -->|"yo'q"| C{"Oxirgi 12 oyda<br/>101xx da aylanma?"}
    C -->|"bor"| OK
    C -->|"yo'q"| X["sanalmaydi"]
```

Bu usul [8-darsdagi](08-xizmat-nuqtalari.md) bankomatlar uchun "faollik oynasi" bilan bir xil.

## 3. Mijozlar

"Mijoz" ta'rifi uch shartdan iborat:

1. mijoz kartochkasi hisobot sanasida faol;
2. kamida bitta **ochiq mijoz hisobi** bor (202, 204, 206, 226, 234);
3. uning filiali ham ochiq.

> [!WARNING]
> **Uchinchi shart esdan chiqadi.** Filial yopilganda mijozlari boshqa filialga ko'chiriladi, eski kartochkalar esa "faol" holatda qoladi. Bu shartsiz bitta odam ikki marta sanaladi. Bizda shu bitta shart jami sonni taxminan chorakka o'zgartirgan.

Keyin mijoz **bitta** guruhga qo'yiladi. Bu yerda ham tartib muhim, birinchi mos kelgan shart yutadi:

```sql
SELECT guruh, COUNT(*) AS soni
FROM (
    SELECT mijoz_id,
           CASE
               WHEN turi = 'JISMONIY'                    THEN '1. jismoniy shaxs'
               WHEN turi = 'YAKKA'                       THEN '2. yakka tadbirkor'
               WHEN faoliyat = 'FERMER'                  THEN '3. fermer xo''jaligi'
               WHEN mulk_shakli = 'DAVLAT'               THEN '4. davlat korxonasi'
               ELSE                                           '5. xususiy va boshqa'
           END AS guruh
    FROM faol_mijozlar
) x
GROUP BY guruh
ORDER BY guruh;
```

Guruhlar yig'indisi jami mijozga teng bo'lishi shart. Teng bo'lmasa, `JOIN` mijozni ko'paytirgan.

## 4. Reyting: bazada yo'q ma'lumot

Xalqaro agentlik bergan reyting (masalan, `BB-`) bank tizimida saqlanmaydi. Uni SQL ichiga yozib qo'yish oson, lekin reyting o'zgarganda hech kim SQL ni ochmaydi.

To'g'ri yo'l: sozlamalar jadvalida **amal qilish sanasi bilan** saqlash.

| kalit | qiymat | qaysi_kundan |
|---|---|---|
| BANK_REYTINGI | B+ | 2025-01-01 |
| BANK_REYTINGI | BB- | 2026-04-01 |

```sql
SELECT s.report_date, r.qiymat AS reyting
FROM sanalar s
JOIN (
    SELECT qiymat,
           qaysi_kundan,
           LEAD(qaysi_kundan) OVER (ORDER BY qaysi_kundan) AS keyingi
    FROM sozlamalar
    WHERE kalit = 'BANK_REYTINGI'
) r
  ON r.qaysi_kundan <= s.report_date
 AND (r.keyingi IS NULL OR r.keyingi > s.report_date)
ORDER BY s.report_date;
```

Reyting o'zgarsa, jadvalga bitta qator qo'shiladi. O'tgan oylar o'z qiymatida qoladi.

## 5. Eski oylar nega taxminiy

Kadrlar va mijozlar bazasi ko'pincha faqat **hozirgi** holatni saqlaydi. Yanvar uchun hisobotni dekabrda qursangiz:

- fevralda filialini almashtirgan odam yangi filialida ko'rinadi;
- martda yopilgan hisob yanvarda ochiq bo'lganini faqat yopilish sanasi bo'lsa bilasiz.

Demak o'tgan oylar **yaqin** chiqadi, aniq emas. Buni izohga yozish kerak. Kelajak uchun yechim oddiy: hisobot har kuni yuklansa, har kunning suratini o'zi saqlab boradi ([15-dars](15-kunlik-yuklash.md)).

## ❓ Tez-tez chiqadigan savollar

**Nega sonimiz oldingi hisobotdan 0,1% farq qiladi?** Ma'lumotlar jonli: hisobot kuni bilan so'rov kuni orasida kimdir kiritilgan yoki tuzatilgan. Avval foizga qarang, keyin bittalab qidirishga vaqt sarflang.

**Bir mijozning uchta hisobi bor, necha marta sanaladi?** Bir marta: `COUNT(DISTINCT mijoz_id)` yoki `EXISTS`.

**Yarim stavkali ikki kishi?** Haqiqiy sonda 2, rejada 1 stavka.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Avval ta'rif, keyin `COUNT` | "Mijoz" so'zi har kimga boshqa narsa |
| Faollik belgidan emas, harakatdan | yopilgan kassa bazada faol turadi |
| Yopilgan filial mijozlarini chiqarib tashlang | bir odam ikki marta sanalmasin |
| Bazada yo'q qiymat sozlamalarda, sanasi bilan | o'tmish buzilmaydi |
| Sonni boshqa manba bilan solishtiring | xodimlar ↔ oylik ro'yxati |

## ✍️ O'zingizni tekshiring

1. Shtat birligi 3 ta: stavkalari 1, 0,5 va 1. Birida ikki kishi o'tiribdi (biri tug'ruqda), qolganlarida bittadan. Reja va haqiqiy son?
2. Kassa ma'lumotnomada faol, 101xx dagi oxirgi aylanma 14 oy oldin. Sanaladimi?
3. Yuqoridagi jadval bo'yicha 31-mart 2026 da reyting qanday? 30-aprelda-chi?
4. Guruhlar yig'indisi 1 050, `COUNT(DISTINCT mijoz_id)` 1 000. Nima bo'lgan?

<details markdown="1">
<summary>Javoblar</summary>

1. Reja **2,5**; haqiqiy son **4**.
2. **Yo'q**: 12 oylik oynadan tashqarida.
3. 31-martda **B+**, 30-aprelda **BB-**.
4. 50 ta ortiqcha qator: `JOIN` ba'zi mijozlarni ko'paytirgan, ular ikki guruhga tushgan.

</details>

⬅️ [12 — Moliyaviy barqarorlik](12-barqarorlik-korsatkichlari.md) · ➡️ [14 — Muddatni manbadan olish](14-muddat-manbasi.md)
