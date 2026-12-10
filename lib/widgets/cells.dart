import 'package:flutter/material.dart';

import '../game/shapes.dart';
import '../services/storage.dart';
import '../theme.dart';

/// Grid ka ek khana. k = block ka rang (0 = khaali).
class CellView extends StatelessWidget {
  final double size;
  final int k;

  /// Preview ka saaya: 0 = nahi, -1 = galat jagah (laal), warna rang.
  final int ghost;
  final bool glow;
  final bool gold;
  final String? label;
  final int? popKey;

  const CellView({
    super.key,
    required this.size,
    required this.k,
    this.ghost = 0,
    this.glow = false,
    this.gold = false,
    this.label,
    this.popKey,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.2);
    BoxDecoration deco;
    if (k > 0) {
      final c = P.block[k];
      deco = BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(c, Colors.white, 0.35)!, c, c, P.blockDark[k]],
          stops: const [0, 0.18, 0.8, 1],
        ),
      );
    } else if (ghost > 0) {
      deco = BoxDecoration(borderRadius: radius, color: P.block[ghost].withAlpha(128));
    } else if (ghost < 0) {
      deco = BoxDecoration(borderRadius: radius, color: P.danger.withAlpha(77));
    } else {
      deco = BoxDecoration(borderRadius: radius, color: gold ? P.goldTint : P.empty);
    }
    if (glow || gold) {
      deco = deco.copyWith(border: Border.all(color: glow ? Colors.white : P.coin, width: size > 20 ? 3 : 1.5));
    }

    String text = '';
    double fs = size * 0.42;
    Color tc = const Color(0x59000000);
    if (label != null) {
      text = label!;
      fs = size * 0.5;
      tc = Colors.white;
    } else if (k == 9) {
      text = '★';
      fs = size * 0.6;
      tc = Colors.white;
    } else if (settings.cb && k > 0) {
      text = P.symbol[k];
    }

    Widget cell = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: deco,
      child: text.isEmpty
          ? null
          : Text(text, style: TextStyle(fontSize: fs, height: 1, color: tc, fontWeight: FontWeight.w800)),
    );

    if (glow) cell = Transform.scale(scale: 1.06, child: cell);

    if (popKey != null) {
      cell = TweenAnimationBuilder<double>(
        key: ValueKey('pop$popKey'),
        tween: Tween(begin: 1, end: 0),
        duration: const Duration(milliseconds: 300),
        builder: (_, t, child) => Transform.scale(
          scale: t > 0.7 ? 1 + (1 - t) * 0.5 : t / 0.7 * 1.15,
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        ),
        child: cell,
      );
    }
    return cell;
  }
}

/// Tray aur drag mein dikhne wala piece.
class PieceView extends StatelessWidget {
  final Piece piece;
  final double cell;
  final double gap;

  const PieceView({super.key, required this.piece, required this.cell, this.gap = 2});

  @override
  Widget build(BuildContext context) {
    final s = piece.shape;
    final on = <int>{for (final c in s.cells) c[0] * 10 + c[1]};
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(s.h, (r) {
        return Padding(
          padding: EdgeInsets.only(top: r == 0 ? 0 : gap),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(s.w, (c) {
              return Padding(
                padding: EdgeInsets.only(left: c == 0 ? 0 : gap),
                child: on.contains(r * 10 + c)
                    ? CellView(size: cell, k: piece.k)
                    : SizedBox(width: cell, height: cell),
              );
            }),
          ),
        );
      }),
    );
  }
}

/// Mota, rangeen kinaare wala text (KING!, +30 waghera).
class OutlinedText extends StatelessWidget {
  final String text;
  final double size;
  final Color stroke;
  const OutlinedText(this.text, {super.key, required this.size, required this.stroke});

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Text(text,
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w800,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = size / 8
              ..color = stroke,
          )),
      Text(text, style: TextStyle(fontSize: size, fontWeight: FontWeight.w800, color: Colors.white)),
    ]);
  }
}

/// Candy style button.
class CandyButton extends StatefulWidget {
  final String label;
  final bool main;
  final VoidCallback onTap;
  final double fontSize;
  const CandyButton(this.label, {super.key, this.main = false, required this.onTap, this.fontSize = 18});

  @override
  State<CandyButton> createState() => _CandyButtonState();
}

class _CandyButtonState extends State<CandyButton> {
  bool down = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.main ? P.accent : P.card;
    final sh = widget.main ? const Color(0xFFA61E4D) : P.shade;
    return GestureDetector(
      onTapDown: (_) => setState(() => down = true),
      onTapCancel: () => setState(() => down = false),
      onTapUp: (_) {
        setState(() => down = false);
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        constraints: const BoxConstraints(minHeight: 50),
        margin: EdgeInsets.only(top: down ? 3 : 0, bottom: down ? 0 : 3),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: sh, offset: Offset(0, down ? 1 : 4))],
        ),
        child: Text(widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: widget.main ? widget.fontSize + 4 : widget.fontSize,
              fontWeight: FontWeight.w700,
              color: widget.main ? Colors.white : P.ink,
            )),
      ),
    );
  }
}

/// Awaaz, Vibration, Candy Night, Colorblind ke toggles.
class SettingsToggles extends StatelessWidget {
  const SettingsToggles({super.key});

  static const _items = [
    ['snd', 'Awaaz'],
    ['vib', 'Vibration'],
    ['night', 'Candy Night'],
    ['cb', 'Colorblind'],
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => LayoutBuilder(builder: (context, cons) {
        final w = (cons.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _items.map((it) {
            final on = settings.value(it[0]);
            return GestureDetector(
              onTap: () => settings.toggle(it[0]),
              child: Container(
                width: w,
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: P.card, borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  Expanded(child: Text(it[1], style: TextStyle(fontSize: 15, color: P.ink))),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 38,
                    height: 22,
                    padding: const EdgeInsets.all(3),
                    alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                    decoration: BoxDecoration(color: on ? P.accent : P.empty, borderRadius: BorderRadius.circular(11)),
                    child: Container(
                        width: 16, height: 16, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                  ),
                ]),
              ),
            );
          }).toList(),
        );
      }),
    );
  }
}
