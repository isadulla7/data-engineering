# 09 — Bank bilan bog'liq shaxslar

> ⏱️ O'qish: 45 daqiqa · 📊 Daraja: o'rta · 🧩 SQL: kalitlar zanjiri bilan moslashtirish, `ROW_NUMBER` bilan takrorni olib tashlash, to'liqlik hisobi

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** bank bilan bog'liq shaxslar ro'yxati: bank rahbarlari, ularning yaqin qarindoshlari, bank xodimlari, bankka ta'sir qila oladigan yoki bank ta'sir qiladigan yuridik shaxslar. Har bir shaxs uchun 19 ga yaqin maydon: identifikatorlar, bog'liqlik turi, bankdagi mijoz kodi.

**Qaysi schotlardan:** ro'yxatning o'zi schotdan **olinmaydi**. Manbalar: bog'liq shaxslar reyestri (rahbariyat, yuridik bo'lim), kadrlar tizimi, mijozlar bazasi, kartalar. Schotlar faqat keyingi qadamda kerak bo'ladi: mijoz kodi topilgach, shu kodning kreditlari (12xxx–15xxx), depozitlari (202xx–206xx) va kafolatlari (90993) hisob raqamining **10–17-belgisi** bo'yicha topiladi ([01-dars](01-schotlar-rejasi.md)).

**Qayerda ishlatiladi:** MB bog'liq shaxslarga berilgan kredit va boshqa bitimlarni alohida nazorat qiladi. Maqsad: rahbar o'z qarindoshiga imtiyozli kredit bermasligi.

**Maqsadi:** bank yuritadigan bog'liq shaxslar reyestrini bank mijozlari bazasi bilan **to'g'ri** bog'lash. Shunda keyin "bu shaxsning bankda qanday krediti bor" degan savolga javob olish mumkin.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Bog'liq shaxs** (related party) | Bank qaroriga ta'sir qila oladigan yoki bank ta'sirida bo'lgan shaxs. | Direktorning ukasi. |
| **Reyestr** | Bank yuritadigan bog'liq shaxslar ro'yxati. Ismlar bor, lekin bankdagi mijoz kodi doim emas. | Mehmonlar ro'yxati. |
| **Moslashtirish** (matching) | Ikki ro'yxatdagi bitta odamni topish. | Mehmonlar ro'yxatini telefon kontaktlari bilan solishtirish. |
| **Kalit** | Moslashtirishda solishtiriladigan maydon: pasport, shaxsiy raqam, soliq raqami, ism. | |
| **PINFL** | Jismoniy shaxsning shaxsiy identifikatsion raqami: umrbod o'zgarmaydi. | |
| **Soliq raqami** (INN) | Soliq to'lovchi raqami. | |
| **To'liqlik** | Har bir maydon necha foiz qatorda to'ldirilgan. | Anketaning nechta katagi bo'sh. |
| **Maskalash** | Shaxsiy ma'lumotni yashirish: `AB1234567` → `AB*****67`. | Chekdagi karta raqami. |

---

## 1. Muammo: reyestrda mijoz kodi yo'q

Reyestrni HR yoki yuridik bo'lim yuritadi. Unda "Aliyev Vali, direktorning ukasi, pasporti ..." bor, lekin bu odamning bankdagi mijoz kodi yo'q. MB esa ikkalasini ham so'raydi.

Bir odamni mijozlar bazasidan topishning bir necha yo'li bor, va ularning ishonchliligi har xil:

| Kalit | Ishonchlilik | Muammo |
|---|---|---|
| Pasport | yuqori | pasport almashtirilsa eski raqam qoladi |
| PINFL | juda yuqori | eski yozuvlarda bo'sh bo'lishi mumkin |
| Ism + tug'ilgan sana | o'rta | yozilish farqi ("Valijon" / "Vali"), adashlar |
| Soliq raqami | yuqori (yuridik shaxs uchun) | jismoniy shaxsda ko'pincha yo'q |
| HR dagi ism (xodimlar uchun) | past | faqat xodimlar, ism yozilishi har xil |

## 2. Yechim: kalitlar zanjiri

Kalitlar **ishonchlilik tartibida** sinab ko'riladi. Birinchi topilgan moslik olinadi, keyingi kalitlarga o'tilmaydi.

```mermaid
flowchart TD
    R["Reyestrdagi shaxs"] --> K1{"Pasport bo'yicha<br/>topildimi?"}
    K1 -->|"ha"| OK["Mijoz kodi topildi"]
    K1 -->|"yo'q"| K2{"PINFL bo'yicha?"}
    K2 -->|"ha"| OK
    K2 -->|"yo'q"| K3{"Ism + tug'ilgan sana?"}
    K3 -->|"ha"| OK
    K3 -->|"yo'q"| K4{"Soliq raqami?"}
    K4 -->|"ha"| OK
    K4 -->|"yo'q"| K5{"HR dagi ism?"}
    K5 -->|"ha"| OK
    K5 -->|"yo'q"| NO["Topilmadi:<br/>mijoz kodi bo'sh"]
```

SQL da bu `COALESCE` yoki har kalit uchun `LEFT JOIN` va natijada birinchi bo'sh bo'lmaganini olish:

