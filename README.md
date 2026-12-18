# CS2 Mac'da: GameToMac research xulosalari

_Sana: 2026-12-06_

## Qisqa javob

- **Ha, CS2 ning rasmiy Mac versiyasi yo'q.** Valve 2023-yilda CS2 faqat 64-bitli Windows va Linux uchun chiqishini aytgan. Sababi: Mac o'yinchilari CS:GO auditoriyasining 1% dan kamini tashkil qilgan. 2026-yilda ham Mac versiyasi yo'q va Valve reja e'lon qilmagan.
- **GameToMac CS2 ning Mac'ga ko'chirilgan versiyasi (port) emas.** U Windows versiyasini Mac'da ishga tushiradigan moslik qatlami (compatibility layer). Yondashuv yangi emas, CrossOver va Whisky ham shunday ishlaydi.

---

## 1. GameToMac nima

| | |
|---|---|
| Muallif | Marc Ibrahim. Mustaqil loyiha, sentyabr 2026 da chiqqan |
| Talablar | Faqat Apple Silicon (M1 va yangisi), macOS 26+, CS2 uchun ~85 GB joy. Intel Mac qo'llab-quvvatlanmaydi |
| Narx | 7 kun bepul, birinchi o'yinni ochgandan boshlanadi, karta so'ralmaydi. Keyin Pro obuna (oylik/yillik). Narx faqat ilova ichida ko'rinadi, obuna o'zi yangilanib turadi |
| O'yinlar | ~28 ta: CS2, AoE IV, RDR2, Spider-Man 2, Cities: Skylines 2 va boshqalar |
| CS2 FPS | Muallif 120–150 FPS deydi. Bu uning o'z da'vosi, mustaqil tekshirilmagan |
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

- Saytda texnologiya nomi umuman aytilmagan. Lekin forumdagi foydalanuvchi va muallifning o'z postlari Wine asosida ekanini ko'rsatadi: muallif natijasini CrossOver bilan solishtiradi, "AI bilan Wine'ni tuzatdim" deydi.
- Sozlash paytida "component license"ni ko'rib chiqish so'raladi. Taxminan bu Apple'ning D3DMetal litsenziyasi (Game Porting Toolkit tarkibida), lekin tasdiqlanmagan.
- **Asosiy farqi — har bir o'yin uchun tayyor "retsept".** Unga sozlamalar, DLL override'lar, ishga tushirish parametrlari va patch'lar kiradi. Muallif bu tuzatishlarni AI (GPT-6 Astra) yordamida tez tayyorlayotganini aytadi. Masalan, AoE IV CrossOver'da ~8 FPS bergan bo'lsa, uniki 70–150 FPS bermoqda (bu ham muallifning da'vosi).

## 3. Risklar

**Saytdagi ogohlantiruvchi belgilar:**
- Kompaniya nomi, manzil, kontakt, Terms va Privacy Policy yo'q. Pastki qismida faqat "An independent project" deb yozilgan.
- Domen yangi va egasi WHOIS'da yashirilgan. ScamAdviser o'rtacha baho bergan.
- Steam'ga uning muhiti ichida kirasan. Nazariy jihatdan bu muhitni ilova to'liq nazorat qiladi.

Firibgarlik belgisi topilmadi: "bepul CS2" yoki anti-cheat'ni chetlab o'tish kabi va'dalar yo'q, forumda "ishlayapti" degan foydalanuvchi bor. Lekin hech qanday kafolat ham yo'q.

**Anti-cheat va platforma:**
- **VAC:** o'zgartirilmagan CS2 ni Wine orqali o'ynashda ban riski past deb hisoblanadi, lekin Valve buni rasman kafolatlamagan.
- **FACEIT:** kernel darajasidagi anti-cheat, bu usullarning birortasida ishlamaydi.
- **Rosetta 2:** Apple macOS 27 dan keyin Rosetta'ni faqat ba'zi eski o'yinlar uchun qoldirishini aytgan (WWDC 2025). Bu butun yo'nalish uchun uzoq muddatli risk. (Xotiradan yozilgan, research davomida qayta tekshirilmagan.)

