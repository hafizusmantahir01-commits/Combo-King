import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';

import '../services/feedback.dart';
import '../services/storage.dart';
import 'shapes.dart';

int basePoints(int lines) {
  if (lines <= 0) return 0;
  if (lines == 1) return 10;
  if (lines == 2) return 30;
  if (lines == 3) return 60;
  return 100 + 40 * (lines - 4);
}

enum GameEventType { fx, toast, rescue }

class GameEvent {
  final GameEventType type;
  final String text;
  final Color color;
  final double size;
  const GameEvent(this.type, [this.text = '', this.color = const Color(0xFFF03E8C), this.size = 34]);
}

/// Piece rakhne se pehle ka preview: kahan aayega aur kaunsi lines saaf hongi.
class Preview {
  final Set<int> cells;
  final Set<int> glow;
  final bool ok;
  final int k;
  final int r;
  final int c;
  const Preview(this.cells, this.glow, this.ok, this.k, this.r, this.c);
}

class GameState extends ChangeNotifier {
  final Random rng = Random();

  List<int> g = List.filled(64, 0);
  List<Piece?> tray = [null, null, null];
  Piece? hold;
  int score = 0;
  int combo = 0;
  int grace = 0;
  int coins = Store.coins;
  int undo = 3;
  int bombs = 1;
  int shuf = 1;
  int ad = 1;
  int nextEv = 400;

  // Surprise events
  int? bombI;
  int bombN = 0;
  int? goldR;
  int goldN = 0;

  Map<int, int> popping = {};
  int popId = 0;
  List<String> hist = [];
  bool bombMode = false;
  bool ended = false;
  bool tutorial = false;

  final StreamController<GameEvent> _ev = StreamController<GameEvent>.broadcast();
  Stream<GameEvent> get events => _ev.stream;
  Timer? _popT;
  Timer? _chkT;

  void _emit(GameEventType t, [String text = '', Color color = const Color(0xFFF03E8C), double size = 34]) {
    if (!_ev.isClosed) _ev.add(GameEvent(t, text, color, size));
  }

  void _toast(String t) => _emit(GameEventType.toast, t);
  void _fx(String t, Color c, [double size = 34]) => _emit(GameEventType.fx, t, c, size);

  // ---------------- basic checks ----------------

  bool fits(Piece p, int r, int c) {
    for (final cell in p.shape.cells) {
      final rr = r + cell[0];
      final cc = c + cell[1];
      if (rr < 0 || cc < 0 || rr > 7 || cc > 7 || g[rr * 8 + cc] != 0) return false;
    }
    return true;
  }

  bool fitsAny(Piece? p) {
    if (p == null) return false;
    for (var r = 0; r < 8; r++) {
      for (var c = 0; c < 8; c++) {
        if (fits(p, r, c)) return true;
      }
    }
    return false;
  }

  bool anyMove() => tray.any(fitsAny) || fitsAny(hold);

  bool get danger {
    final filled = g.where((v) => v != 0).length / 64;
    final fitN = tray.where(fitsAny).length + (fitsAny(hold) ? 1 : 0);
    final live = tray.where((x) => x != null).length;
    return filled > 0.62 || (live > 0 && fitN <= 1 && filled > 0.4);
  }

  (List<int>, List<int>) lineScan(List<int> grid) {
    final rows = <int>[];
    final cols = <int>[];
    for (var r = 0; r < 8; r++) {
      var full = true;
      for (var c = 0; c < 8; c++) {
        if (grid[r * 8 + c] == 0) {
          full = false;
          break;
        }
      }
      if (full) rows.add(r);
    }
    for (var c = 0; c < 8; c++) {
      var full = true;
      for (var r = 0; r < 8; r++) {
        if (grid[r * 8 + c] == 0) {
          full = false;
          break;
        }
      }
      if (full) cols.add(c);
    }
    return (rows, cols);
  }

  // ---------------- pieces ----------------

  List<int> _colors() => [1, 2, 3, 4, 5, 6]..shuffle(rng);

  /// Fair spawn: kam az kam ek piece zaroor fit ho (haarte user ko 2).
  void genSet() {
    final need = Store.loss >= 3 ? 2 : 1;
    final empty = g.every((v) => v == 0);
    for (var t = 0; t < 40; t++) {
      final ks = _colors();
      final cand = List<Piece?>.generate(3, (i) => Piece(pickShape(rng), ks[i]));
      if (empty || cand.where(fitsAny).length >= need) {
        tray = cand;
        return;
      }
    }
    final ks = _colors();
    tray = List<Piece?>.generate(3, (i) => Piece(smallShapes[rng.nextInt(smallShapes.length)], ks[i]));
  }

