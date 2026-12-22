# 01 — Schotlar rejasi: har bir hisobot qaysi schotlardan olinadi

> ⏱️ O'qish: 1 soat · 📊 Daraja: boshlang'ich · 🧩 Mavzu: 20 xonali hisob raqami, 5 xonali balans schoti, ishora, tiyin, balans (1-jadval)

> [!TIP]
> **Shu darsdan boshlang.** Keyingi darslarda "105xx", "227-guruh", "9xxxx" kabi kodlar ko'p uchraydi. Bu sahifa ularning lug'ati. Hammasini yodlash shart emas: kerak bo'lganda shu yerga qaytib, 5-bo'limdagi jadvaldan topasiz.

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** bankdagi har bir so'm qandaydir **schot**da (balans hisobvarag'ida) turadi. Schot raqamining boshidagi 5 raqam "bu qanday pul" degan savolga javob beradi: kassadagi naqdmi, berilgan kreditmi, aholi omonatimi, foiz daromadimi.

**Qayerda ishlatiladi:** Markaziy bank (MB) yo'riqnomasi hisobotning deyarli har bir qatorini schotlar orqali ta'riflaydi. Masalan: "1-qator. Kassadagi naqd pul: 10100 balans hisobvarag'i".

**Maqsadi:** hisobot qatorini ko'rganda ikki savolga o'zingiz javob topish:

1. Bu son **qaysi schotlardan** yig'iladi?
2. Bazadagi qoldiqni hisobotdagi songa **qanday aylantiraman** (ishora, birlik, valyuta)?

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Balans schoti** (5 xonali kod) | Pulning turini bildiradigan kod. | Do'kondagi bo'lim: "non", "sut", "go'sht". |
| **Hisob raqami** (20 xonali) | Aniq bitta mijozning aniq bitta hisobi. Uning ichida balans schoti ham bor. | Bo'limdagi aniq bitta mahsulotning shtrix-kodi. |
| **Schotlar rejasi** | Barcha 5 xonali kodlar va ularning ma'nosi ro'yxati. | Do'kon katalogi. |
| **Guruh** | "105xx" yoki "10500" deb yozilsa, 105 bilan boshlanadigan **hamma** schot. | "Sut mahsulotlari" bo'limining hammasi. |
| **Aktiv** | Bankning puli hozir qayerda turibdi: kassada, kreditda, binoda. | Pulingiz uyda, mashinada va do'stingizga bergan qarzda. |
| **Majburiyat** (passiv) | Bank boshqalarga qaytarishi kerak bo'lgan pul. | Sizning qarzlaringiz. |
| **Kapital** | Bankning o'z puli. | Qarzlardan keyin o'zingizniki bo'lib qolgani. |
| **Balansdan tashqari** | Hali pul ko'chmagan va'da yoki nazorat yozuvi: berilgan kafolat, ochilgan limit. | Do'stingizga "kerak bo'lsa beraman" deb va'da berdingiz. |
| **Kontr-schot** | Boshqa schotning qoldig'ini **kamaytiradigan** schot: zaxira, eskirish. Ko'pincha 99 yoki 95 bilan tugaydi. | "100 so'm qarz berdim, lekin 20 so'mi qaytmasa kerak". |

---

## 1. Hisob raqami ichida nima bor

O'ylab topilgan raqam: `20206000900012345001`

| Belgilar | Qiymat | Ma'nosi | Hisobotda nimaga kerak |
|---|---|---|---|
| 1–5 | `20206` | **balans schoti**: jismoniy shaxsning talab qilib olinguncha depoziti | qatorni topish |
| 6–8 | `000` | **valyuta**: `000` = so'm, `840` = AQSh dollari, `978` = yevro | milliy yoki xorijiy ustun |
| 9 | `9` | nazorat raqami (raqam xato terilmaganini tekshiradi) | ishlatilmaydi |
| 10–17 | `00012345` | **mijoz kodi** | bir mijozning barcha pullarini yig'ish, bankni reytingi bilan bog'lash |
| 18–20 | `001` | shu mijozdagi tartib raqami (**suffiks**) | ba'zan bitta schotni bo'lish uchun (2-darsda 45994) |

> [!IMPORTANT]
> **Valyuta kodi `000` ekaniga e'tibor bering.** Xalqaro standartda so'm 860, lekin 20 xonali hisob ichida milliy valyuta `000` bilan yoziladi. `= '860'` deb filtr qo'ysangiz, milliy valyuta bo'yicha hech narsa chiqmaydi.

