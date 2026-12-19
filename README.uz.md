# cs2-in-mac

**Counter-Strike 2** ning Windows versiyasini Apple Silicon Mac'larda ishga tushiradi. Wine, DXMT va DXVK ustiga qurilgan kichik launcher: bitta bash skript va SwiftUI ilova.

[English](README.md) · **O'zbekcha**

> [!WARNING]
> **Norasmiy loyiha.** Valve yoki Apple bilan aloqasi yo'q va ular tomonidan tasdiqlanmagan. Valve CS2 ni macOS'da qo'llab-quvvatlamaydi. Wine orqali o'ynash o'z xavfing ostida. Qimmatli akkauntda o'ynashdan oldin [Ogohlantirishlar](#ogohlantirishlar) bo'limini o'qi.

<p align="center"><img src="docs/images/app.png" width="460" alt="CS2InMac ilova oynasi"></p>

## Nima uchun

CS2 ning macOS versiyasi yo'q: Valve 2023-yilda uni faqat Windows va Linux uchun chiqargan. Bu loyiha Windows versiyasini moslik qatlami orqali ishga tushiradi. G'oyasi CrossOver yoki Whisky bilan bir xil, lekin bitta skript va bitta oynaga qisqartirilgan. Har bir yuklanadigan fayl qotirilgan va har bir sozlama skriptda ko'rinib turadi.

## Talablar

- Apple Silicon Mac (M1 yoki yangisi)
- macOS 15 yoki yangisi (faqat macOS 27 da sinalgan, [Ogohlantirishlar](#ogohlantirishlar)ga qara)
- Rosetta 2: `softwareupdate --install-rosetta --agree-to-license`
- Taxminan 70 GB bo'sh joy (CS2 ning o'zi ~60 GB)
- Xcode Command Line Tools, faqat manba koddan yig'ish uchun: `xcode-select --install`

## Yuklab olish

1. [Releases](https://github.com/qobulovasror/cs2-in-mac/releases/latest) sahifasidan `CS2InMac-<versiya>.zip` ni yukla, och va `CS2InMac.app` ni Applications papkasiga ko'chir.
2. Ilovani och. macOS uni tekshira olmaganini aytadi: ilova ad-hoc imzolangan, Apple notarization'idan o'tmagan (buning uchun pullik Apple Developer ID kerak). **System Settings → Privacy & Security** ga kir, pastga tushib **Open Anyway** ni bos. Bu faqat bir marta kerak.
3. **Sozlash** ni bos: Wine engine va Steam yuklanadi. Keyin **O'ynash** ni bos: Steam'ga kir, CS2 ni o'rnat va O'ynash'ni qayta bos.

## Tez boshlash (manba koddan)

```bash
git clone https://github.com/qobulovasror/cs2-in-mac.git
cd cs2-in-mac
./cs2inmac setup   # Wine engine (~480 MB), Windows prefix, Steam
./cs2inmac play    # birinchi marta: Steam'ga kir va CS2 ni o'rnat, keyin play'ni qayta ishga tushir
```

Yoki ilovani yig'ib, tugmalar bilan ishlat:

```bash
./app/build.sh
open app/build/CS2InMac.app
```

### Buyruqlar

| Buyruq | Nima qiladi |
|---|---|
| `setup` | Wine engine'ni yuklaydi (SHA-256 tekshiriladi), Windows prefix yaratadi, Steam'ni o'rnatadi va grafika marshrutlarini sozlaydi. Qayta ishga tushirish xavfsiz. |
| `play [opsiyalar]` | CS2 ni Steam orqali ishga tushiradi, Steam oynasi yashirin qoladi. CS2 o'rnatilmagan bo'lsa, Steam'ning o'rnatish oynasini ochadi. Qo'shimcha opsiyalar CS2 ga uzatiladi. |
| `steam` | Steam oynasini ochadi (sozlamalar, do'stlar, yangilanishlar). |
| `stop` | Steam, CS2 va shu prefix'dagi barcha Wine jarayonlarini to'xtatadi. |
| `status` | Nima o'rnatilganini ko'rsatadi. |

Ilovada xuddi shu amallar tugma ko'rinishida. Tugmalar joriy holatga qarab yoqiladi yoki o'chadi, ikki marta bosish o'yinni ikki marta ochmaydi, o'yin paytida to'xtatish tasdiq so'raydi, setup ketayotganda chiqish ham avval so'raydi.

<p align="center"><img src="docs/images/ingame.jpg" width="720" alt="CS2 MacBook Pro M1 Pro'da"></p>

## Qanday ishlaydi

<p align="center"><img src="docs/images/architecture.svg" width="680" alt="Arxitektura: cs2.exe DXMT orqali, Steam oynasi DXVK va MoltenVK orqali Metal'ga chiziladi"></p>

- **Rosetta 2** x86_64 kodini ARM64 ga tarjima qiladi.
- **Wine 11.19** Windows API'ni amalga oshiradi. Build [Whisky engine](https://github.com/frankea/Whisky) (v4.8.11) dan olingan, u CrossOver'ning Wine manba kodiga asoslangan.
- **cs2.exe** **DXMT** orqali chiziladi (Direct3D 11 → Metal).
- **Steam oynasi** (`steamwebhelper.exe`, Chromium) DXMT'da chizila olmaydi, shuning uchun **DXVK → MoltenVK → Metal** yo'lidan foydalanadi.
- Marshrut har jarayon uchun alohida: Wine `AppDefaults` DLL override'lari. DXMT DLL'lari `cs2.exe` yonida, DXVK DLL'lari `system32` ichida turadi.
- `ROSETTA_ADVERTISE_AVX=1` CS2 ga AVX kod yo'llarini ishlatishga imkon beradi. Sinovda FPS taxminan 15% oshdi.
- DXMT shader keshini saqlaydi, shuning uchun birinchi smoke yoki molotovdagi qotish faqat bir marta bo'ladi.

Hammasi `~/Library/Application Support/cs2InMac` ichida saqlanadi. To'liq o'chirish uchun shu papkani o'chirish kifoya.

## Tezlik

MacBook Pro M1 Pro (8 CPU / 14 GPU yadro, 16 GB RAM), 1512×982, barcha sozlamalar Low, botlar bilan mashq:

| Holat | FPS |
|---|---|
| Tinch | 70–80 |
| Qizg'in jang (smoke, molotov) | taxminan 30–40 gacha tushadi (AVX o'zgarishidan oldin o'lchangan) |

GPU yuklamasi taxminan 80% bo'ldi va 1 soat 45 daqiqalik seansda qizib sekinlashish kuzatilmadi. Cheklov tarjima qatlamlarida, shuning uchun native darajadagi tezlikni kutma.

## Ogohlantirishlar

- **Aloqa yo'q.** Counter-Strike, Steam va VAC Valve Corporation'ning savdo belgilari. Apple, Mac, Metal va Rosetta Apple Inc.'ning savdo belgilari. Bu loyiha ikkala kompaniya bilan ham bog'liq emas.
- **VAC.** Launcher CS2 ning o'z fayllari va xotirasiga tegmaydi va `-insecure` ishlatmaydi. U faqat DXMT'ning `d3d11.dll`, `dxgi.dll` va `d3d10core.dll` fayllarini `game/bin/win64` ichiga qo'shadi, chunki Wine DXMT'ni faqat `cs2.exe` ga shu yo'l bilan beradi. O'zgartirilmagan CS2 ni Wine orqali o'ynash odatda kam xavfli deb hisoblanadi, lekin Valve kafolat bermaydi. Inventaring qimmat bo'lsa, shu xavfni hisobga ol.
- **FACEIT** va boshqa kernel darajasidagi anti-cheat'lar Wine'da ishlamaydi.
- **Faqat bitta kompyuterda sinalgan:** MacBook Pro M1 Pro, macOS 27. Boshqa Mac va macOS versiyalari sinalmagan. Natijalaringni Issues'da yozib qoldir.
- **Rosetta 2 ning kelajagi.** Apple macOS 27 dan keyin Rosetta 2 faqat ba'zi eski o'yinlar uchun qolishini e'lon qilgan. Bu loyiha unga tayanadi.
- **Steam'ga kirish** Wine prefix ichida, xuddi Windows'dagidek bo'ladi. Launcher login va parolingni ko'rmaydi. `setup` faqat ikkita fayl yuklaydi: GitHub'dan Wine engine (SHA-256 qotirilgan) va Valve CDN'idan `SteamSetup.exe`.
- **Kafolat yo'q.** [LICENSE](LICENSE)ga qara.

## Muammolar va yechimlar

| Muammo | Yechim |
|---|---|
| Steam "Update complete, launching Steam…" da qotib qoldi | `./cs2inmac stop`, keyin `./cs2inmac play` |
| Steam oynasi qizil tugma bilan yopilganda qotib qoldi | `./cs2inmac stop`. Steam'ni `stop` (yoki ilovadagi To'xtatish tugmasi) bilan yop |
| Birinchi smoke yoki molotovda qotish | Shader kompilyatsiyasi. Bir marta bo'ladi, keyin keshdan olinadi |
| Boshqa muammo | `./cs2inmac status`, loglar `~/Library/Application Support/cs2InMac/logs` ichida |

## Loyiha tuzilishi

```
cs2inmac            launcher skript (bash)
app/CS2InMac.swift  skript ustidagi SwiftUI ilova
app/build.sh        app/build/CS2InMac.app va release zip'ini yig'adi (Xcode shart emas)
docs/research.md    loyihadan oldingi tahlil
```

## Minnatdorchilik

- [Wine](https://www.winehq.org) va CodeWeavers'ning [CrossOver](https://www.codeweavers.com/crossover) manba kodi
- frankea'ning [Whisky engine](https://github.com/frankea/Whisky)i: tayyor Wine + DXMT + DXVK to'plami
- [DXMT](https://github.com/3Shain/dxmt), [DXVK](https://github.com/doitsujin/dxvk), [MoltenVK](https://github.com/KhronosGroup/MoltenVK)
- Har jarayon uchun alohida Direct3D marshruti g'oyasi: [Vaelos / rawr-silicon](https://github.com/0xzcr/rawr-silicon)
- `-no-cef-sandbox`, Steam orqali ishga tushirish va VAC haqidagi eslatmalar: [cs2-apple-silicon](https://github.com/piwas-21/cs2-apple-silicon) (hujjatlaridagi g'oyalar, kod ko'chirilmagan)

## Litsenziya

[MIT](LICENSE). U faqat shu repodagi kodga taalluqli. Wine, DXMT, DXVK, MoltenVK va Steam o'z litsenziyalarida qoladi. Ular bu repoda yo'q, `setup` ularni rasmiy manbalardan yuklaydi.
