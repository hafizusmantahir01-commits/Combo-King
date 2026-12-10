import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Har cheez jo phone mein save hoti hai: best score, coins, streak, settings aur adhoori game.
class Store {
  static late SharedPreferences p;

  static Future<void> init() async {
    p = await SharedPreferences.getInstance();
    settings.load();
  }

  static int get best => p.getInt('best') ?? 0;
  static set best(int v) => p.setInt('best', v);

  static int get coins => p.getInt('coins') ?? 0;
  static set coins(int v) => p.setInt('coins', v);

  /// Lagataar kitni games kharab gayi. 3 ya zyada ho to game chupke se aasan pieces deti hai.
  static int get loss => p.getInt('loss') ?? 0;
  static set loss(int v) => p.setInt('loss', v);

  static bool get tutDone => p.getBool('tut') ?? false;
  static set tutDone(bool v) => p.setBool('tut', v);

  static String? get save => p.getString('save');
  static set save(String? v) {
    if (v == null) {
      p.remove('save');
    } else {
      p.setString('save', v);
    }
  }

  static String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';

  /// Daily streak: aaj pehli baar khela to streak barhti hai, ek din chhoota to 1 se shuru.
  static int bumpStreak() {
    final now = DateTime.now();
    final today = _key(now);
    final yesterday = _key(now.subtract(const Duration(days: 1)));
    final last = p.getString('streakLast') ?? '';
    var n = p.getInt('streakN') ?? 0;
    if (last != today) {
      n = last == yesterday ? n + 1 : 1;
      p.setString('streakLast', today);
      p.setInt('streakN', n);
    }
    return n;
  }
}

final AppSettings settings = AppSettings();

class AppSettings extends ChangeNotifier {
  bool snd = true;
  bool vib = true;
  bool night = false;
  bool cb = false;

  void load() {
    snd = Store.p.getBool('snd') ?? true;
    vib = Store.p.getBool('vib') ?? true;
    night = Store.p.getBool('night') ?? false;
    cb = Store.p.getBool('cb') ?? false;
  }

  bool value(String k) {
    switch (k) {
      case 'snd':
        return snd;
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
