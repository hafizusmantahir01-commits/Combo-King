import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything saved on the device: scores, coins, power-ups, themes, progress and settings.
class Store {
  static late SharedPreferences p;

  static Future<void> init() async {
    p = await SharedPreferences.getInstance();
    settings.load();
  }

  static int geti(String k) => p.getInt(k) ?? 0;
  static void seti(String k, int v) => p.setInt(k, v);
  static void addi(String k, int by) => p.setInt(k, geti(k) + by);
  static String? gets(String k) => p.getString(k);
  static void sets(String k, String v) => p.setString(k, v);
  static bool getb(String k) => p.getBool(k) ?? false;
  static void setb(String k, bool v) => p.setBool(k, v);
  static List<String> getl(String k) => p.getStringList(k) ?? const [];
  static void setl(String k, List<String> v) => p.setStringList(k, v);

  /// Classic best score (kept under the old key so existing records stay).
  static int get best => geti('best');
  static set best(int v) => seti('best', v);

  static int get coins => geti('coins');
  static set coins(int v) => seti('coins', v < 0 ? 0 : v);

  /// Games lost in a row. At 3 or more the game quietly deals friendlier pieces.
  static int get loss => geti('loss');
  static set loss(int v) => seti('loss', v);

  static bool get tutDone => getb('tut');
  static set tutDone(bool v) => setb('tut', v);

  static String get name => gets('name') ?? '';
  static set name(String v) => sets('name', v);

  static String? get save => gets('save2');
  static set save(String? v) {
    if (v == null) {
      p.remove('save2');
    } else {
      p.setString('save2', v);
    }
  }

  // ---- power-ups bought in the shop or won from rewards ----
  static int inv(String kind) => geti('inv_$kind'); // undo, bomb, shuf, hint
  static void addInv(String kind, int n) => addi('inv_$kind', n);
  static bool useInv(String kind) {
    if (inv(kind) <= 0) return false;
    addi('inv_$kind', -1);
    return true;
  }

  // ---- themes ----
  static String get themeId => gets('theme') ?? 'royal';
  static set themeId(String v) => sets('theme', v);
  static List<String> get ownedThemes => {'royal', ...getl('themesOwned')}.toList();
  static void ownTheme(String id) => setl('themesOwned', {...getl('themesOwned'), id}.toList());

  // ---- lifetime stats ----
  static int get games => geti('st_games');
  static int get lines => geti('st_lines');
  static int get bestCombo => geti('st_combo');
  static int get perfects => geti('st_perfect');

  static void addGame({required int lines, required int combo, required int perfects}) {
    addi('st_games', 1);
    addi('st_lines', lines);
    if (combo > bestCombo) seti('st_combo', combo);
    addi('st_perfect', perfects);
  }
}

/// Local calendar day helpers.
String dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
int dayNumber(DateTime d) => DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(2020, 1, 1)).inDays;
int get today => dayNumber(DateTime.now());

final AppSettings settings = AppSettings();

class AppSettings extends ChangeNotifier {
  bool snd = true;
  bool music = true;
  bool vib = true;
  bool night = false;
  bool cb = false;

  void load() {
    snd = Store.p.getBool('snd') ?? true;
    music = Store.p.getBool('music') ?? true;
    vib = Store.p.getBool('vib') ?? true;
    night = Store.p.getBool('night') ?? false;
    cb = Store.p.getBool('cb') ?? false;
  }

  bool value(String k) {
    switch (k) {
      case 'snd':
        return snd;
      case 'music':
        return music;
      case 'vib':
        return vib;
      case 'night':
        return night;
      default:
        return cb;
    }
  }

  void toggle(String k) {
    switch (k) {
      case 'snd':
        snd = !snd;
        break;
      case 'music':
        music = !music;
        break;
      case 'vib':
        vib = !vib;
        break;
      case 'night':
        night = !night;
        break;
      default:
        cb = !cb;
    }
    Store.p.setBool(k, value(k));
    notifyListeners();
  }
}
