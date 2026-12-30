# 11 — Kredit modeli (CRED), 1-bosqich

> ⏱️ O'qish: 1,5 soat · 📊 Daraja: o'rta-yuqori · 🧩 SQL: qatlamli view'lar, sozlamalar jadvali, kod lug'ati, qoldiq va aylanma tengligi

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** MB hisobot platformasining kredit modeli. Bankning **har bir** krediti haqida batafsil ma'lumot: shartnoma, ariza, qarz oluvchi, garov, qaytarish grafigi, hisoblar aylanmasi, hodisalar (sud, hisobdan chiqarish). Jami 14 ta "sushchnost" (biznes ob'ekt), har biri alohida jadval.

**Qayerda ishlatiladi:** MB kredit portfelini umumiy summa bilan emas, **shartnoma darajasida** kuzatadi: kim, qancha, qanday stavkada, qanday garov bilan olgan va qanday qaytaryapti.

**Maqsadi (1-bosqich):** faqat bitta ish: MB modelidagi har bir maydonni bank tizimidan **to'g'ri o'qish**. Fayl yasash, platformaga yuklash va interfeys keyingi bosqichlarda.

**Qaysi schotlardan:** ko'p maydon schotdan emas, **kredit kartochkasidan** (shartnoma, ariza, garov, grafik). Faqat qoldiq va aylanma maydonlari schotlardan, har kreditga biriktirilgan hisoblar orqali:

| Nima | Schotlar |
|---|---|
| asosiy qarz | 123xx–156xx (masalan 12501, 14901, 15501) |
| muddati o'tgan qarz | shu guruhlarning xx05 schotlari |
| sud jarayonidagi | 157xx |
| zaxira | xx99 (masalan 14999) |
| hisoblangan foiz / muddati o'tgan foiz | 16305, 16307, 16309 / 16377, 16379 |
| ishlatilmagan limit | 91809 |

Kredit bilan hisob orasidagi bog'lanish hisob raqamidan taxmin qilinmaydi: bankda "kredit → hisoblar" jadvali bor, shundan olinadi.

**Holat:** 14 ta view yozilgan, hali bankning haqiqiy bazasida kompilyatsiya qilinmagan.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Sushchnost** (entity) | Model ichidagi bitta biznes ob'ekt turi: "shartnoma", "garov", "mijoz". Har biri o'z jadvali. | Kartotekadagi alohida yashiklar. |
| **View** | Saqlangan `SELECT`. Ma'lumot saqlamaydi, har chaqirilganda qayta hisoblaydi. | Tayyor qidiruv filtri. |
| **Qatlamli view** | View boshqa view ustiga qurilgan. | Lego: kichik bloklardan katta blok. |
| **Sozlamalar jadvali** | Bankka xos qiymatlar (bank kodi, hisob turlari) bitta jadvalda. | Telefon sozlamalari menyusi. |
| **Kod lug'ati** (code map) | Bank ichki kodi → MB kodi tarjimasi. | Ikki tilli lug'at. |
| **Aylanma tengligi** | Davr oxiridagi qoldiq = boshidagi qoldiq + kirim − chiqim. | Hamyon: ertalab 100, 50 tushdi, 30 sarfladingiz, kechqurun 120. |
| **Kartochka maydoni** | Kreditning joriy holatini saqlaydigan maydon (stavka, holat). Tarixi saqlanmaydi. | Pasportdagi hozirgi manzil: eskisi yozilmagan. |

---

## 1. Tuzilish: qatlamlar

14 ta sushchnost bir-biridan mustaqil emas: hammasi "hisobotga qaysi kreditlar kiradi" degan bitta ro'yxatga va "hisobot sanasi" degan bitta parametrga tayanadi. Shuning uchun view'lar qatlamlarga bo'lindi:

```mermaid
flowchart TD
    subgraph L0["0-qatlam: sozlash"]
        S["Sozlamalar jadvali"]
        M["Kod lug'ati"]
        D["Hisobot sanasi<br/>(paket funksiyasi)"]
    end
    subgraph L1["1-qatlam: asos"]
        P["Parametrlar view<br/>(bitta qator)"]
        L["Hisobotga kiradigan<br/>kreditlar"]
        B["Qoldiq va aylanma"]
    end
    subgraph L2["2-qatlam: 14 ta sushchnost"]
        V1["Shartnomalar"]
        V2["Arizalar"]
        V3["Garovlar"]
        V4["Grafik"]
        V5["... yana 10 ta"]
    end
    subgraph L3["3-qatlam: mijozlar"]
        C["Barcha mijozlar<br/>(qarz oluvchi, hamkor qarzdor,<br/>garovchi, ta'sischi)"]
    end
    S --> P
    D --> P
    P --> L
    L --> B
    L --> V1
    L --> V2
    L --> V3
    L --> V4
    L --> V5
    B --> V1
    M --> V1
    M --> V3
    V1 --> C
    V3 --> C
```