**Sinab ko'rsang:**
1. Steam Guard Mobile Authenticator'ni yoq. Qimmat skin inventaring bo'lsa, ayniqsa ehtiyot bo'l.
2. Ochishdan oldin ilovaning imzosini tekshir:
   ```bash
   codesign -dv --verbose=4 /Applications/GameToMac.app
   spctl -a -vv /Applications/GameToMac.app   # "accepted, source=Notarized Developer ID" chiqishi kerak
   ```
   Agar "rejected" chiqsa yoki imzo yo'q bo'lsa, ochma.

## 4. Mac'da CS2 o'ynashning boshqa yo'llari

| Usul | Izoh |
|---|---|
| **CrossOver** (CodeWeavers) | Pullik, trial bor. CS2 D3DMetal bilan "Runs Well" bahosini olgan (CrossOver 26.3). Eng ishonchli va qonuniy variant |
| **GameToMac** | Obuna. Har bir o'yin uchun tayyor sozlama, lekin kompaniya noma'lum |
| **Bepul wrapper'lar** | Kegworks hali ishlab chiqilmoqda. Whisky 2025-yildan beri to'xtagan |
| **Bulutli o'yin** (GeForce NOW va h.k.) | Mac'ga hech narsa o'rnatilmaydi. Ping eng yaqin serverga bog'liq |
| **Boot Camp** | Faqat Intel Mac'larda: Windows'ning o'zi o'rnatiladi |

## 5. Shunday dasturni yaratish mumkinmi?

**Ha, texnik jihatdan mumkin**, kerakli qismlarning hammasi mavjud:

| Qatlam | Nima bilan | Litsenziya |
|---|---|---|
| CPU tarjimasi | Rosetta 2 | macOS ichida, bepul |
| Windows API | Wine (CrossOver'ning Wine manba kodi ochiq, Gcenx build'lari bor) | LGPL: ilovaga qo'shish mumkin, lekin o'zgartirishlar manba kodini ochish shart |
| DirectX → Metal | D3DMetal (Apple GPTK) | Apple'ning yopiq litsenziyasi: o'zing tarqata olmaysan, foydalanuvchi Apple'dan o'zi yuklab olishi kerak |
| | DXMT, DXVK + MoltenVK | Ochiq kod |
| Launcher UI | Swift / SwiftUI | — |
| O'yin retseptlari | JSON: env, DLL override, launch flag | O'zingniki |

**Minimal versiya (MVP) bosqichlari:** Wine build olish → prefix yaratish → Windows Steam o'rnatish → D3DMetal yoki DXMT ulash → CS2 ni ishga tushirish → hammasini bitta SwiftUI tugma ortiga yashirish. Bu bir necha kunlik ish.

**Haqiqiy qiyinchilik MVP emas.** Qiyini — har bir o'yinning crash va grafik bug'larini tuzatish, keyin macOS, Steam yoki o'yin yangilanganda sinib qolgan narsalarni qayta tuzatib turish. Bu to'xtovsiz maintenance. GameToMac aynan shu yerda AI yordamida tezlik bilan yutmoqda.

**Biznes va huquqiy jihatlar:**
- **Raqobat:** asosiy raqib CrossOver, u Wine'ni rivojlantirishni moliyalashtiradi. Whisky muallifi loyihani "CrossOver savdosiga zarar beradi" deb to'xtatgan, ya'ni hamjamiyat bu masalaga sezgir.
- **Litsenziya:** LGPL talablariga rioya qilish kerak, D3DMetal'ni o'zing tarqatma, Valve va o'yin logolarini brend sifatida ishlatma.

## 6. Nima qilish mumkin

