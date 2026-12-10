# Combo King: Play Store release guide

Saare commands `E:\Projects\Combo-King\combo_king` folder mein PowerShell par chalane hain.

---

## 1. Pehli baar setup

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

Yeh script yeh kaam karti hai:
- App ka naam "Combo King" set karti hai.
- App icon aur launch screen banati hai.
- Internet permission daalti hai.
- Email kholne ki ijazat daalti hai, taake Contact us wala button kaam kare.

---

## 1b. AdMob (ads) set karna

Abhi app mein Google ke **TEST** ad ids lage hain. In se sirf "Test Ad" dikhta hai, aur in se kamai nahi hoti. Testing ke liye yeh bilkul theek hain.

Play Store par daalne se pehle yeh karein:
1. https://admob.google.com par account banayein, aur **Apps → Add app** se Android app add karein.
2. **Ad units → Add ad unit → Rewarded** banayein.
3. Do ids milengi:
   - **App ID**, jaise `ca-app-pub-1234...~5678`
   - **Ad unit ID**, jaise `ca-app-pub-1234.../9012`
4. App ID ko `setup.ps1` ki line `$AdmobAndroidAppId = '...'` mein daalein, phir setup dobara chalayein.
5. Ad unit ID ko `lib\config.dart` ki line `kRewardedAndroid` mein daalein.
6. AdMob mein **Privacy & messaging → GDPR** ka message banayein. Isi se Europe ke users ko consent form dikhega.
7. Apne phone par asli ads par kabhi click na karein, warna AdMob account band ho sakta hai. Testing hamesha test ids se karein.

---

## 2. JKS key aur key.properties (sirf ek baar)

```powershell
powershell -ExecutionPolicy Bypass -File .\android_signing.ps1
```

1. `keytool` aap se ek password maangega. Mazboot password rakhein aur **likh kar rakh lein**.
2. Phir woh naam, company aur shehar poochega. Misal ke taur par:
   - Name: Innovexa Technologies
   - Org: Innovexa Technologies
   - City: Lahore
   - Country code: PK
3. Aakhir mein "yes" likhein.
4. "key password" poochay to **Enter** dabayein, taake dono password ek hi rahen.
5. Script password dobara maangegi, taake `key.properties` likh sake.

**Yeh files bante hain:**

| File | Kahan | Kaam |
| --- | --- | --- |
| `combo-king-upload.jks` | `C:\Users\<aap>\combo-king-upload.jks` | Aap ki upload key |
| `android\key.properties` | project ke andar | Key ka path aur password |
| `android\app\build.gradle.kts` | project ke andar | Release build ab is key se sign hoti hai |

**App ID:** script app ka package naam `com.innovexa.comboking` rakhti hai. Play Store par pehli upload ke baad yeh **kabhi nahi badal sakta**. Agar koi aur naam chahiye, to script chalane se pehle `android_signing.ps1` ki line `$AppId = ...` badal dein.

**Zaroori:** `.jks` file aur password Google Drive aur USB dono par sambhaal kar rakhein. Yeh kho gaye to Play Store par app update nahi ho sakegi. Yeh dono `.gitignore` mein hain, is liye git mein nahi jayenge.

---

## 3. Builds

| Kya chahiye | Command | File kahan milegi |
| --- | --- | --- |
| **Play Store upload (final)** | `flutter build appbundle --release` | `build\app\outputs\bundle\release\app-release.aab` |
| **Signed APK (final, release key se)** | `flutter build apk --release` | `build\app\outputs\flutter-apk\app-release.apk` |
| **Testing APK (debug key se, store ke liye nahi)** | `flutter build apk --debug` | `build\app\outputs\flutter-apk\app-debug.apk` |

- Step 2 ke baad `--release` wali builds apni release key se signed hoti hain.
- Step 2 se pehle release APK bhi sirf debug key se signed hoti hai, aur Play Store use qubool nahi karta.
- Play Store par hamesha **.aab** upload karein.

Check karne ke liye ke APK aap ki key se signed hai:
```powershell
& "$env:LOCALAPPDATA\Android\Sdk\build-tools\36.0.0\apksigner.bat" verify --print-certs build\app\outputs\flutter-apk\app-release.apk
```
Output mein `CN=Innovexa Technologies` (ya jo naam aap ne diya) nazar aana chahiye.

**Har nayi update par** `pubspec.yaml` mein `version: 1.0.0+1` ka aakhri number barhayein (`+2`, `+3`...), warna Play Store upload qubool nahi karega.

---

## 4. Privacy policy ka link

Play Store ko ek public link chahiye. Page tayyar hai: `store/privacy_policy.html`.

**Sab se aasan tareeqa (GitHub Pages, muft):**
1. GitHub par naya **public** repository banayein, jaise `combo-king-privacy`.
2. `privacy_policy.html` upload karein aur us ka naam `index.html` rakhein.
3. Repository mein **Settings → Pages → Branch: main → Save** karein.
4. Kuch minute baad link milega: `https://<aap-ka-username>.github.io/combo-king-privacy/`
5. Yahi link Play Console mein **App content → Privacy policy** mein daal dein.

App ke andar bhi privacy policy **Settings → Privacy policy** par khulti hai, internet ke baghair.

**Delete account:** Combo King mein login ya sign up nahi hai, is liye "delete account" page ki zaroorat nahi.

**Data Safety:** ab app mein AdMob ads hain, is liye form mein "Yes, data collect hota hai" chunein. Kaun se data types chunne hain, yeh `store_listing.txt` mein likha hai. Privacy policy (app ke andar aur HTML dono) ads ke hisaab se update ho chuki hai. GitHub Pages par bhi naya `privacy_policy.html` upload kar dein.