  void newGame({required bool tut}) {
    if (tut) {
      tutorial = true;
      const ks = [1, 4, 3, 5, 6];
      for (var c = 0; c < 5; c++) {
        g[56 + c] = ks[c];
      }
      genSet();
      final three = shapes.indexWhere((s) => s.h == 1 && s.w == 3);
      tray[0] = Piece(three, 2);
    } else {
      genSet();
    }
  }

  Preview? previewFor(Piece p, int r, int c) {
    final cells = <int>{};
    var inside = 0;
    for (final cell in p.shape.cells) {
      final rr = r + cell[0];
      final cc = c + cell[1];
      if (rr >= 0 && rr < 8 && cc >= 0 && cc < 8) {
        cells.add(rr * 8 + cc);
        inside++;
      }
    }
    if (inside == 0 || inside < p.shape.size / 2) return null;
    final ok = fits(p, r, c);
    final glow = <int>{};
    if (ok) {
      final copy = List<int>.from(g);
      for (final cell in p.shape.cells) {
        copy[(r + cell[0]) * 8 + c + cell[1]] = p.k;
      }
      final (rows, cols) = lineScan(copy);
      for (final rr in rows) {
        for (var x = 0; x < 8; x++) {
          glow.add(rr * 8 + x);
        }
      }
      for (final cc in cols) {
        for (var x = 0; x < 8; x++) {
          glow.add(x * 8 + cc);
        }
      }
      if (p.lucky) {
        for (var x = 0; x < 8; x++) {
          glow.add(r * 8 + x);
          glow.add(x * 8 + c);
        }
      }
    }
    return Preview(cells, glow, ok, p.k, r, c);
  }

  // ---------------- save / undo ----------------

  Map<String, dynamic> _core() => {
        'g': g,
        'tray': tray.map((p) => p?.toJson()).toList(),
        'hold': hold?.toJson(),
        'score': score,
        'combo': combo,
        'grace': grace,
        'coins': coins,
        'bombI': bombI,
        'bombN': bombN,
        'goldR': goldR,
        'goldN': goldN,
        'nextEv': nextEv,
      };

  void _load(Map<String, dynamic> m) {
    g = List<int>.from(m['g'] as List);
    tray = (m['tray'] as List).map((j) => Piece.fromJson(j)).toList();
    hold = Piece.fromJson(m['hold']);
    score = m['score'] as int;
    combo = m['combo'] as int;
    grace = m['grace'] as int;
    coins = m['coins'] as int;
    bombI = m['bombI'] as int?;
    bombN = m['bombN'] as int;
    goldR = m['goldR'] as int?;
    goldN = m['goldN'] as int;
    nextEv = m['nextEv'] as int;
  }

  String snap() => jsonEncode(_core());

  void _pushHist() {
    hist.add(snap());
    if (hist.length > 10) hist.removeAt(0);
  }

  void save() {
    if (ended) return;
    final m = _core();
    m['undo'] = undo;
    m['bombs'] = bombs;
    m['shuf'] = shuf;
    m['ad'] = ad;
    m['hist'] = hist.length > 3 ? hist.sublist(hist.length - 3) : hist;
    Store.save = jsonEncode(m);
  }

  static GameState? fromSave() {
    final s = Store.save;
    if (s == null) return null;
    try {
      final m = jsonDecode(s) as Map<String, dynamic>;
      final st = GameState();
      st._load(m);
      st.undo = m['undo'] as int;
      st.bombs = m['bombs'] as int;
      st.shuf = m['shuf'] as int;
      st.ad = m['ad'] as int;
      st.hist = List<String>.from(m['hist'] as List);
      return st;
    } catch (_) {
      return null;
    }
  }

  // ---------------- main move ----------------