> [!NOTE]
> Ba'zi jadvallarda hisob raqamining oldiga filial kodi va boshqa belgilar qo'shib yoziladi, uzunligi 20 dan oshadi. Shunda o'ngdan 20 belgisi olinadi: `RIGHT(hisob, 20)`. [w_crs055C darslaridagi](../w-crs055c/README.md) `SUBSTR(acc, 8, 5)` ham xuddi shuning uchun: u yerda balans schoti 8-belgidan boshlanadi.

## 2. Birinchi raqam: sinf

| Birinchi raqam | Sinf | Nima | Qaysi hisobotlar |
|---|---|---|---|
| **1** | Aktivlar | pul qayerda turibdi | 1, 17, 16.2, 16.3, 16.5, 6, 6г, 6д |
| **2** | Majburiyatlar | kimga qarzdormiz | 1, 18, 16.4, 16.6 |
| **3** | Kapital | bankning o'z puli | 1, 5, 16.6 |
| **4** | Daromadlar | yil boshidan topilgan | 3, 4, 6б, W_CRS055O |
| **5** | Xarajatlar | yil boshidan sarflangan | 3, 4, 6б, W_CRS055O |
| **9** | Balansdan tashqari | va'dalar, kafolatlar, derivativlar | 6а, 6, 16.4, 16.5, derivativlar |

```mermaid
flowchart LR
    A["1-sinf<br/>AKTIVLAR<br/>pul qayerda"] ---|"doim teng"| B["2-sinf MAJBURIYATLAR<br/>+ 3-sinf KAPITAL<br/>+ yil ichidagi foyda (4 − 5)"]
```

Bu **balans tengligi**: bankning har bir so'mi qayerdandir kelgan (o'ng tomon) va qayerdadir turibdi (chap tomon). Hisobotni tekshirishning eng birinchi usuli ham shu.

**Nega 4 va 5-sinf ham qo'shiladi?** Yil davomida foyda hali kapital schotiga (31206) o'tkazilmagan bo'ladi, u daromad va xarajat schotlarida yig'ilib turadi. Shuning uchun yil o'rtasida "kapital" deganda **3 + 4 + 5-sinf** yig'iladi. 16.6-jadvalda aynan shunday qilinadi.

## 3. Bazadagi qoldiqdan hisobotdagi songa

Kunlik qoldiqlar jadvalida har hisob, har kun uchun bitta son bor. Uni hisobotga qo'yishdan oldin uchta amal bajariladi.

### 3.1. Birlik: tiyin → ming so'm

1 ming so'm = 1 000 so'm = 100 000 tiyin. Demak **÷ 100 000**.

### 3.2. Ishora

Buxgalteriyada aktivlar debetda, majburiyatlar kreditda o'sadi. Bazada bitta ustun bo'lgani uchun debet qoldiq **manfiy**, kredit qoldiq **musbat** saqlanadi.