---

## 5. Repository ka link badalna (.git\config)

Repository ka link `.git\config` file mein hota hai. Use haath se edit karne ke bajaye yeh command use karein:

```powershell
git remote -v                                   # abhi wala link dekhein
git remote set-url origin https://github.com/<naya-account>/<naya-repo>.git
git remote -v                                   # naya link confirm karein
git push -u origin main
```

Agar remote pehle se hai hi nahi:
```powershell
git remote add origin https://github.com/<account>/<repo>.git
```

Push karne se pehle check karein ke `key.properties` aur `.jks` list mein nahi hain:
```powershell
git status
```

---

## 6. Testing checklist (har release se pehle)

Phone par **release APK** install karein aur har cheez tick karein.

**Navigation (Android back button)**
- [ ] Splash par back dabane se kuch nahi hota, animation chalti rehti hai.
- [ ] Splash par tap karne se animation skip ho kar Home aata hai.
- [ ] Home par back dabane se "Leave Combo King?" popup aata hai.
  - [ ] "Keep playing" dabane se popup band hota hai.
  - [ ] "Exit" dabane se app band hoti hai.
- [ ] Home par daily gift ka popup khula ho to back dabane se sirf popup band hota hai.
- [ ] Game mein back dabane se game save hota hai aur Home aata hai, aur Home par "Continue" dikhta hai.
- [ ] Game mein Pause khula ho to back dabane se sirf Pause band hota hai.
- [ ] Bomb ka nishana lene wala mode on ho to back dabane se woh mode band hota hai.
- [ ] Game over screen par back dabane se Home aata hai.
- [ ] Settings sheet khuli ho to back dabane se sheet band hoti hai.
- [ ] Privacy policy screen par back dabane se Settings wapas aata hai.

**Naye features (v1.1)**
- [ ] Home par streak card dikhta hai, aur 10 lines saaf karne ke baad "Reward ready" aata hai. Claim karne par coins milte hain.
- [ ] Missions: progress barhti hai, aur Claim karne par coins milte hain.
- [ ] Achievements ka banner game ke upar aata hai, aur Achievements sheet mein tick lag jata hai.
- [ ] Shop: theme khareedne aur "Use" karne se board aur background ka rang badalta hai. Power-up packs khareede ja sakte hain.
- [ ] Zen mein board bharne par game over nahi hota, board khud saaf ho jata hai.
- [ ] Daily mein 1,500 score par bonus milta hai.
- [ ] Time Rush mein timer ghat'ta hai, line par time barhta hai, aur 0 par game khatam hoti hai.
- [ ] Hint dabane par best jagah sunehri chamakti hai.
- [ ] Music on/off kaam karta hai, aur app background mein jaye to music ruk jati hai.
- [ ] Ads (test): Free chance, Double coins, Shop ke free coins aur streak bachana. Har jagah "Test Ad" chalta hai aur reward milta hai.
- [ ] App background mein bhej kar wapas laayein: game Pause par hona chahiye.

**Gameplay**
- [ ] Drag karne par piece ungli se upar rehta hai, aur us ka saaya aur chamakti lines theek jagah dikhti hain.
- [ ] Tap karne wala tareeqa kaam karta hai: pehle piece par tap, phir board par tap.
- [ ] Line saaf hoti hai aur tukde udte hain.
- [ ] Score barhta hai, aur combo patti score ke neeche aati hai, score ke upar nahi.
- [ ] Hold mein piece rakhna aur wapas nikalna dono kaam karte hain.
- [ ] Undo, Bomb aur Shuffle teeno kaam karte hain. Khatam ho jayein to coins se khareede jate hain.
- [ ] Time bomb, Golden line aur Lucky star events aate hain.
- [ ] Koi piece fit na ho to Rescue screen aati hai.
- [ ] Naya record banne par NEW BEST aata hai, aur game over par confetti girta hai.

**Doosri cheezen**
- [ ] Settings mein Sound, Vibration aur Colorblind on/off theek kaam karte hain.
- [ ] Contact us dabane se email app khulti hai, aur "To" mein innovexa.technologies01@gmail.com hota hai.
- [ ] App band kar ke dobara kholne par adhoori game "Continue" se wapas aati hai.
- [ ] Airplane mode mein bhi game chalti hai.
- [ ] Chhote phone aur bade phone dono par screen ka koi hissa nahi katta.
- [ ] Phone ki home screen par icon aur naam "Combo King" theek dikhte hain.

---

## 7. Play Console mein upload

1. **Create app** karein: naam Combo King, Game, Free.
2. **Main store listing** mein yeh daalein:
   - `store_listing.txt` se naam aur descriptions
   - `app_icon_512.png`
   - `feature_graphic_1024x500.png`
   - 5 phone screenshots
3. **App content** mein yeh bharein: Privacy policy link, Data safety, Content rating aur Target audience. Jawab `store_listing.txt` mein hain.
4. **Testing → Internal testing** mein `.aab` upload karein, aur apne aap ko tester bana kar phone par check karein.
5. Sab theek ho to **Production** mein release karein.

**Note:** agar Play developer account **personal** hai (company wala nahi) aur naya bana hai, to Google pehle **Closed testing** maangta hai. Is mein kam az kam 12 testers 14 din tak app chalate hain, aur us ke baad hi Production ka button khulta hai. Company (organization) account par yeh shart nahi hoti.