```sql
SELECT r.shaxs_id,
       COALESCE(m1.mijoz_id, m2.mijoz_id, m3.mijoz_id, m4.mijoz_id) AS mijoz_id,
       CASE WHEN m1.mijoz_id IS NOT NULL THEN 'pasport'
            WHEN m2.mijoz_id IS NOT NULL THEN 'pinfl'
            WHEN m3.mijoz_id IS NOT NULL THEN 'ism_sana'
            WHEN m4.mijoz_id IS NOT NULL THEN 'inn'
       END AS qaysi_kalit
FROM reyestr r
LEFT JOIN mijoz m1 ON m1.pasport = r.pasport
LEFT JOIN mijoz m2 ON m2.pinfl   = r.pinfl
LEFT JOIN mijoz m3 ON m3.fio = r.fio AND m3.tugilgan = r.tugilgan
LEFT JOIN mijoz m4 ON m4.inn     = r.inn;
```

`qaysi_kalit` ustuni muhim: keyin "ism bo'yicha topilganlarni" alohida qo'lda tekshirish mumkin, chunki ular eng zaif moslik.

**Tuzoq: bitta `JOIN` ko'p qator berishi.** Agar mijozlar bazasida bitta pasport bilan ikki yozuv bo'lsa (masalan, eski va yangi profil), `LEFT JOIN` shaxsni ikki marta chiqaradi. Yechim: har kalit uchun avval mijozlar jadvalida bitta qatorga qisqartirish (`ROW_NUMBER() OVER (PARTITION BY pasport ORDER BY yangilangan DESC) = 1`), keyin `JOIN`.

## 3. To'liqlik so'rovi

Asosiy so'rov tayyor bo'lgach, ikkinchi so'rov **shaxs turi bo'yicha** har bir maydon necha qatorda to'ldirilganini sanaydi:

| Tur | Jami | Mijoz kodi | PINFL | Karta | Email |
|---|---|---|---|---|---|
| Qarindosh | 100 | 92 | 97 | 85 | 60 |
| Xodim | 20 | 20 | 20 | 19 | 20 |
| Yuridik shaxs | 10 | 10 | — | — | 8 |

(Sonlar o'ylab topilgan.)

Bu jadval darhol ko'rsatadi:

- qaysi **majburiy** maydon bo'sh (MB ma'lumot modelida qaysilari majburiyligi yozilgan);
- bo'shliq qaysi turda to'plangan, ya'ni kimdan ma'lumot so'rash kerak.

Masalan, xodimlarning bir qismi HR ma'lumoti bilan bog'lanmadi: HR tizimida ismlar boshqacha yozilgan. Bu SQL bilan emas, HR bo'limi bilan kalitni kelishib hal qilinadi.

## 4. Shaxsiy ma'lumotlar

Bu hisobotda pasport, PINFL, tug'ilgan sana bor. Ular:

- faqat **moslashtirish** uchun ishlatiladi;
- hujjatlar, chat, skrinshot va misollarga **maskalangan** holda tushadi;
- test va diagnostika so'rovlarining natijasi faylga saqlanmaydi.

> [!WARNING]
> Diagnostika paytida "bir misol ko'raylik" deb haqiqiy pasportni chatga yoki hujjatga qo'yish oson. Bu odat bo'lmasligi kerak: misol uchun maskalangan qiymat yoki o'ylab topilgan shaxs yetarli.

## ❓ Tez-tez chiqadigan savollar

**Mijoz kodi topilmasa, qatorni o'chirsak bo'ladimi?** Yo'q. Shaxs bog'liq, lekin bank mijozi emas bo'lishi mumkin. Qator qoladi, mijoz kodi bo'sh.

**Bir odam ham xodim, ham rahbarning qarindoshi bo'lsa?** Ikkala bog'liqlik ham haqiqiy. Model bitta qator so'rasa, qaysi tur ustun ekanini MB qoidasidan olinadi, o'zingiz tanlamaysiz.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Kalitlar ishonchlilik tartibida | Kuchli moslik zaifidan oldin |
| Birinchi topilgan moslik olinadi | Bitta shaxs bitta mijoz kodi |
| Qaysi kalit bilan topilgani saqlanadi | Zaif mosliklarni qo'lda tekshirish uchun |
| `JOIN` dan oldin bitta qatorga qisqartirish | Takror qatorlar bo'lmaydi |
| To'liqlik tur bo'yicha | Bo'shliq kimning ma'lumotida ekanini ko'rsatadi |
| Shaxsiy ma'lumot faqat moslashtirish uchun | Hujjatlarda maskalanadi |

## ✍️ O'zingizni tekshiring

1. Shaxs pasport bo'yicha ham, ism bo'yicha ham topildi, lekin ikki xil mijoz kodi chiqdi. Qaysi biri olinadi?
2. Natijada reyestrdagi 100 shaxs o'rniga 104 qator chiqdi. Nima sabab bo'lishi mumkin?
3. Nega `qaysi_kalit` ustunini saqlash foydali?

<details markdown="1">
<summary>Javoblar</summary>

1. Pasport bo'yicha topilgani: zanjirda u birinchi va ishonchliroq. Lekin bunday ziddiyat bor-yo'qligini alohida sanab ko'rish foydali.
2. Mijozlar bazasida bitta kalit bilan bir nechta yozuv bor va `JOIN` shaxsni ko'paytirgan. `JOIN` dan oldin bitta qatorga qisqartirish kerak.
3. Zaif kalit (ism) bilan topilganlarni ajratib, qo'lda tekshirish mumkin.

</details>

📁 **Haqiqiy hujjat:** `cb_reports/09_related_party/` (yopiq repo)

⬅️ [08 — Xizmat nuqtalari](08-xizmat-nuqtalari.md) · ➡️ [10 — Derivativlar](10-derivativlar.md)