  /// slot: 0-2 tray, -1 hold.
  bool place(int slot, int r, int c) {
    final p = slot < 0 ? hold : tray[slot];
    if (p == null || ended || !fits(p, r, c)) return false;
    _pushHist();

    for (final cell in p.shape.cells) {
      g[(r + cell[0]) * 8 + c + cell[1]] = p.k;
    }
    score += p.shape.size;
    if (slot < 0) {
      hold = null;
    } else {
      tray[slot] = null;
    }

    final (rows, cols) = lineScan(g);
    final clear = <int>{};
    for (final rr in rows) {
      for (var x = 0; x < 8; x++) {
        clear.add(rr * 8 + x);
      }
    }
    for (final cc in cols) {
      for (var x = 0; x < 8; x++) {
        clear.add(x * 8 + cc);
      }
    }
    var lines = rows.length + cols.length;
    if (p.lucky) {
      for (var x = 0; x < 8; x++) {
        clear.add(r * 8 + x);
        clear.add(x * 8 + c);
      }
      if (!rows.contains(r)) lines++;
      if (!cols.contains(c)) lines++;
      _fx('Lucky!', const Color(0xFFF08C00), 36);
    }

    final defused = bombI != null && clear.contains(bombI);
    final goldHit = goldR != null && (rows.contains(goldR) || (p.lucky && r == goldR));

    var gained = 0;
    if (lines > 0) {
      combo++;
      grace = 3; // combo tab tak chalta hai jab tak har 3 moves mein line saaf ho
      gained = basePoints(lines) * max(1, combo);
      score += gained;
      coins += lines;
    } else {
      grace--;
      if (grace <= 0) combo = 0;
    }

    popping = {};
    popId++;
    for (final i in clear) {
      if (g[i] != 0) {
        popping[i] = g[i];
        g[i] = 0;
      }
    }

    final perfect = lines > 0 && g.every((v) => v == 0);
    if (perfect) score += 300;
    if (defused) {
      bombI = null;
      bombN = 0;
      score += 100;
    }
    if (goldHit) {
      goldR = null;
      goldN = 0;
      score += 150;
      coins += 20;
    }

    // Feedback
    if (lines > 0) {
      Fb.sfx('clear${min(combo, 5)}');
      if (lines >= 3) {
        Fb.heavy();
      } else {
        Fb.medium();
      }
      if (lines >= 3 || combo >= 5) {
        _fx('KING!', const Color(0xFFF03E8C), 58);
        Fb.sfx('king');
      } else {
        _fx('+$gained', const Color(0xFFF03E8C));
      }
    } else {
      Fb.sfx('place', vol: 0.5);
      Fb.light();
    }
    if (perfect) _fx('PERFECT! +300', const Color(0xFF845EF7), 40);
    if (defused) _fx('Bomb defuse! +100', const Color(0xFF343A40), 28);
    if (goldHit) _fx('Sunehri! +20 coins', const Color(0xFFE67700), 28);

    // Events ka time chalao
    if (bombI != null) {
      bombN--;
      if (bombN <= 0) _explode();
    }
    if (goldR != null && !goldHit) {
      goldN--;
      if (goldN <= 0) {
        goldR = null;
        _toast('Sunehri line chali gayi');
      }
    }

    if (tray.every((x) => x == null)) genSet();
    if (score >= nextEv) {
      nextEv += 500;
      startEvent();
    }
    Store.coins = coins;

    if (tutorial) {
      tutorial = false;
      Store.tutDone = true;
      _toast('Shabash! Poori line bharo aur combo banao');
    }

    notifyListeners();
    _schedulePop();
    save();
    checkSoon();
    return true;
  }

  void _explode() {
    final bi = bombI!;
    final br = bi ~/ 8;
    final bc = bi % 8;
    for (var y = -1; y <= 1; y++) {
      for (var x = -1; x <= 1; x++) {
        final rr = br + y;
        final cc = bc + x;
        if (rr >= 0 && rr < 8 && cc >= 0 && cc < 8 && g[rr * 8 + cc] == 0) g[rr * 8 + cc] = 7;
      }
    }
    g[bi] = 7;
    bombI = null;
    bombN = 0;
    Fb.heavy();
    Fb.sfx('bomb');
    _toast('Bomb phat gaya! Grey blocks aa gaye');
  }

  /// Surprise events: Time bomb, Sunehri line, Lucky star.
  void startEvent() {
    final empties = <int>[
      for (var i = 0; i < 64; i++)
        if (g[i] == 0) i
    ];
    final goldRows = <int>[];
    for (var r = 0; r < 8; r++) {
      var n = 0;
      for (var c = 0; c < 8; c++) {
        if (g[r * 8 + c] != 0) n++;
      }
      if (n >= 3 && n <= 7) goldRows.add(r);
    }
    final opts = <String>['lucky'];
    if (empties.length >= 12 && bombI == null) opts.addAll(['bomb', 'bomb']);
    if (goldRows.isNotEmpty && goldR == null) opts.addAll(['gold', 'gold']);
    final e = opts[rng.nextInt(opts.length)];

    if (e == 'bomb') {
      final i = empties[rng.nextInt(empties.length)];
      bombI = i;
      bombN = 5;
      g[i] = 8;
      _fx('TIME BOMB!', const Color(0xFFE03131), 36);
      Fb.medium();
    } else if (e == 'gold') {
      goldR = goldRows[rng.nextInt(goldRows.length)];
      goldN = 3;
      _fx('SUNEHRI LINE!', const Color(0xFFE67700), 34);
    } else {
      final idx = <int>[
        for (var i = 0; i < 3; i++)
          if (tray[i] != null) i
      ];
      final i = idx.isEmpty ? 0 : idx[rng.nextInt(idx.length)];
      tray[i] = const Piece(-1, 9);
      _fx('LUCKY STAR!', const Color(0xFFF08C00), 34);
    }
    Fb.sfx('event');
  }