| Sinf | Bazada | Hisobotda kerak | Amal |
|---|---|---|---|
| 1 aktiv | −500 | 500 | `−qoldiq` |
| 1 aktivning zaxirasi (xx99) | +20 | −20 | `−qoldiq` (o'zi ayriladi) |
| 2 majburiyat, 3 kapital | +300 | 300 | `qoldiq` |
| 4 daromad | +70 | 70 | `qoldiq` |
| 5 xarajat | −50 | 50 | `−qoldiq` |
| 9 balansdan tashqari | ± | musbat | `ABS(qoldiq)` |

> [!WARNING]
> **Aktivlarga `ABS` qo'llamang.** Kredit −500, zaxirasi +20. To'g'ri sof kredit: 500 − 20 = **480**. `ABS` bilan 500 + 20 = **520** chiqadi: zaxira kreditni kamaytirish o'rniga ko'paytirib yubordi. `−qoldiq` esa zaxirani o'zi ayirib beradi. `ABS` faqat 9-sinf uchun, chunki u yerda ishora schot turiga qarab har xil.

### 3.3. Valyuta ustuni

Xorijiy valyutadagi hisoblarning qoldig'i ham bazada **so'm ekvivalentida** bor (shu kun kursida). Hisobotdagi uch ustun:

- **jami** = hamma hisoblar;
- **xorijiy** = hisobning 6–8-belgisi `000` **emas**;
- **milliy** = 6–8-belgisi `000`.

### Hammasi bitta so'rovda

```sql
SELECT
    LEFT(hisob, 5)                                                       AS schot,
    ROUND(SUM(-qoldiq) / 100000)                                         AS jami_ming_som,
    ROUND(SUM(CASE WHEN SUBSTR(hisob, 6, 3) <> '000' THEN -qoldiq ELSE 0 END) / 100000) AS xorijiy
FROM kunlik_qoldiq
WHERE sana = DATE '2026-01-31'
  AND LEFT(hisob, 1) = '1'          -- faqat aktivlar, shuning uchun "minus qoldiq"
GROUP BY LEFT(hisob, 5)
ORDER BY schot;
```

## 4. Schot kodini o'qish: takrorlanadigan naqshlar

| Naqsh | Ma'nosi | Misol |
|---|---|---|
| oxiri **99** | zaxira (ko'rilishi mumkin bo'lgan zarar) | 12599: aholiga qisqa muddatli kreditlar zaxirasi |
| oxiri **05** (kreditlarda) | muddati o'tgan qism | 12505 |
| **91 / 93 / 95** (qog'ozlarda) | diskont / mukofot / haqqoniy qiymat o'zgarishi | 10791, 10793, 10795 |
| oxiri **06, 08, 10, 12, 14, 16, 18** (depozitlarda) | pul **kimniki** | quyidagi jadval |

Depozit schotlarida oxirgi ikki raqam **egani** bildiradi va bu hamma guruhda bir xil takrorlanadi:

| Oxiri | Egasi | Talab qilib olinguncha (202) | Jamg'arma (204) | Muddatli (206) |
|---|---|---|---|---|
| 02, 03, 04 | hukumat, byudjet | 20202–20204 | 20402–20404 | 20602–20605 |
| **06** | jismoniy shaxslar | 20206 | 20406 | 20606 |
| **08** | xususiy korxonalar | 20208 | 20408 | 20608 |
| **10** | davlat korxonalari | 20210 | 20410 | 20610 |
| **12** | nodavlat notijorat tashkilotlar | 20212 | 20412 | 20612 |
| **14** | chet el investitsiyali korxonalar | 20214 | 20414 | 20614 |
| **16** | bank bo'lmagan moliya muassasalari | 20216 | 20416 | 20616 |
| **18** | yakka tartibdagi tadbirkorlar | 20218 | 20418 | 20618 |
| 96 | boshqalar | 20296 | 20496 | 20696 |

Foiz xarajatida ham shu mantiq: aholining talab qilib olinguncha depoziti 202**06**, unga to'langan foiz 501**06**; korxonaning muddatli depoziti 206**08**, foizi 506**08**.

## 5. Katta ma'lumotnoma: schot guruhi → qaysi hisobotlar

**O'qish tartibi:** chapdan schotni topasiz, o'ngda u kiradigan hisobot va qator raqami turadi. "Zaxira" ustuni shu guruhni kamaytiradigan schot.

### Aktivlar (1-sinf)

| Schot | Nima | Zaxira / tuzatish | 1-jadval | 17-jadval | 6-jadval (RWA) |
|---|---|---|---|---|---|
| 101xx | kassadagi naqd pul (10109 yo'ldagi pul) | — | 1 | 1 | 1 (10109 → 2) |
| 103xx | Markaziy bankdagi pul; **10309** majburiy zaxira | — | 2 | 2 (10309 → 2.1) | 3 |
| 105xx | boshqa banklardagi pul: **10501** vakillik (nostro), **10521** overnayt, **10531, 10541** muddatli | 10599 | 3 | 3 | 4 |
| 107xx | savdo portfelidagi qimmatli qog'ozlar | 10791, 10793, 10795, 10799 | 4 | 4.1–4.9 | 5 |
| 108xx | sotish uchun mavjud (hali sotishga shoshilmaydigan) qimmatli qog'ozlar | 10889–10899 | 4 | 4.1–4.9 | 5, 10–11 |
| 109xx | qimmatbaho metall, tosh, tanga | 10999 | 5 | 5 | 1 |
| 111xx | faktoring | 11199 | 8 | 7 | 12 |
| 115xx, 117xx | akkreditiv va akseptlar bo'yicha mijoz majburiyati | 11599 | 9 | 10 | 15 |
| 118xx | REPO bo'yicha sotib olingan qog'ozlar | 11899 | 7 | 4.10–4.13 | 5е |
| 119xx | Markaziy bankka berilgan kredit | — | 8 | 6.1 | 12.1а |
| 121xx, 145xx | banklarga kredit | 12199, 14599 | 8 | 6.9 | **4** |
| 123xx–144xx, 147xx–156xx | mijozlarga kredit va lizing | xx99 | 8 | 6.2–6.8, 7, 8 | 12 |
| 157xx | sud jarayonidagi kreditlar | 15799 | 8 | 9 | 12 (muammoli) |
| 158xx | qaram va shu'ba jamiyatlarga ulush | 15899 | 6 | 4.14 | 9–11 |
| 159xx | so'ndirishgacha saqlanadigan qarz qog'ozlari | 15989–15999 | 6 | 4.1–4.9 | 5 |
| 163xx | hisoblangan **foizlar** (16301 MB, 16303 banklar, 16309 kreditlar ...) | 16398, 16399 | 11.1 | 11.1–11.5 | 18 |
| 164xx | hisoblangan foizsiz daromad | 16498, 16499 | 11.2 | 12 | 18 |
| 165xx | asosiy vositalar (bino, texnika), eskirishi ayirilgan | guruh ichida | 10 | 15 | 13а |
| 166xx | nomoddiy aktivlar (dastur, litsenziya) | guruh ichida | 10 | 17 | 14 |
| 167xx | undirilgan garov va boshqa mulk | 16713, 16799 | 12 | 16 | 13б–13г |
| 168xx | muddati uzaytirilgan debitor qarzdorlik | 16899 | 14 | 18 | 18 |
| 169xx | derivativ revalvatsiyasidan foyda | — | 14 | 14 | 18 |
| 173xx, 174xx | tranzit schotlar | — | 14 | 13 | 18 |
| 177xx | **standart** aktivlar zaxirasi (17701, 17703, 17705) | o'zi zaxira | 13 | 20 | 17 |
| 199xx | boshqa aktivlar; **19995** muammoli | 19999 va boshqalar | 14 | 21, 19 | 18 (19995 → 16) |
| 161xx, 175xx | bosh ofis–filial, hukumat hisoblari | — | **kirmaydi** | kirmaydi | kirmaydi |
| 171xx | valyuta pozitsiyasi (17101) | — | 14.3, nol bo'lishi kerak | — | kirmaydi (**6а** da ishlatiladi) |

### Majburiyatlar (2-sinf)

| Schot | Nima | 1-jadval | 18-jadval | 16.4 chiqim |
|---|---|---|---|---|
| 202xx | talab qilib olinguncha depozitlar | 16 | 1.1 | 1–33 (egasiga qarab) |
| 226xx (22628 siz) | karta, mobil hamyon, akkreditiv va boshqa mijoz pullari | 16 | 1.1, 22602 → 1.2.2.13 | egasiga qarab |
| 204xx, 206xx | jamg'arma va muddatli depozitlar | 17 | 1.2 | 2–32 |
| 22628, 23604, 23606 | jismoniy shaxs sertifikatlari va boshqa muddatli | 17 | 1.2.1.4, 1.2.1.3 yoki 12 | 6, 7 |
| 208xx | Markaziy bankka qarz | 18 | 2 | 34 |
| 210xx | boshqa banklarning bizdagi puli | 19 | 3 | 35 |
| 214xx | to'lanmagan akseptlar | 28 | 6 | 43 |
| 216xx, 220xx, 221xx | **olingan** kreditlar va lizing | 21 | 4 | 34–37 |
| 223xx | REPO bo'yicha **sotilgan** qog'ozlar | 20 | 5 | 38–42 |
| 224xx | to'lanadigan foizlar | 24 | 7 | 44 |
| 225xx | soliqlar | 25 | 8 | 45 |
| 228xx | muddati uzaytirilgan daromad, derivativ zarari | 28 | 9 | 46 |
| 231xx | bank kartalariga o'tkaziladigan tranzit pul | 28 | 10 | 47 |
| 232xx, 22642 | kliring, operatsion depozitlar | 26 | 11 | 18 |
| 236xx (604/606 siz) | bank chiqargan obligatsiyalar | 22 | 12 | 48 |
| 237xx | subordinar qarz | 23 | 13 | 49 |
| 298xx | boshqa majburiyatlar (29807 zaxira, 29830 alohida) | 27, 28 | 14, 15 | 51, 52 |
| 222xx | bosh ofis–filial | **kirmaydi** | kirmaydi | — |

### Kapital (3-sinf)

| Schot | Nima | 1-jadval | Boshqa hisobotlar |
|---|---|---|---|
| 30312, 30318 (30306, 30324 ayirib) | oddiy aksiyalar | 30.1 | 5-jadval 1.1; 16.6 1-qator |
| 30309, 30315 (30303, 30321 ayirib) | imtiyozli aksiyalar | 30.2 | 5-jadval 2.1 |
| 306xx | qo'shilgan kapital (emissiya daromadi) | 31 | 5-jadval 1.2, 2.2, 4.2 |
| 30903–30910 | zaxira fondlari | 32 | 5-jadval 1.3, 4.3 |
| 31203 | o'tgan yillar foydasi | 33 | 5-jadval 1.3 |
| 31206 | joriy yil foydasi | 33.1 | 5-jadval 4.3 |

### Daromad va xarajat (4 va 5-sinf)

| Schot | Nima | 3-jadval | 6б dagi roli |
|---|---|---|---|
| 402, 404, 406, 407, 410–447, 448, 449, 450, 451 | foizli daromadlar | 1 | sof foiz komponenti |
| 501–549 | foizli xarajatlar | 2 | sof foiz komponenti |
| 568, 577 | zaxira yaratish xarajati | 3а–3г | zaxira qatori |
| 452 | komissiya daromadi | 4а | KD |
| 454 | valyutadan foyda | 4б | KD |
| 456, 457, 458 | savdo va investitsiya daromadi, dividend | 4в, 4г | dividend, moliyaviy komponent |
| 459 | boshqa foizsiz daromad | 4д–4ж | BOD |
| 551, 553, 556–558, 559 | foizsiz xarajatlar | 5 | KX, BOX |
| 561–567 | operatsion xarajatlar (oylik, ijara, soliq) | 7 | — |
| 569 | foyda solig'i | 8а | — |

### Balansdan tashqari (9-sinf)

| Schot | Nima | Qayerda ishlatiladi |
|---|---|---|
| 909xx (90963, 90993 siz) | savdoni moliyalash, akkreditivlar | 16.4 57-qator, 16.5 45-qator |
| **90993** | berilgan kafolat va kafilliklar | 16.4 58-qator, 16.5 46-qator, 6-jadval balansdan tashqari 8 |
| **91809** | ochilgan, lekin hali ishlatilmagan kredit liniyalari | 6-jadval balansdan tashqari 1, 16.4 53–56 |
| 92501, 92503 | valyuta spot, svop va boshqa bitimlar: majburiyat / talab | **6а**, 6-jadval balansdan tashqari 10 |
| 92701, 92705, 92709, 92710, 92716, 92717, 92724, 92728, 92732, 92736 | fyuchers, forvard, opsion, svop oyoqlari | **6а**, derivativlar |
| 92802 | qaytarib sotib olish majburiyati (REPO) | 6-jadval balansdan tashqari 2, 3 |

## 6. Birinchi hisobot: 1-jadval (balans)

1-jadval butun bankni bitta sahifada ko'rsatadi va boshqa hisobotlar uchun **nazorat raqami** bo'lib xizmat qiladi: 17-jadvalning jami summasi 1-jadvaldagi jami aktivlarga, 18-jadvalniki jami majburiyatlarga teng chiqishi shart.

**Sof (netto) va brutto.** Deyarli har qator uch qismdan iborat: brutto (hammasi), minus zaxira, sof. O'ylab topilgan misol (mln so'm):

| Schot | Bazadagi qoldiq | `−qoldiq` |
|---|---|---|
| 12501 aholiga qisqa muddatli kredit | −900 | 900 |
| 14901 ipoteka | −600 | 600 |
| 12599 zaxira | +30 | −30 |
| 14999 zaxira | +10 | −10 |
| **8-qator, sof** | | **1 460** |

**Uchta schot jami aktivga qo'shilmaydi:**

1. **161xx / 222xx** — bosh ofis va filiallar bir-biriga "qarzi". Bank bitta butun bo'lgani uchun bu ichki yozuv: biridagi summa ikkinchisidagiga teng bo'lib, yo'qolishi kerak.
2. **175xx** — hukumat hisobvaraqlari, alohida qoida bilan chiqariladi.
3. **171xx** — valyuta pozitsiyasi. Jamlanma balansda **nol** bo'lishi kerak: dollar tomonidagi musbat va so'm tomonidagi manfiy bir-birini yopadi. Lekin valyuta bo'yicha **alohida** qaralsa, nol emas. 6а hisoboti aynan shundan foydalanadi.

> [!WARNING]
> **17101 tuzog'i.** Jami aktivni milliy va xorijiy ustunga bo'lganda 17101 ni qo'shib yuborsangiz, jami to'g'ri, ustunlar esa noto'g'ri chiqadi: 17101 bir ustunda musbat, ikkinchisida manfiy. Belgisi: "jami mos, milliy va xorijiyda teng miqdorda teskari farq".

## 7. Yangi hisobot berilsa: schotlarni qanday topaman

```mermaid
flowchart TD
    A["Yo'riqnomada qator matnini o'qiyman"] --> B{"Schot kodi<br/>yozilganmi?"}
    B -->|"ha, 5 xonali"| C["Aynan shu schot"]
    B -->|"ha, 00 bilan tugaydi<br/>(10500)"| D["Butun guruh: 105xx<br/>zaxirasi bilanmi yoki siz?"]
    B -->|"'tegishli qismi'"| E["Schot yetarli emas:<br/>muddat, reyting, garov<br/>yoki mijoz turi kerak"]
    B -->|"yo'q"| F["Boshqa hisobot qatori<br/>yoki tashqi ma'lumot"]
    C --> G["Etalon bilan solishtirish"]
    D --> G
    E --> G
    F --> G
```

"**Tegishli qismi**" iborasi eng muhim signal. U "bitta schotdagi pul bir nechta qatorga bo'linadi" degani. Masalan, 10501 (boshqa banklardagi vakillik hisobi) kontragent bankning **reytingiga** qarab 17-jadvalning 3.1, 3.2 yoki 3.3-qatoriga tushadi. Reyting esa schotda yo'q, uni alohida jadvaldan olish kerak.

## ❓ Tez-tez chiqadigan savollar

**"10500" va "10501" ning farqi nima?** 10500 guruh nomi: 105 bilan boshlanadigan hamma schot. 10501 esa aniq bitta schot.

**Nega bir schot bir nechta hisobotda?** Bitta pulga har xil savol beriladi. 20206 (aholi puli) 1-jadvalda "qancha", 18-jadvalda "qachon qaytaramiz", 16.4 da "30 kunda qanchasi ketishi mumkin", 16.6 da "qanchasi barqaror" degan savolga javob beradi.

**Schotlar rejasini qayerdan olaman?** U MB ning ochiq hujjati. Bank tizimida ham schotlar spravochnigi bor: 5 xonali kod va nomi.

**Valyutadagi qoldiq so'mda bo'lsa, kursni o'zim ko'paytiramanmi?** Yo'q. Kunlik qoldiqda so'm ekvivalenti tayyor. Ikki marta kursga ko'paytirish odatiy xato.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| 1–5 schot, 6–8 valyuta, 10–17 mijoz | Hisobotdagi deyarli hamma narsa hisob raqamidan o'qiladi |
| So'm = `000`, 860 emas | Aks holda milliy ustun bo'sh chiqadi |
| ÷ 100 000 | Tiyindan ming so'mga |
| Aktiv `−qoldiq`, passiv `qoldiq`, 9-sinf `ABS` | Zaxira o'zi ayriladi |
| 161, 222, 175 kirmaydi; 171 nol | Ichki hisob-kitob |
| "Tegishli qismi" = schot yetarli emas | Reyting, muddat yoki garov kerak |

## ✍️ O'zingizni tekshiring

1. Hisob: `20608840100054321002`. Bu kimning puli, qaysi valyutada, muddatlimi?
2. Bazada: 12501 = −400 000 000, 12599 = +20 000 000 (tiyin). Sof kredit necha ming so'm?
3. 16309 schoti qaysi hisobotlarga kiradi?
4. Jami aktivlar etalonga teng, milliy ustunda −50, xorijiyda +50 farq. Birinchi navbatda qaysi schotni tekshirasiz?

<details markdown="1">
<summary>Javoblar</summary>

1. 20608: xususiy korxonaning muddatli depoziti; 840: dollarda; mijoz kodi 00054321, uning 2-hisobi.
2. (400 000 000 − 20 000 000) ÷ 100 000 = **3 800** ming so'm.
3. 1-jadval 11.1; 17-jadval 11.4; u orqali 16.3 (12-qator) va 16.5 (42-qator); 6-jadval 18-qator. Bu kreditlar bo'yicha hisoblangan foiz.
4. **17101** (valyuta pozitsiyasi).

</details>

📁 **Haqiqiy hujjat:** `cb_reports/` (yopiq repo), har hisobot papkasidagi schotlar jadvali

⬅️ [Kirish](README.md) · ➡️ [02 — 3- va 4-jadval: daromad va foiz](02-daromad-va-foiz.md)
