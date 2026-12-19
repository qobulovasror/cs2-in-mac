# CS2 Mac'da: GameToMac va muqobillar bo'yicha tahlil

_Sana: 2026-12-06. Bu hujjat loyiha boshlanishidan oldingi tahlil; ma'lumotlar shu sana holatiga. Keyin o'zgargan bo'lishi mumkin._

## Qisqa javob

- **CS2 ning rasmiy Mac versiyasi yo'q.** Valve 2023-yilda CS2 faqat 64-bitli Windows va Linux uchun chiqishini aytgan. Sababi: Mac o'yinchilari CS:GO auditoriyasining 1% dan kamini tashkil qilgan. 2026-yil holatiga Mac versiyasi yo'q va Valve reja e'lon qilmagan.
- **GameToMac CS2 ning Mac'ga ko'chirilgan versiyasi (port) emas.** U Windows versiyasini Mac'da ishga tushiradigan moslik qatlami (compatibility layer). Yondashuv yangi emas: CrossOver, Whisky va shu loyiha ham shunday ishlaydi.

---

## 1. GameToMac nima

| | |
|---|---|
| Muallif | Marc Ibrahim. Mustaqil loyiha, sentyabr 2026 da chiqqan |
| Talablar | Faqat Apple Silicon (M1 va yangisi), macOS 26+, CS2 uchun ~85 GB joy. Intel Mac qo'llab-quvvatlanmaydi |
| Narx | 7 kun bepul, birinchi o'yinni ochgandan boshlanadi, karta so'ralmaydi. Keyin Pro obuna (oylik/yillik). Narx ilova ichida ko'rsatiladi |
| O'yinlar | ~28 ta: CS2, AoE IV, RDR2, Spider-Man 2, Cities: Skylines 2 va boshqalar |
| CS2 FPS | Muallif 120–150 FPS deydi (muallif ma'lumoti, mustaqil tekshirilmagan) |
| Hisob | O'z Steam akkaunting bilan kirasan. CS2 bepul, ilova o'yin sotmaydi |

## 2. Qanday ishlaydi (texnik)

```
CS2.exe (Windows, x86_64, DirectX 11)
   │
   ├─ Rosetta 2 ───────► Intel (x86_64) kodini ARM64 ga tarjima qiladi (macOS ichida bor)
   ├─ Wine ────────────► Windows API chaqiruvlarini macOS chaqiruvlariga aylantiradi
   ├─ D3DMetal / DXMT ─► DirectX → Metal (Apple GPU)
   └─ Steam (Windows client) shu muhit ichida ochiladi → CS2 o'rnatiladi
```

- Saytda texnologiya nomi aytilmagan. Forumdagi foydalanuvchi va muallifning o'z postlari Wine asosida ekanini ko'rsatadi: muallif natijasini CrossOver bilan solishtiradi va Wine'ni AI yordamida tuzatganini aytadi.
- Sozlash paytida "component license"ni ko'rib chiqish so'raladi. Taxminan bu Apple'ning D3DMetal litsenziyasi (Game Porting Toolkit tarkibida), lekin tasdiqlanmagan.
- **Asosiy farqi: har bir o'yin uchun tayyor "retsept".** Unga sozlamalar, DLL override'lar, ishga tushirish parametrlari va patch'lar kiradi. Muallif bu tuzatishlarni AI yordamida tayyorlayotganini aytadi. Masalan, AoE IV CrossOver'da ~8 FPS bergan bo'lsa, GameToMac'da 70–150 FPS (muallif ma'lumoti).

## 3. E'tibor berish kerak bo'lgan jihatlar

**Ochiq ma'lumotlar (2026-12-06 holatiga):**
- Saytda kompaniya nomi, manzil, Terms va Privacy Policy sahifalari topilmadi; pastki qismida "An independent project" deb yozilgan.
- Domen yangi, WHOIS ma'lumotlari yashirilgan.
- Steam'ga wrapper muhiti ichida kiriladi. Bu har qanday Wine wrapper uchun to'g'ri (jumladan shu loyiha uchun ham): muhitni ishga tushiruvchi dasturga ishonish kerak.

Firibgarlik belgisi topilmadi: "bepul CS2" yoki anti-cheat'ni chetlab o'tish kabi va'dalar yo'q, forumda ishlayotganini aytgan foydalanuvchilar bor.

**Anti-cheat va platforma:**
- **VAC:** o'zgartirilmagan CS2 ni Wine orqali o'ynashda ban xavfi past deb hisoblanadi, lekin Valve buni rasman kafolatlamagan.
- **FACEIT:** kernel darajasidagi anti-cheat, Wine'ga asoslangan usullarning birortasida ishlamaydi.
- **Rosetta 2:** Apple macOS 27 dan keyin Rosetta'ni faqat ba'zi eski o'yinlar uchun qoldirishini aytgan (WWDC 2025). Bu butun yo'nalish uchun uzoq muddatli xavf.

**Har qanday wrapper'ni sinashdan oldin:**
1. Steam Guard Mobile Authenticator'ni yoq.
2. Ilovaning imzosini tekshir:
   ```bash
   codesign -dv --verbose=4 /Applications/<App>.app
   spctl -a -vv /Applications/<App>.app   # "accepted, source=Notarized Developer ID" chiqishi kerak
   ```

## 4. Mac'da CS2 o'ynashning boshqa yo'llari

| Usul | Izoh |
|---|---|
| **CrossOver** (CodeWeavers) | Pullik, trial bor. CS2 D3DMetal bilan "Runs Well" bahosini olgan (CrossOver 26.3). Eng barqaror tijoriy variant |
| **GameToMac** | Obuna. Har bir o'yin uchun tayyor sozlama |
| **Bepul wrapper'lar** | Kegworks ishlab chiqilmoqda. Asl Whisky 2025-yilda to'xtagan; [frankea/Whisky](https://github.com/frankea/Whisky) fork'i faol |
| **Bulutli o'yin** (GeForce NOW va h.k.) | Mac'ga hech narsa o'rnatilmaydi. Ping eng yaqin serverga bog'liq |
| **Boot Camp** | Faqat Intel Mac'larda: Windows'ning o'zi o'rnatiladi |

## 5. Shunday dasturni yaratish mumkinmi?

**Ha, texnik jihatdan mumkin** (shu loyiha buning isboti). Kerakli qismlar:

| Qatlam | Nima bilan | Litsenziya |
|---|---|---|
| CPU tarjimasi | Rosetta 2 | macOS ichida |
| Windows API | Wine (CrossOver'ning Wine manba kodi ochiq) | LGPL: o'zgartirilgan manba kodini ochish shart |
| DirectX → Metal | D3DMetal (Apple GPTK) | Apple'ning yopiq litsenziyasi: qayta tarqatib bo'lmaydi |
| | DXMT, DXVK + MoltenVK | Ochiq kod |
| Launcher UI | Swift / SwiftUI | — |

**Haqiqiy qiyinchilik birinchi versiya emas**, balki macOS, Steam yoki o'yin yangilanganda sinib qolgan narsalarni qayta tuzatib turish.

**Huquqiy jihatlar:** LGPL talablariga rioya qilish, D3DMetal'ni qayta tarqatmaslik, Valve va o'yin logolarini brend sifatida ishlatmaslik.

---

## Manbalar

- [GameToMac — CS2 sahifasi](https://www.gametomac.com/games/counter-strike-2-mac) · [Supported games](https://www.gametomac.com/games)
- [Marc Ibrahim: CS2 on GameToMac (X)](https://x.com/marc_ibrahim/status/2098133864656851431) · [Launch post (X)](https://x.com/marc_ibrahim/status/2101329613192393120) · [AoE IV vs CrossOver (X)](https://x.com/marc_ibrahim/status/2096365209111724235)
- [InsideMacGames forum](https://www.insidemacgames.com/forum/thread-32737-lastpost.html)
- [MacRumors — Valve: CS2 macOS yo'q](https://www.macrumors.com/2023/10/10/valve-confirms-counter-strike-2-no-macos/) · [Neowin](https://www.neowin.net/news/valve-confirms-no-plans-to-release-counter-strike-2-for-macos-citing-low-user-base/) · [HotHardware](https://hothardware.com/news/no-cs2-on-macos)
- [cs2-apple-silicon — VAC findings (GitHub)](https://github.com/piwas-21/cs2-apple-silicon/blob/main/research/steam-vac-findings.md) · [CrossOver (Wikipedia)](https://en.wikipedia.org/wiki/CrossOver_(software)) · [AppleGamingWiki — CS2](https://www.applegamingwiki.com/wiki/Counter-Strike_2)
- [MacRumors — Whisky to'xtadi](https://macrumors.com/2025/04/23/whisky-ends-mac-gaming-tool-crossover) · [9to5Mac](https://9to5mac.com/2025/04/23/running-windows-games-on-mac-just-got-more-expensive/)
