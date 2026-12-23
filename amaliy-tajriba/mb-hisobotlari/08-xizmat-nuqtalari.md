# 08 — Xizmat nuqtalari va masofaviy kanallar

> ⏱️ O'qish: 45 daqiqa · 📊 Daraja: boshlang'ich-o'rta · 🧩 SQL: `UNION ALL`, prefiksli ID, `EXISTS` bilan faollik, zaxira qiymat (`COALESCE`)

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** MB ning hisobot platformasiga yuboriladigan ikki ma'lumotnoma:

- **masofaviy kanallar:** mijoz bankka uydan kiradigan yo'llar: mobil ilova, internet-banking, karta ilovalari;
- **statsionar nuqtalar:** jismoniy joylar: bankomatlar, infokiosklar, valyuta ayirboshlash shoxobchalari, kassalar.

**Qayerda ishlatiladi:** MB bank xizmatlari mamlakat bo'ylab qanday tarqalganini ko'radi: qaysi tumanda nechta ishlaydigan bankomat bor, qaysi kanal faol.

**Maqsadi:** har bir nuqtani **bitta** noyob ID, MB spravochnik kodi, holati va joylashuvi bilan berish.

**Qaysi schotlardan:** **hech qaysi schotdan.** Bu balans hisoboti emas, qurilmalar va kanallar ro'yxati. Manbalar:

| Nima | Qayerdan |
|---|---|
| bankomat, infokiosk | qurilmalar ro'yxati va to'lov tizimlarining terminal jadvallari |
| ayirboshlash shoxobchasi, kassa | filial va kassa ma'lumotnomasi |
| mobil ilova, internet-banking | foydalanuvchilar va sessiyalar jadvali |
| faollik | karta tranzaksiyalari (joriy + arxiv) |
| hudud kodi | MB hududlar spravochnigi |

Bu hisobotda summa yo'q. Qiyinchilik boshqa joyda: bir nechta manbani bitta ro'yxatga takrorlarsiz yig'ish va bo'sh maydonlarni halol to'ldirish.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Spravochnik** (ma'lumotnoma) | Ruxsat etilgan kodlar ro'yxati. Masalan, "nuqta turi" maydoniga faqat shu ro'yxatdagi kodlar yoziladi. | Pochta indekslari ro'yxati. |
| **Prefiks** | ID boshiga qo'yiladigan belgi; qaysi manbadan kelganini bildiradi. | Telefon raqamidagi operator kodi. |
| **Faollik oynasi** | "Oxirgi N kun ichida ishlaganmi?" degan savol uchun davr. | "Oxirgi 3 oyda kelgan mijoz — faol mijoz." |
| **Arxiv jadval** | Eski yozuvlar ko'chiriladigan jadval. Joriy jadvalda faqat yangi yozuvlar qoladi. | Tugagan daftarlar shkafga olib qo'yiladi. |
| **Geokoordinata** | Kenglik va uzunlik: xaritadagi aniq nuqta. | Telefondagi "joylashuvni yuborish". |
| **DQ** (data quality) | Ma'lumot sifatini tekshiradigan so'rovlar: takror bormi, majburiy maydon bo'shmi. | Imtihon varag'ini topshirishdan oldin tekshirish. |
| **Reyestr** | Biznes bo'limi yuritadigan rasmiy ro'yxat. | Maktabning o'quvchilar ro'yxati. |

---

## 1. Bir nechta manba, bitta ro'yxat

Bankomatlar bir joyda saqlanmaydi: bankning o'z qurilmalari bir tizimda, bir to'lov tizimi orqali ishlaydiganlari boshqasida, ikkinchi to'lov tiziminiki uchinchisida. Kioskalar, kassalar, ayirboshlash shoxobchalari yana alohida.

Har manbaning o'z ichki ID si bor va ular **to'qnashishi** mumkin: bir tizimda 105-raqamli bankomat, boshqasida ham 105-raqamli bankomat.

**Yechim: prefiks.** Har manbaga bitta raqam beriladi va ID boshiga qo'shiladi:

| Prefiks | Manba (misol) | Ichki ID | Yakuniy ID |
|---|---|---|---|
| 2 | to'lov tizimi A bankomati | 105 | **2**105 |
| 3 | to'lov tizimi B bankomati | 105 | **3**105 |
| 4 | bankning o'z bankomati | 105 | **4**105 |
| 13 | kassa | 7 | **13**7 |

