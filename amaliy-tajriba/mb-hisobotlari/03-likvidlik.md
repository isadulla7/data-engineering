# 03 — 16.4 va 16.1: likvidlik (LCR va NSFR)

> ⏱️ O'qish: 1 soat · 📊 Daraja: o'rta · 🧩 SQL: qoidalar jadvali bilan `JOIN`, `LEAST`, `NULLIF`, NULL va 0 farqi

## 🎯 Bu nima, qayerda ishlatiladi, maqsadi

**Nima:** likvidlik hisobotining ikki jadvali.

- **16.4 (chiqim):** keyingi 30 kunlik "yomon davr"da bankdan qancha pul chiqib ketishi mumkin.
- **16.1 (ko'rsatkichlar):** yakuniy ikki me'yor: **LCR** va **NSFR**.

**Qayerda ishlatiladi:** MB har bir bank uchun bu me'yorlarning eng past chegarasini belgilaydi. Me'yordan past bo'lsa bank choralar ko'rishi kerak. Me'yorlar xalqaro Bazel standartidan olingan.

**Maqsadi:** bankda qiyin kunlarda to'lashga yetadigan "tez pul" bormi va uzoq muddatli aktivlar barqaror manbadan moliyalashtirilganmi, shuni o'lchash.

## 📖 Bu darsdagi atamalar

| Atama | Oddiy tilda | Hayotiy misol |
|---|---|---|
| **Likvidlik** | Majburiyatni o'z vaqtida to'lash uchun qo'lda tez pulga aylanadigan aktiv borligi. | Uyingiz bor, lekin ertaga to'lov uchun naqd pul yo'q: likvidlik muammosi. |
| **HQLA** (yuqori likvidli aktivlar) | Tez va arzonga pulga aylanadigan aktivlar: naqd pul, MB dagi hisob, davlat qog'ozlari. Darajalarga bo'linadi. | Hamyon va bank kartasi, uy emas. |
| **Chiqim** (outflow) | 30 kunlik stressda chiqib ketishi kutilgan pul. | Bir oyda to'lanadigan hisoblar. |
| **Kirim** (inflow) | 30 kunda kirishi kutilgan pul (qaytadigan kreditlar). | Bir oyda kutilgan maosh. |
| **Qochish koeffitsienti** | Majburiyatning qancha foizi stressda ketib qolishi taxmin qilinadi. | Mijozlarning 5 foizi omonatini olib ketadi. |
| **LCR** | HQLA ni sof chiqimga bo'lish, foizda. 100% dan yuqori: 30 kunga yetadi. | Bir oylik xarajatga yetadigan jamg'arma bormi? |
| **ASF / RSF** | Mavjud barqaror moliyalashtirish / zarur barqaror moliyalashtirish. | Uzoq muddatli ipoteka (RSF) uzoq muddatli maosh (ASF) bilan yopilyaptimi? |
| **NSFR** | ASF ni RSF ga bo'lish, foizda. | |
| **Balansdan tashqari** | Hali pul harakati bo'lmagan, lekin bo'lishi mumkin bo'lgan majburiyat: berilgan kafolatlar, ochilgan kredit liniyalari. | Do'stingizga kafil bo'ldingiz: hali to'lamadingiz, lekin to'lashingiz mumkin. |

---

## 1. Hisobot ichidagi bog'liqlik

Likvidlik hisoboti bir nechta jadvaldan iborat va ular bir-biridan quriladi. Tartib buzilsa, natija eskirgan ma'lumotdan chiqadi.

```mermaid
flowchart TD
    T18["18-jadval<br/>majburiyatlar muddati"] --> O["16.4 chiqim"]
    T17["17-jadval<br/>balansdan tashqari<br/>(hali yo'q)"] -.-> O
    HQ["16.2 HQLA"] --> I["16.1 ko'rsatkichlar"]
    IN["16.3 kirim"] --> I
    O --> I
    BAL["1-jadval balans:<br/>jami aktivlar"] --> I
    ASF["16.6 ASF"] --> I
    RSF["16.5 RSF"] --> I
```

**Qurish tartibi:** avval 18-jadval va 16.2, 16.3, 16.5, 16.6 → keyin 16.4 → eng oxirida 16.1. Bu kichik **DAG** (yo'nalishli, aylanasiz graf): orkestratorlar (Airflow va boshqalar) aynan shunday bog'liqliklarni boshqaradi.

## 2. 16.4: qoida = manba qator + ustun + koeffitsient

16.4 ning har bir qatori 18-jadvaldagi bitta qatordan olinadi. Uchta narsa kerak:

| 16.4 qatori | 18-jadval qatori | Qaysi ustun | Koeffitsient |
|---|---|---|---|
| 1 | aholi depoziti, kafolatlangan | **Jami** | 5% |
| 2 | aholi depoziti, kafolatlanmagan | **Jami** | 10% |
| 7 | korxona depoziti | **30 kungacha** | 40% |
| ... | ... | ... | ... |

(Qatorlar va koeffitsientlar o'quv uchun soddalashtirilgan.)

**Ikki xil ustun nega?** Muddatsiz pul har qanday kuni ketishi mumkin, shuning uchun **jami** summa olinadi. Muddatli pul uchun esa faqat **30 kun ichida** muddati tugaydigan qismi (muddatsiz + 1-7 kun + 8-30 kun savatlari).

```mermaid
flowchart LR
    subgraph T18["18-jadval qatori"]
        NT[Muddatsiz]
        D7["1-7 kun"]
        D30["8-30 kun"]
        REST["31 kundan keyin"]
    end
    NT --> CEG["30 kungacha<br/>= NT + 1-7 + 8-30"]
    D7 --> CEG
    D30 --> CEG
    NT --> Y["Jami = hammasi"]
    D7 --> Y
    D30 --> Y
    REST --> Y
    CEG --> X["× koeffitsient"]
    Y --> X
    X --> R["16.4 qatori"]
```

Qoidalar alohida jadvalda (16.4 qatori, manba qatori, ustun turi, koeffitsient), SQL esa bitta `JOIN` va `CASE`:

```sql
SELECT q.qator,
       ROUND(SUM(CASE q.ustun WHEN 'JAMI' THEN m.jami
                              ELSE m.nt + m.d1_7 + m.d8_30 END)
             * q.koef) AS chiqim
FROM chiqim_qoidalari q
JOIN majburiyat_muddati m ON m.qator = q.manba_qator
GROUP BY q.qator, q.koef;
```

**Jami, milliy va chet el valyutasi alohida yaxlitlanadi.** Shaklda uchala ustun bor va har biri o'zi yaxlitlangan. "Milliy = jami − chet el" deb hisoblash yaxlitlash farqi tufayli bir birlikka adashadi.

## 3. NULL va 0: "bilmayman" va "yo'q" bir xil emas

16.4 ning bir nechta qatori **balansdan tashqari** majburiyatlardan (berilgan kafolatlar, ochilgan kredit liniyalari) olinishi kerak. Ularning manbasi 17-jadval hali qurilmagan.

Bu qatorlarga nima yozamiz?

| Variant | Ma'nosi | Xavfi |
|---|---|---|
| **0** | "bunday majburiyat yo'q" | Yolg'on: majburiyat bor, biz hisoblamadik. Jami chiqim kam, LCR esa yaxshiroq ko'rinadi. |
| **NULL** | "ma'lumot hali yo'q" | Halol: kim o'qisa ham bu qator to'ldirilmaganini ko'radi. |

NULL tanlandi. Lekin yig'indi qatorida ehtiyot bo'lish kerak: SQL `SUM` NULL larni tashlab yuboradi, shuning uchun jami qator baribir son chiqadi. Bu hujjatda "jami qatorga balansdan tashqari qism kirmagan" deb aniq yozib qo'yildi.

> [!WARNING]
> **Saboq:** "ma'lumot yo'q" ni hech qachon 0 bilan yashirmang. 0 hisobotni chiroyli qiladi, lekin noto'g'ri qaror qabul qildiradi.

## 4. 16.1: formulalar

| Ko'rsatkich | Formula |
|---|---|
| HQLA / jami aktivlar | HQLA × 100 / jami aktivlar |
| Sof chiqim | chiqim − **min(kirim, 0.75 × chiqim)** |
| LCR | HQLA × 100 / sof chiqim |
| NSFR | ASF × 100 / RSF |

**Nega kirim 75% bilan cheklangan?** Bank "chiqim ko'p, lekin kirim ham ko'p" deb sof chiqimni nolga tushirib qo'ymasligi uchun. Kutilgan kirim stressda kelmasligi mumkin. Shuning uchun kamida chiqimning chorak qismini HQLA bilan qoplash shart.

O'ylab topilgan misol:

| | Qiymat |
|---|---|
| Chiqim | 400 |
| Kirim | 350 |
| 0.75 × chiqim | 300 |
| Hisobga olinadigan kirim = min(350, 300) | **300** |
| Sof chiqim = 400 − 300 | **100** |
| HQLA | 130 |
| LCR = 130 × 100 / 100 | **130%** |

Agar cheklov bo'lmaganida sof chiqim 50 va LCR 260% chiqardi: ikki baravar optimistik.

SQL da:

```sql
SELECT h.hqla * 100 / NULLIF(o.chiqim - LEAST(i.kirim, 0.75 * o.chiqim), 0) AS lcr
```

`NULLIF(..., 0)` nolga bo'lishdan saqlaydi: sof chiqim 0 bo'lsa natija xato emas, NULL.

## 5. Farqni manbagacha kuzatish

Etalon bilan solishtirganda 16.4 ning birinchi qatorida (aholi depoziti, kafolatlangan) katta farq chiqdi. 16.4 ning o'z mantig'i oddiy: manba × koeffitsient. Demak farq **manbada**.

```mermaid
flowchart RL
    F["16.4 qator 1: farq"] --> M["18-jadval: kafolatlangan<br/>aholi depoziti"]
    M --> K["Kafolat egasi qoidasi<br/>(02-dars, 4-bo'lim)"]
```

Haqiqatan ham, 18-jadvalning shu qatorida farq bor va u kafolat egasini qanday aniqlashga bog'liq. 16.4 da hech narsa tuzatilmadi: 18-jadval to'g'rilansa, 16.4 o'zi to'g'ri bo'ladi.

> [!TIP]
> **Saboq:** hisobot boshqa hisobotdan qurilgan bo'lsa, farqni **eng pastki** nuqtagacha kuzating va o'sha yerda tuzating. Yuqorida "yamoq" qo'ysangiz, manba tuzalgan kuni yamoq o'zi xatoga aylanadi.

## 🧠 Esda qolarli xulosa

| Qoida | Nega |
|---|---|
| Jadvallar bog'liqlik tartibida quriladi | Aks holda eski ma'lumotdan hisoblanadi |
| 16.4 qoidasi: manba qator + ustun + koeffitsient | Bitta qoidalar jadvali, bitta `JOIN` |
| Muddatsiz → jami, muddatli → 30 kungacha | Faqat 30 kunda ketishi mumkin bo'lgan pul |
| Ustunlar alohida yaxlitlanadi | Ayirma bilan hisoblash bir birlikka adashadi |
| Ma'lumot yo'q → NULL, 0 emas | 0 yolg'on xotirjamlik beradi |
| Kirim chiqimning 75% bilan cheklanadi | Kutilgan kirim stressda kelmasligi mumkin |
| Farqni manbagacha kuzatish | Tuzatish bir joyda |

## ✍️ O'zingizni tekshiring

1. Chiqim 200, kirim 50, HQLA 180. LCR nechaga teng?
2. Chiqim 200, kirim 190, HQLA 60. LCR nechaga teng?
3. 18-jadval qatorida: muddatsiz 10, 1-7 kun 20, 8-30 kun 30, 31-90 kun 40. "30 kungacha" ustunli, 10% koeffitsientli qoida qancha beradi? "Jami" ustunli bo'lsa-chi?

<details markdown="1">
<summary>Javoblar</summary>

1. min(50, 150) = 50; sof chiqim 150; LCR = 180 × 100 / 150 = **120%**.
2. min(190, 150) = 150; sof chiqim 50; LCR = 60 × 100 / 50 = **120%**. (Cheklovsiz sof chiqim 10 va LCR 600% chiqardi.)
3. 30 kungacha: (10 + 20 + 30) × 0.1 = **6**. Jami: 100 × 0.1 = **10**.

</details>

📁 **Haqiqiy hujjat:** `cb_reports/06_likvidlik_16_1_16_4/` (yopiq repo)

⬅️ [18-jadval](02-majburiyatlar-muddati.md) · ➡️ [Xizmat nuqtalari](04-xizmat-nuqtalari.md)