1. **Shunchaki o'ynash.** Eng xavfsiz yo'l — CrossOver trial yoki bulutli o'yin. GameToMac'ni sinasang, yuqoridagi tekshiruvlarni qil.
2. **O'rganish loyihasi.** O'z wrapper'ingni yasash Wine, Metal va macOS ichki tuzilishini chuqur o'rgatadi.
3. **Mahsulot.** Hamma o'yinlarni emas, tor bir yo'nalishni tanlash: masalan bir janrdagi o'yinlar uchun tez tuzatishlar yoki o'zbek/rus auditoriyasi. Yoki Wine'ning o'ziga hissa qo'shish.

---

## 7. Bizning launcher: `cs2inmac`

```bash
./cs2inmac setup    # Wine engine (~480 MB) + Windows prefix + Steam
./cs2inmac play     # Steam'ni ochadi; CS2 bo'lmasa o'rnatishni taklif qiladi, bo'lsa ishga tushiradi
./cs2inmac steam    # Steam oynasini ochadi (sozlamalar uchun)
./cs2inmac stop     # hamma Wine jarayonlarini to'xtatadi
./cs2inmac status   # nima o'rnatilgan, nima yo'q
```

Stek: Whisky engine v4.8.11 (Wine 11.19 + DXMT 0.80 + DXVK 1.10.3), SHA-256 bilan tekshiriladi.
`ROSETTA_ADVERTISE_AVX=1` yoqilgan: M1 Pro'da botlar bilan sinovda FPS 60–70 dan 70–80 ga oshdi.
Grafika har bir jarayon uchun alohida yo'naltiriladi: `cs2.exe` → DXMT → Metal, Steam UI (`steamwebhelper.exe`) → DXVK → MoltenVK → Metal.
Steam oynasining qotib qolishi va qora ekrani shu bilan hal bo'ladi. G'oyalar [Vaelos](https://github.com/0xzcr/rawr-silicon) (MIT) va [cs2kit](https://github.com/piwas-21/cs2-apple-silicon) hujjatlaridan olingan.

**Mac ilova:** `app/build.sh` → `app/build/CS2InMac.app` (Xcode shart emas, faqat Command Line Tools).
Oynada Setup/Play/Steam/Stop tugmalari, holat ro'yxati va log bor. Ichida shu skript ishlaydi; skript o'zgarsa qayta yig'.

Hammasi `~/Library/Application Support/cs2InMac` ichida saqlanadi. To'liq o'chirish uchun shu papkani o'chirish kifoya.

---

## Manbalar

- [GameToMac — CS2 sahifasi](https://www.gametomac.com/games/counter-strike-2-mac) · [Supported games](https://www.gametomac.com/games)
- [Marc Ibrahim: CS2 on GameToMac (X)](https://x.com/marc_ibrahim/status/2098133864656851431) · [Launch post (X)](https://x.com/marc_ibrahim/status/2101329613192393120) · [AoE IV vs CrossOver (X)](https://x.com/marc_ibrahim/status/2096365209111724235)
- [ScamAdviser — gametomac.com](https://www.scamadviser.com/check-website/gametomac.com) · [InsideMacGames forum](https://www.insidemacgames.com/forum/thread-32737-lastpost.html) · [chatgate.ai review](https://chatgate.ai/post/gametomac)
- [MacRumors — Valve: CS2 macOS yo'q](https://www.macrumors.com/2023/10/10/valve-confirms-counter-strike-2-no-macos/) · [Neowin](https://www.neowin.net/news/valve-confirms-no-plans-to-release-counter-strike-2-for-macos-citing-low-user-base/) · [HotHardware](https://hothardware.com/news/no-cs2-on-macos)
- [cs2-apple-silicon — VAC findings (GitHub)](https://github.com/piwas-21/cs2-apple-silicon/blob/main/research/steam-vac-findings.md) · [CrossOver (Wikipedia)](https://en.wikipedia.org/wiki/CrossOver_(software)) · [AppleGamingWiki — CS2](https://www.applegamingwiki.com/wiki/Counter-Strike_2)
- [MacRumors — Whisky to'xtadi](https://macrumors.com/2025/04/23/whisky-ends-mac-gaming-tool-crossover) · [9to5Mac](https://9to5mac.com/2025/04/23/running-windows-games-on-mac-just-got-more-expensive/)
