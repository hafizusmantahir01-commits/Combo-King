# Combo King v1.1 (Flutter)

## v1.1 mein kya naya hai

- **Daily streak:** roz 10 lines saaf karne se streak barhti hai. Saath mein 7 din ka reward calendar hai: Din 1 par 20 coins, aur Din 7 par bada sandooq (150 coins + Undo, Bomb aur Shuffle). Ek din chhoot jaye to streak 50 coins de kar, ya ad dekh kar, bachai ja sakti hai.
- **Shop aur themes:** 5 themes hain: Royal Gems (muft), Candy Pop, Deep Ocean, Neon Night aur Golden Sunset. Saath mein Undo, Bomb, Shuffle aur Hint ke packs. Roz 5 baar ad dekh kar muft coins bhi milte hain.
- **Daily missions:** roz 3 naye chhote kaam milte hain, har ek ke 25 coins, aur teeno poore karne par 50 coins bonus.
- **Achievements:** 18 badges hain, aur har badge par coins milte hain.
- **Naye modes:**
  - **Zen:** game over nahi hota, board bhar jaye to khud saaf ho jata hai.
  - **Daily challenge:** sab ke liye ek jaise pieces, aur 1,500 score par 40 coins.
  - **Time Rush:** 90 second, aur har line par +2 second.
- **Hint button:** best jagah chamak kar dikhati hai. Har game mein 2 muft hain.
- **Background music:** settings mein Music on/off alag hai.
- **Reward ads (AdMob):** Rescue ka "Free chance", "Double coins", streak bachana aur shop ke free coins. Europe ke liye consent form bhi hai, aur Settings mein "Ad privacy options".
- **Battery ki bachat:** jab kuch hil nahi raha hota to animation ruk jati hai. App background mein jaye to music band hoti hai aur game khud Pause ho jata hai.



## v1.0: Play Store ke liye tayyar

- **Back button ka raasta:**
  - Game mein back dabane se game save hota hai aur Home aata hai.
  - Home par back dabane se "Leave Combo King?" popup aata hai, phir app band hoti hai.
  - Agar koi popup khula ho to back pehle use band karta hai.
- **Settings → Contact us:** email app khulti hai, aur "To" mein innovexa.technologies01@gmail.com pehle se likha hota hai.
- **Settings → Privacy policy:** poori policy app ke andar khulti hai.
- **Release signing:** `android_signing.ps1` script JKS key, key.properties aur release signing set karti hai.
- Version 1.0.0 (build 1).
- Poore release ke steps, testing checklist aur git remote badalne ka tareeqa `RELEASE_GUIDE.md` mein hain.



## v0.5 mein kya naya hai

- **Splash screen:** app khulte hi 3D logo animation chalti hai. Chaar gem blocks ghoomte hue girte hain, taj upar aa kar baithta hai, sitare chamakte hain, aur "COMBO KING" ubhar kar aata hai. Screen par tap karne se animation skip ho jati hai.
- **Invite / Challenge a friend hata diya** (share_plus package bhi hata diya, is liye Kotlin wala warning bhi khatam).
- **Combo ab score ke upar nahi aata.** Score ke neeche alag patti mein "COMBO x3" dikhta hai. Saath mein 3 dots hain jo batate hain ke combo tootne se pehle kitni moves baaqi hain.
- **Game ke beech NEW BEST!:** jab aap apna purana record cross karte hain to foran celebration hoti hai.
- **Record par confetti:** naya best score bane to game over par rangeen confetti girta hai.
- **Tutorial mein haath ka ishara:** pehli game mein ek haath piece ko ghaseet kar jagah tak le jata dikhata hai.
- **Daily gift:** roz pehli baar app kholne par muft coins milte hain. Lagataar din khelne par gift barhta hai (10 se 40 coins tak).
- Game over screen saaf kar di: Play again aur Home.


## v0.4: bada board, balanced screen, final logo

- Board ab poori screen ki chaurai par hai, aur blocks pehle se kaafi bade hain.
- Upar ka hissa chhota kar diya gaya hai. Ab ek line mein Pause, Best, coins aur streak hain, aur us ke neeche score.
- Hold slot ab baaqi teen slots ke barabar hai.
- Event ka banner board ke upar wale kinare par aata hai, is liye alag jagah nahi leta.
- Final naam **Combo King** hai, aur final logo mein taj (crown) ke neeche chaar 3D gem blocks hain (`assets/brand/`).
- App icon Android, iOS aur Web teeno ke liye `flutter_launcher_icons` se banta hai, aur launch screen `flutter_native_splash` se.