  String eventText() {
    if (bombMode) return 'Grid par tap karo jahan bomb lagana hai';
    if (bombI != null) return 'Time bomb! $bombN moves mein us ki line saaf karo';
    if (goldR != null) return 'Sunehri line! $goldN moves mein saaf karo, 20 coins milenge';
    if (tray.any((p) => p != null && p.lucky)) return 'Lucky star! Jahan rakho, row aur column dono saaf';
    return '';
  }

  bool get eventHot => bombMode || bombI != null;

  // ---------------- power-ups ----------------

  bool doUndo() {
    if (hist.isEmpty) {
      _toast('Undo ke liye koi move nahi');
      return false;
    }
    if (undo <= 0) {
      if (coins >= 20) {
        coins -= 20;
        undo++;
        _toast('20 coins se Undo khareeda');
      } else {
        _toast('Undo khatam ho gaye');
        return false;
      }
    }
    final keepCoins = coins;
    _load(jsonDecode(hist.removeLast()) as Map<String, dynamic>);
    coins = min(coins, keepCoins);
    undo--;
    popping = {};
    Store.coins = coins;
    Fb.sfx('undo');
    notifyListeners();
    save();
    return true;
  }

  void shuffle() {
    if (shuf <= 0) {
      if (coins >= 30) {
        coins -= 30;
        shuf++;
        _toast('30 coins se Shuffle khareeda');
      } else {
        _toast('Shuffle khatam ho gaye');
        return;
      }
    }
    shuf--;
    _pushHist();
    final ks = _colors();
    for (var t = 0; t < 60; t++) {
      tray = List<Piece?>.generate(3, (i) => Piece(smallShapes[rng.nextInt(smallShapes.length)], ks[i]));
      if (tray.any(fitsAny)) break;
    }
    if (!tray.any(fitsAny)) tray[0] = Piece(0, ks[0]);
    Store.coins = coins;
    Fb.sfx('shuffle');
    notifyListeners();
    save();
    checkSoon();
  }

  /// Rescue screen ka "muft mauqa" (asal app mein yahan reward ad chalega).
  void freeChance() {
    ad--;
    shuf++;
    shuffle();
  }

  void buyShuffle() {
    if (coins < 30) return;
    coins -= 30;
    shuf++;
    shuffle();
  }

  void toggleBombMode() {
    if (bombs <= 0) {
      if (coins >= 40) {
        coins -= 40;
        bombs++;
        Store.coins = coins;
        _toast('40 coins se Bomb khareeda');
      } else {
        _toast('Bomb khatam. 40 coins chahiye');
        return;
      }
    }
    bombMode = !bombMode;
    notifyListeners();
  }

  void armBomb() {
    if (bombs > 0) {
      bombMode = true;
      notifyListeners();
    }
  }

  void useBomb(int i) {
    bombMode = false;
    if (bombs <= 0) return;
    _pushHist();
    bombs--;
    final br = i ~/ 8;
    final bc = i % 8;
    popping = {};
    popId++;
    for (var y = -1; y <= 1; y++) {
      for (var x = -1; x <= 1; x++) {
        final rr = br + y;
        final cc = bc + x;
        if (rr >= 0 && rr < 8 && cc >= 0 && cc < 8) {
          final j = rr * 8 + cc;
          if (g[j] != 0) {
            popping[j] = g[j];
            g[j] = 0;
          }
          if (bombI == j) {
            bombI = null;
            bombN = 0;
          }
        }
      }
    }
    Fb.sfx('bomb');
    Fb.heavy();
    _fx('BOOM!', const Color(0xFF343A40), 44);
    notifyListeners();
    _schedulePop();
    save();
    checkSoon();
  }

  void toHold(int slot) {
    if (slot < 0 || tray[slot] == null) return;
    _pushHist();
    final old = hold;
    hold = tray[slot];
    tray[slot] = old;
    if (tray.every((x) => x == null)) genSet();
    Fb.sfx('pick');
    notifyListeners();
    save();
    checkSoon();
  }

  // ---------------- end ----------------

  /// Game khatam: record check karo. Wapas (naya record?, purana best).
  (bool, int) finish() {
    ended = true;
    final b = Store.best;
    final rec = score > b;
    if (rec) Store.best = score;
    Store.loss = score >= b * 0.6 ? 0 : Store.loss + 1;
    Store.save = null;
    Store.coins = coins;
    return (rec, b);
  }

  void _schedulePop() {
    _popT?.cancel();
    _popT = Timer(const Duration(milliseconds: 320), () {
      popping = {};
      notifyListeners();
    });
  }

  void checkSoon() {
    _chkT?.cancel();
    _chkT = Timer(const Duration(milliseconds: 380), () {
      if (!ended && !anyMove()) _emit(GameEventType.rescue);
    });
  }

  @override
  void dispose() {
    _popT?.cancel();
    _chkT?.cancel();
    _ev.close();
    super.dispose();
  }
}