Foydasi: "hisobotga qaysi kreditlar kiradi" qoidasi **bitta** joyda. U o'zgarsa, 14 ta view hammasi avtomatik yangi ro'yxat bilan ishlaydi.

## 2. Sozlamalar jadvali: bir bankdan ikkinchisiga ko'chirish

Kod bir nechta bankda ishlatilishi mumkin. Har bankda farq qiladigan narsalar:

- MB bergan bank kodi;
- qaysi hisob turi chegirma, jarima, hisobdan chiqarish uchun ishlatiladi;
- qoldiq ishorasi (ba'zi bazalarda passiv qoldiq musbat, ba'zilarida manfiy);
- garov reyestridagi element kodlari.

Bular SQL ichiga yozilmaydi. **Sozlamalar jadvali** (kalit → qiymat) bor, view'lar undan o'qiydi. Yangi bankda faqat shu jadval to'ldiriladi.

## 3. Kod lug'ati: "bilmayman" bo'sh qaytadi

Bank tizimida valyuta, kredit turi, garov turi, mijoz turi o'z kodlari bilan saqlanadi. MB esa o'z spravochnik kodlarini so'raydi. Tarjima uchun bitta **kod lug'ati** jadvali: (lug'at nomi, bank kodi, MB kodi). 16 ta lug'at shu bitta jadvalda.

Muhim qaror: lug'atda topilmagan kod **bo'sh** (NULL) qaytadi, "boshqa" yoki birinchi kod emas.

| Variant | Natija |
|---|---|
| Topilmasa NULL | tekshiruv so'rovi "tarjimasiz kodlar" ro'yxatini chiqaradi, lug'at to'ldiriladi |
| Topilmasa "boshqa" | hisobot o'tadi, lekin noto'g'ri; hech kim sezmaydi |

Bu [5-darsdagi](05-likvidlik.md) "ma'lumot yo'q ni 0 bilan yashirmang" saboqining o'zi.

## 4. Hisobot sanasi: zaxira zanjiri

Hisobot sanasi qayerdan olinadi?

```mermaid
flowchart LR
    A["Sessiyada qo'lda<br/>berilgan sana"] -->|"yo'q"| B["Sozlamalardagi<br/>sana"]
    B -->|"yo'q"| C["Oxirgi yopilgan<br/>bank kuni"]
```

Bitta parametrlar view'i shu zanjirni hal qiladi va bitta qator qaytaradi. Qolgan hamma view'lar sanani faqat shu yerdan oladi. Shunda "bitta view bir sanada, ikkinchisi boshqa sanada hisoblandi" degan xato bo'lmaydi.

## 5. Qoldiq va aylanma: tenglik doim bajarilishi kerak

Kredit hisoblari uchun davr boshi qoldig'i, debet aylanmasi, kredit aylanmasi va davr oxiri qoldig'i so'raladi.

- **Qoldiq** qoldiqlar jadvalidan, w_crs055C darsidagi kabi **amal qilish oralig'i** bilan: yozuv bir kundan keyingi o'zgarishgacha amal qiladi.
- **Aylanma** provodkalardan, so'm ekvivalentida.

Valyutali hisobda muammo chiqadi: qoldiq har kuni **yangi kursda** qayta baholanadi, provodka esa o'z kunidagi kursda. Natijada:

| | So'mda |
|---|---|
| Boshi qoldiq | 1 000 |
| + Debet aylanma | 200 |
| − Kredit aylanma | 100 |
| = Hisoblangan oxiri | **1 100** |
| Haqiqiy oxiri qoldiq (yangi kursda) | **1 130** |

(Sonlar o'ylab topilgan.) 30 farq — qayta baholash. MB esa `oxiri = boshi + debet − kredit` tengligini tekshiradi va mos kelmasa qatorni rad etadi.

**Yechim:** qayta baholash farqi hisoblanadi va kerakli tomonga (o'sish bo'lsa debetga, kamayish bo'lsa kreditga) qo'shiladi. Shunda tenglik doim bajariladi va qoldiqlar haqiqiy bo'lib qoladi.

## 6. Bitta mijoz kaliti hamma joyda

14 ta sushchnostning ko'pida mijoz bor: qarz oluvchi, hamkor qarzdor, garovchi, ta'sischi. MB ularni ID bo'yicha **mijozlar** sushchnostiga ulaydi.

Dastlabki maydonlar xaritasida ba'zi joylarda mijozning bir turdagi identifikatori, boshqa joylarda boshqa turdagisi yozilgan edi. Bu shunday bo'lib qolsa, bog'lanish tekshiruvi buziladi: shartnomadagi ID mijozlar ro'yxatida topilmaydi. Hamma joy bitta kalitga keltirildi.

Oxirgi qatlam "barcha mijozlar" view'i esa boshqa sushchnostlarda **uchragan** har bir mijozni yig'adi. Shunda mijozlar ro'yxati va unga havola qilgan joylar doim bir-biriga mos.

## 7. Kartochka maydonlari: faqat bugungi holat

Kreditning stavkasi, holati, segmenti kabi maydonlar bazada faqat **joriy** qiymat sifatida saqlanadi. Tarixi yo'q. Bu nimani anglatadi?

| Maydon turi | O'tgan sana uchun |
|---|---|
| Qoldiq, aylanma | to'g'ri (tarix bor) |
| Kartochka maydonlari | **bugungi** qiymat chiqadi, o'tgan sanadagisi emas |

Xulosa: view'larni **har kuni, o'tgan kun uchun** ishga tushirish kerak. Bir oy oldingi sana uchun qayta hisoblasangiz, qoldiqlar to'g'ri, lekin stavka va holat bugungi bo'ladi. Bu hujjatda aniq yozib qo'yildi.

## 8. Tekshiruv skripti: 8 blok

View'lar tayyor bo'lgach, bitta tekshiruv skripti ketma-ket ishga tushiriladi:

| Blok | Nimani tekshiradi | Kutilgan |
|---|---|---|
| 1 | View'larda ishlatilgan har bir ustun bazada bormi | bo'sh natija |
| 2 | Kalitlar takrorlanmaydimi | 0 |
| 3 | Har view'da qatorlar soni va bo'sh maydonlar foizi | ko'rib chiqiladi |
| 4 | Lug'atda tarjimasi yo'q kodlar | lug'at to'ldiriladi |
| 5 | Takrorlar | 0 |
| 6 | Bog'lanishlar: har havola mijozlar ro'yxatida bormi | 0 xato |
| 7 | Formulalar: aylanma tengligi, qoldiq ishorasi | 0 xato |
| 8 | 3-4 ta kreditni tizim ekrani bilan qo'lda solishtirish | mos |

1-blok birinchi, chunki ustun nomi xato bo'lsa view umuman kompilyatsiya bo'lmaydi. Kod bank bazasini ko'rmasdan yozilgan, shuning uchun bu tekshiruv majburiy.

> [!TIP]
> **Saboq:** katta modelni bazaga to'g'ridan-to'g'ri kirish imkoni yo'q holda yozsangiz, birinchi navbatda "mening taxminlarim bazaga mos keladimi" degan tekshiruvni yozing. Qolgan hamma tekshiruv shundan keyin ma'noga ega.

## ❓ Tez-tez chiqadigan savollar

**17-jadval ham kreditlarni ko'rsatadi, farqi nima?** 17 da "aholi kreditlari, 1 yilgacha: jami shuncha", bu yerda har shartnoma alohida qator. Ikkalasining jami summasi mos kelishi kerak: bu yaxshi tekshiruv.

**Bu ma'lumot 6-jadvalga ham kerakmi?** Ha. Garov, sifat sinfi va zaxira [RWA hisobida](07-rwa.md) risk foizini belgilaydi.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Qatlamli view'lar | "Qaysi kreditlar kiradi" bitta joyda |
| Bankka xos qiymatlar sozlamalar jadvalida | Boshqa bankka faqat jadval to'ldirib ko'chadi |
| Lug'atda yo'q kod → NULL | Tekshiruv uni ko'rsatadi, "boshqa" yashiradi |
| Hisobot sanasi bitta view'dan | Hamma view bitta sanada |
| Qayta baholash farqi aylanmaga qo'shiladi | `oxiri = boshi + debet − kredit` doim bajariladi |
| Bitta mijoz kaliti hamma joyda | Bog'lanish tekshiruvi buzilmaydi |
| Kartochka maydonlari faqat joriy | Har kuni o'tgan kun uchun ishga tushiriladi |
| Avval ustunlar mavjudligi tekshiriladi | Qolgan tekshiruvlar shundan keyin |

## ✍️ O'zingizni tekshiring

1. Valyutali hisob: boshi 500, debet 100, kredit 50, haqiqiy oxiri 580 (so'mda). Qayta baholash farqi qancha va qaysi tomonga qo'shiladi?
2. Kod lug'atida yangi kredit turi yo'q. NULL va "boshqa" qaytarishning farqi nima?
3. Uch oy oldingi sana uchun view'ni ishga tushirdingiz. Qaysi maydonlarga ishonsa bo'ladi?

<details markdown="1">
<summary>Javoblar</summary>

1. Hisoblangan oxiri 550, haqiqiy 580, farq **+30**: o'sish, debet tomoniga. Debet 130 bo'ladi: 500 + 130 − 50 = 580.
2. NULL: tekshiruvning 4-bloki uni ko'rsatadi va lug'at to'ldiriladi. "Boshqa": hisobot jim noto'g'ri o'tadi.
3. Qoldiq va aylanmalarga. Kartochka maydonlari (stavka, holat va h.k.) bugungi qiymatni ko'rsatadi.

</details>

📁 **Haqiqiy hujjat:** `cb_reports/11_cred_1bosqich/` (yopiq repo)

⬅️ [10 — Derivativlar](10-derivativlar.md) · ➡️ [12 — Moliyaviy barqarorlik ko'rsatkichlari](12-barqarorlik-korsatkichlari.md)