### Ek command se poora setup (Windows)

`combo_king` folder mein yeh chalayein:

```
powershell -ExecutionPolicy Bypass -File .\setup.ps1
flutter build apk --release
```

`setup.ps1` yeh kaam khud karta hai:
- Android, iOS aur Web ke folders banata hai (agar pehle se na hon).
- Packages install karta hai.
- App ka naam har jagah "Combo King" rakhta hai.
- Android mein internet permission daalta hai.
- App icon banata hai.


**Build combos. Rule the board.** Ek block puzzle game jo Android, iOS aur Web teeno par chalti hai.

## v0.3: naya 3D design (Block Blast style)

- Gehra royal blue background, aur 3D frame wala board jis ke khane andar dabe hue lagte hain.
- Har block 3D jewel jaisa hai: upar aur baayein kinara roshan, neeche aur daayein saya, aur chamak.
- Drag karte waqt piece ungli se upar uthta hai aur board par us ka saya girta hai. Jo lines saaf hongi woh pehle se piece ke rang mein chamakti hain.
- Line saaf hone par blocks chamak kar toot jate hain, 3D tukde udte hain, aur screen hilti hai.
- KING!, GREAT! aur PERFECT! bade sunehre 3D huroof mein aate hain.
- Dabne wale 3D buttons, power-up orbs, aur sunehre badge wale popups.
- Fonts: Lilita One (numbers aur titles) aur Nunito (baaqi text).

## v0.2 mein kya aaya tha

**Naya professional design**
- Asli glossy icons (coin, crown, bomb, undo, shuffle, trophy, flame...). Yeh `assets/icons/` mein SVG files hain.
- Line saaf hone par sparkles (particles), piece rakhne par bounce, aur KING! / PERFECT! popups.
- 3D candy buttons, glass cards, aur bottom sheets.
- Game ka saara text English mein hai.


**Baaqi**
- Settings sheet: naam, Sound, Vibration, Night mode, Colorblind mode.
- Stats: games, best score, lines, best combo, perfect clears, day streak.

## Chalane ka tareeqa

Purana `combo_king` folder delete kar ke yeh naya wala use karein.

```
cd combo_king
flutter create --platforms=android,ios,web --org com.comboking --project-name combo_king .
flutter pub get
flutter run -d chrome
```

Phone par chalane ke liye `-d chrome` ki jagah `-d android` ya `-d ios` likhein.

## Android ki zaroori setting

Fonts (Lilita One aur Nunito) internet se aate hain. Is liye `android/app/src/main/AndroidManifest.xml` mein `<application` se upar yeh line add karein:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

## Release build

```
flutter build apk --release        # Android APK
flutter build appbundle --release  # Play Store (.aab)
flutter build web --release        # Web
flutter build ios --release        # iOS (Mac + Xcode)
```

## Files ka naqsha

| File | Kaam |
| --- | --- |
| `lib/main.dart` | App start aur font |
| `lib/screens/splash_screen.dart` | 3D logo animation (splash) |
| `lib/widgets/confetti.dart` | Naye record par confetti |
| `lib/util.dart` | Numbers ko 1,234 ki shakal mein likhna |
| `lib/config.dart` | App ka version |
| `lib/theme.dart` | Saare colors |
| `lib/game/game_state.dart` | Game logic: seed, scoring, combo, events, power-ups, save |
| `lib/game/shapes.dart` | Pieces ki shapes |
| `lib/screens/home_screen.dart` | Home screen |
| `lib/screens/game_screen.dart` | Game screen: board aur tray ki canvas drawing, drag and drop, tukde, popups |
| `lib/widgets/block_painter.dart` | 3D blocks ki drawing |
| `lib/widgets/ui.dart` | Buttons, cards, icons, settings, stats |
| `assets/icons/` | Glossy SVG icons |
| `assets/sfx/` | Sound effects |

## Abhi kya baaqi hai

- **Asli ads:** "Free chance" button abhi bina ad ke kaam karta hai. Code mein `TODO(ads)` likha hai, wahan AdMob ka rewarded ad lagana hai.
- **Online leaderboard:** dosto ke saare scores ek list mein dekhne ke liye server (jaise Firebase) chahiye. Yeh agle version mein aa sakta hai.
- **Baaqi modes:** Cricket mode, Daily puzzle aur Boss block.
