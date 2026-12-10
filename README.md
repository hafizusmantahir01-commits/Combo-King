# Combo King (Flutter)

**Combo banao, King bano!** Candy Pop theme wali block puzzle game. Yeh Android, iOS aur Web teeno par chalti hai.

## Is version (v0.1) mein kya hai

- 8x8 grid aur 3 pieces. Pieces drag kar ke ya tap kar ke rakh sakte hain (pehle piece par tap, phir grid par).
- Touch par piece ungli se upar chalta hai, aur rakhne se pehle saaya (preview) dikhta hai. Jo line saaf hogi woh pehle se chamakti hai.
- Scoring, combo (har 3 moves mein line saaf karo to combo chalta rehta hai), KING! popup, Perfect Clear bonus.
- Hold slot, Undo (3), Bomb, Shuffle. Yeh khatam ho jayein to coins se khareede ja sakte hain.
- Danger warning (laal border aur vibration) aur game over se pehle Rescue screen.
- Surprise events: Time bomb, Sunehri line, Lucky star.
- Fair spawn: kam az kam ek piece hamesha fit hota hai. 3 games lagataar haarne par game chupke se aasan pieces deti hai.
- Pehli game ka tutorial, daily streak, best score, coins, auto save.
- Settings: Awaaz, Vibration, Candy Night (dark mode), Colorblind mode.

## Chalane ka tareeqa

**Zaroorat:** Flutter 3.22 ya naya ([flutter.dev](https://docs.flutter.dev/get-started/install)).

1. Zip ko extract karein aur folder mein jayein:
   ```
   cd combo_king
   ```
2. Android, iOS aur Web ke folders banayein. Yeh command aap ki `lib` files ko nahi chhedti, sirf jo folders nahi hain woh banati hai:
   ```
   flutter create --platforms=android,ios,web --org com.comboking --project-name combo_king .
   ```
3. Packages install karein:
   ```
   flutter pub get
   ```
4. Chalayein:
   ```
   flutter run -d chrome      # Web
   flutter run -d android     # Android phone ya emulator
   flutter run -d ios         # iPhone ya simulator (sirf Mac par)
   ```

## Ek zaroori setting (Android)

Release app mein Baloo 2 font internet se aata hai. Is ke liye `android/app/src/main/AndroidManifest.xml` mein `<application` se upar yeh line add karein:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Internet na ho to game normal font ke saath chalti rehti hai.

## Release build

```
flutter build apk --release        # Android APK
flutter build appbundle --release  # Play Store ke liye (.aab)
flutter build web --release        # Web (build/web folder)
flutter build ios --release        # iOS (Mac + Xcode chahiye)
```

## Files ka naqsha

| File | Kaam |
| --- | --- |
| `lib/main.dart` | App shuru hoti hai, theme aur font |
| `lib/theme.dart` | Candy Pop aur Candy Night ke saare rang |
| `lib/game/shapes.dart` | Pieces ki shapes aur rotations |
| `lib/game/game_state.dart` | Saari game logic: scoring, combo, events, undo, bomb, save |
| `lib/screens/home_screen.dart` | Home screen aur logo |
| `lib/screens/game_screen.dart` | Game screen, drag and drop, Rescue, Pause, Game over |
| `lib/widgets/cells.dart` | Block, piece, buttons aur settings toggles |
| `lib/services/storage.dart` | Best score, coins, streak, settings aur save |
| `lib/services/feedback.dart` | Awaaz aur vibration |
| `assets/sfx/` | Sound effects |

## Agle features (plan ke mutabiq)

- Same pieces challenge (WhatsApp par dost ko challenge)
- Cricket mode
- Boss block event
- Zen mode aur Daily puzzle
- Hint aur Rotate token
- Shop aur themes
- Mohalla banao
- Live duel
- Asal reward ads (AdMob). Abhi Rescue ka "Muft mauqa" button bina ad ke kaam karta hai. Code mein `TODO` likha hai jahan ad lagana hai.