```mermaid
flowchart LR
    A["Manba A<br/>(ID 105)"] -->|"prefiks 2"| U["UNION ALL"]
    B["Manba B<br/>(ID 105)"] -->|"prefiks 3"| U
    C["Kassalar<br/>(ID 7)"] -->|"prefiks 13"| U
    U --> R["Bitta ro'yxat,<br/>ID takrorlanmaydi"]
```

Prefiks ID dan **nuqta qayerdan kelganini** ham bildiradi: savol tug'ilsa, qaysi tizimga qarashni ID ning o'zi aytadi.

> [!WARNING]
> Prefikslar har xil uzunlikda bo'lsa (masalan "1" va "13"), ular ham to'qnashishi mumkin: "1" + "305" = 1305 va "13" + "05" = 1305. Prefikslarni tanlaganda shuni tekshiring yoki ichki ID ni belgilangan uzunlikka nol bilan to'ldiring ("1" + "0305" va "13" + "0005").

Ba'zi nuqta turlari MB spravochnikida alohida koddan **bitta umumiy kodga** birlashtiriladi (masalan, ayirboshlash, o'tkazish va kassa "boshqa nuqta" bo'lib chiqadi). Ichkarida ular alohida turadi, chiqishda xaritalanadi.

## 2. Faollik: tranzaksiyalar orqali

Ro'yxatda o'n yil oldin o'chirilgan bankomat ham turishi mumkin. Qaysi nuqta haqiqatan ishlayapti? Javob tranzaksiyalarda:

```mermaid
flowchart TD
    P[Nuqta] --> Q{"Oxirgi 90 kunda<br/>tranzaksiya bormi?"}
    Q -->|"yo'q"| X["Hisobotga chiqmaydi"]
    Q -->|"ha"| W{"Oxirgi 7 kunda<br/>tranzaksiya bormi?"}
    W -->|"ha"| A["Holat: ishlayapti"]
    W -->|"yo'q"| B["Holat: vaqtincha ishlamayapti"]
```

**Tuzoq: joriy va arxiv jadval.** Tranzaksiyalar jadvali faqat bugungi kunni saqlaydi, kechagisi kechasi arxivga ko'chadi. Faqat joriy jadvalga qarasangiz, deyarli hamma bankomat "90 kunda faol emas" bo'lib chiqadi. Ikkalasini birga o'qish kerak:

```sql
WITH tranz AS (
    SELECT nuqta_id, sana FROM tranzaksiya_joriy
    UNION ALL
    SELECT nuqta_id, sana FROM tranzaksiya_arxiv
    WHERE sana >= hisobot_sana - 90
)
SELECT n.id,
       CASE WHEN EXISTS (SELECT 1 FROM tranz t
                         WHERE t.nuqta_id = n.id
                           AND t.sana >= hisobot_sana - 7)
            THEN 'ISHLAYAPTI' ELSE 'TOXTAGAN' END AS holat
FROM nuqtalar n
WHERE EXISTS (SELECT 1 FROM tranz t WHERE t.nuqta_id = n.id);
```

Arxiv jadvali katta, shuning uchun sana filtri `UNION` dan **oldin**, arxiv tomonida.

## 3. Joylashuv: yo'q bo'lsa nima qilamiz?

Har nuqta uchun hudud (viloyat, tuman) va koordinata kerak. Manbalarda:

- ba'zi bankomatda aniq koordinata bor;
- ba'zisida faqat manzil matni ("Chilonzor tumani, ...");
- ba'zisida hech narsa.

Zinapoya:

```mermaid
flowchart LR
    A["Aniq koordinata"] -->|"yo'q"| B["Manzil matnidan<br/>hudud"]
    B -->|"yo'q"| C["Nuqta bog'langan<br/>filialning koordinatasi"]
```

`COALESCE(aniq, manzildan, filialdan)` — birinchi bo'sh bo'lmagan qiymat.

> [!IMPORTANT]
> Filial koordinatasi — **taxmin**. Hisobot o'tadi, lekin nuqta xaritada noto'g'ri joyda turadi. Shuning uchun qaysi nuqtalar taxminiy ekanini sanab, hujjatga yozib qo'ying. "Hammasi to'ldirilgan" degan natija "hammasi to'g'ri" degani emas.

## 4. DQ: topshirishdan oldin tekshirish

Asosiy so'rovdan keyin alohida tekshiruv so'rovlari ishga tushiriladi:

| Tekshiruv | Kutilgan natija |
|---|---|
| ID takrorlanishi | 0 qator |
| Majburiy maydon bo'sh | 0 qator |
| Spravochnikda yo'q kod | 0 qator |
| Tur bo'yicha soni | oldingi oy bilan taqqoslanadi; keskin sakrash bo'lsa tekshiriladi |

Masofaviy kanallar hisobotida majburiy maydoni bo'sh qator umuman chiqarilmaydi: platforma uni baribir rad etadi.

## 5. Ma'lumot bazada noto'g'ri bo'lsa

Bir to'lov tizimining bankomatlari uchun seriya raqamlarining katta qismi noto'g'ri formatda chiqdi. Model va limitlar ham to'liq emas edi. Bu SQL bilan tuzatib bo'lmaydi: to'g'ri qiymat bazada yo'q.

Qilingan ish:

1. Noto'g'ri qiymatlar soni va namunalari bilan qisqa hisobot.
2. Biznes bo'limiga **reyestr shabloni** (Excel: ID, seriya, model, koordinata, limitlar ustunlari) yuborildi.
3. Reyestr kelganda so'rov shu fayldan o'qiydi, bazadagi noto'g'ri qiymat ishlatilmaydi.

> [!TIP]
> **Saboq:** data engineer yo'q ma'lumotni "o'ylab topmaydi". Bo'shliqni o'lchaydi, kim to'ldirishi kerakligini aniqlaydi va unga to'ldirish uchun tayyor shablon beradi.

## ❓ Tez-tez chiqadigan savollar

**Bankomatdagi naqd pul 101xx schotida turadi-ku, nega schot yo'q?** To'g'ri, puli balansda bor. Lekin bu hisobot "qancha pul bor" emas, "qayerda qanday nuqta bor" deb so'raydi.

**Bitta bankomat ikki to'lov tizimida ishlasa-chi?** U ikki manbada ikki ID bilan turadi va ro'yxatga ikki marta tushishi mumkin. Prefiks ID takrorini yo'qotadi, lekin **qurilma** takrorini emas. Buni seriya raqami yoki bank reyestri bilan solishtirib topiladi.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Har manbaga prefiks | ID to'qnashmaydi, manba ID dan ko'rinadi |
| Faollik tranzaksiyadan | Ro'yxatda o'chirilgan qurilmalar ham turadi |
| Joriy + arxiv jadval birga | Joriy jadvalda faqat bugun bor |
| Joylashuv zinapoyasi + taxminiylar soni | Bo'sh qoldirmaymiz, lekin taxminni yashirmaymiz |
| DQ alohida so'rovlarda | Topshirishdan oldin takror va bo'shliq 0 |
| Bazada yo'q ma'lumot → reyestr shabloni | Uni biznes to'ldiradi |

## ✍️ O'zingizni tekshiring

1. Bankomat oxirgi marta 40 kun oldin ishlagan. Hisobotga chiqadimi? Holati qanday?
2. Faollikni faqat joriy tranzaksiya jadvalidan tekshirsangiz natija qanday chiqadi?
3. Prefikslar "1" va "12". Qanday to'qnashuv bo'lishi mumkin?

<details markdown="1">
<summary>Javoblar</summary>

1. Chiqadi (90 kun ichida). Holati: vaqtincha ishlamayapti (7 kunda tranzaksiya yo'q).
2. Deyarli hamma nuqta faolsiz chiqadi, chunki joriy jadvalda faqat bugungi kun bor.
3. "1" + "2345" = 12345 va "12" + "345" = 12345. ID ni belgilangan uzunlikka to'ldirish yoki prefikslarni bir xil uzunlikda tanlash kerak.

</details>

📁 **Haqiqiy hujjat:** `cb_reports/08_mob_stat_access/` (yopiq repo)

⬅️ [07a — Kredit sinfi](07a-kredit-sinfi.md) · ➡️ [09 — Bog'liq shaxslar](09-bogliq-shaxslar.md)
