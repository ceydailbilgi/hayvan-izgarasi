import 'package:flutter/material.dart';

/// Bir hayvanın boyanabilir bölgeleri ve süs çizgileri.
/// Koordinatlar 100x100'lük bir tuvale göre; ekrana ölçeklenir.
class BoyamaSekli {
  BoyamaSekli(this.bolgeler, this.suslemeler);

  /// Alttan üste doğru çizim sırasıyla.
  final List<Path> bolgeler;

  /// Sadece süs, boyanmayan çizgiler (bıyık, ağız vb.).
  final Path suslemeler;
}

/// Hayvanın adına göre boyama şeklini verir.
BoyamaSekli boyamaSekliGetir(String ad) {
  return switch (ad) {
    'Köpek' => _kopek(),
    'Koyun' => _koyun(),
    'İnek' => _inek(),
    'At' => _at(),
    'Keçi' => _keci(),
    'Horoz' => _horoz(),
    'Aslan' => _aslan(),
    _ => _kedi(),
  };
}

/// Hayvan boyama sayfası: renge dokun, sonra hayvanın bir bölgesine dokun.
class HayvanBoyama extends StatefulWidget {
  const HayvanBoyama({super.key, required this.ad});

  final String ad;

  @override
  State<HayvanBoyama> createState() => _HayvanBoyamaState();
}

class _HayvanBoyamaState extends State<HayvanBoyama> {
  static const double _tuval = 100;

  static const List<Color> _palet = [
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.lightBlue,
    Colors.blue,
    Colors.purple,
    Colors.pink,
    Colors.brown,
    Colors.grey,
    Colors.black,
    Colors.white, // silgi gibi çalışır
  ];

  late final BoyamaSekli _sekil = boyamaSekliGetir(widget.ad);
  late List<Color> _renkler = List.filled(_sekil.bolgeler.length, Colors.white);
  Color _secili = Colors.red;

  void _dokun(Offset nokta) {
    // Üstteki bölgeden başlayarak ara (gözler kafanın üstünde, vb.).
    for (var i = _sekil.bolgeler.length - 1; i >= 0; i--) {
      if (_sekil.bolgeler[i].contains(nokta)) {
        setState(() => _renkler[i] = _secili);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Boya: ${widget.ad}'),
        actions: [
          IconButton(
            tooltip: 'Baştan başla',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {
              _renkler = List.filled(_sekil.bolgeler.length, Colors.white);
            }),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: LayoutBuilder(
                      builder: (context, kisit) {
                        final olcek = kisit.maxWidth / _tuval;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (d) => _dokun(d.localPosition / olcek),
                          child: CustomPaint(
                            size: Size(kisit.maxWidth, kisit.maxWidth),
                            painter: _HayvanCizici(_sekil, _renkler, olcek),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final renk in _palet)
                    GestureDetector(
                      onTap: () => setState(() => _secili = renk),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: renk,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: renk == _secili
                                ? Colors.black
                                : Colors.black26,
                            width: renk == _secili ? 4 : 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HayvanCizici extends CustomPainter {
  _HayvanCizici(this.sekil, this.renkler, this.olcek);

  final BoyamaSekli sekil;
  final List<Color> renkler;
  final double olcek;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(olcek);

    final dolgu = Paint()..style = PaintingStyle.fill;
    final cizgi = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = Colors.black;

    for (var i = 0; i < sekil.bolgeler.length; i++) {
      dolgu.color = renkler[i];
      canvas.drawPath(sekil.bolgeler[i], dolgu);
      canvas.drawPath(sekil.bolgeler[i], cizgi);
    }
    canvas.drawPath(sekil.suslemeler, cizgi);
  }

  @override
  bool shouldRepaint(covariant _HayvanCizici eski) => true;
}

// ---- Şekil yardımcıları ----

Path _oval(double l, double t, double r, double b) =>
    Path()..addOval(Rect.fromLTRB(l, t, r, b));

/// [x1, y1, x2, y2, ...] noktalarından kapalı çokgen.
Path _cokgen(List<double> xy) {
  final p = Path()..moveTo(xy[0], xy[1]);
  for (var i = 2; i < xy.length; i += 2) {
    p.lineTo(xy[i], xy[i + 1]);
  }
  return p..close();
}

/// Birkaç şekli tek bir şekilde birleştirir (temiz dış çizgi için).
Path _birlestir(List<Path> yollar) {
  var sonuc = yollar.first;
  for (final y in yollar.skip(1)) {
    sonuc = Path.combine(PathOperation.union, sonuc, y);
  }
  return sonuc;
}

/// [x1, y1, x2, y2, ...] dörtlülerinden ayrı çizgiler.
Path _cizgiler(List<double> xy) {
  final p = Path();
  for (var i = 0; i + 3 < xy.length; i += 4) {
    p
      ..moveTo(xy[i], xy[i + 1])
      ..lineTo(xy[i + 2], xy[i + 3]);
  }
  return p;
}

// ---- Hayvan şekilleri ----

BoyamaSekli _kedi() {
  return BoyamaSekli(
    [
      // 0: kuyruk
      Path()
        ..moveTo(70, 80)
        ..cubicTo(96, 82, 98, 55, 88, 46)
        ..cubicTo(85, 43, 80, 47, 83, 51)
        ..cubicTo(88, 58, 86, 68, 68, 70)
        ..close(),
      // 1: gövde
      _oval(24, 54, 76, 94),
      // 2: karın
      _oval(38, 64, 62, 90),
      // 3: sol pati
      _oval(30, 88, 47, 98),
      // 4: sağ pati
      _oval(53, 88, 70, 98),
      // 5: sol kulak
      _cokgen([30, 30, 31, 6, 47, 17]),
      // 6: sağ kulak
      _cokgen([70, 30, 69, 6, 53, 17]),
      // 7: kafa
      _oval(28, 16, 72, 60),
      // 8: sol göz
      _oval(36, 32, 46, 42),
      // 9: sağ göz
      _oval(54, 32, 64, 42),
      // 10: burun
      _cokgen([46, 45, 54, 45, 50, 50]),
    ],
    _cizgiler([44, 47, 30, 44, 44, 49, 30, 51, 56, 47, 70, 44, 56, 49, 70, 51]),
  );
}

BoyamaSekli _kopek() {
  return BoyamaSekli(
    [
      // 0: kuyruk
      Path()
        ..moveTo(70, 82)
        ..cubicTo(88, 86, 94, 72, 90, 58)
        ..cubicTo(86, 62, 84, 74, 68, 76)
        ..close(),
      // 1: gövde
      _oval(24, 54, 76, 94),
      // 2: karın
      _oval(38, 64, 62, 90),
      // 3: sol pati
      _oval(30, 88, 47, 98),
      // 4: sağ pati
      _oval(53, 88, 70, 98),
      // 5: sol kulak
      _oval(16, 20, 36, 58),
      // 6: sağ kulak
      _oval(64, 20, 84, 58),
      // 7: kafa
      _oval(28, 16, 72, 60),
      // 8: dil
      _oval(45, 52, 55, 65),
      // 9: ağız
      _oval(36, 40, 64, 58),
      // 10: sol göz
      _oval(37, 29, 45, 37),
      // 11: sağ göz
      _oval(55, 29, 63, 37),
      // 12: burun
      _oval(44, 41, 56, 49),
    ],
    _cizgiler([50, 49, 50, 54]),
  );
}

BoyamaSekli _koyun() {
  return BoyamaSekli(
    [
      // 0: sol bacak
      _oval(32, 84, 44, 99),
      // 1: sağ bacak
      _oval(56, 84, 68, 99),
      // 2: yün
      _birlestir([
        _oval(22, 46, 78, 92),
        _oval(12, 52, 36, 76),
        _oval(64, 52, 88, 76),
        _oval(16, 68, 40, 92),
        _oval(60, 68, 84, 92),
        _oval(30, 40, 56, 60),
        _oval(44, 40, 70, 60),
      ]),
      // 3: sol kulak
      _oval(18, 28, 38, 40),
      // 4: sağ kulak
      _oval(62, 28, 82, 40),
      // 5: kafa
      _oval(34, 22, 66, 58),
      // 6: kafa yünü
      _birlestir([
        _oval(30, 10, 52, 28),
        _oval(48, 10, 70, 28),
        _oval(38, 6, 62, 24),
      ]),
      // 7: sol göz
      _oval(39, 34, 46, 41),
      // 8: sağ göz
      _oval(54, 34, 61, 41),
      // 9: burun
      _cokgen([45, 47, 55, 47, 50, 52]),
    ],
    _cizgiler([50, 52, 50, 55]),
  );
}

BoyamaSekli _inek() {
  return BoyamaSekli(
    [
      // 0: kuyruk
      Path()
        ..moveTo(78, 64)
        ..cubicTo(90, 64, 94, 72, 92, 82)
        ..lineTo(89, 82)
        ..cubicTo(90, 74, 86, 69, 78, 69)
        ..close(),
      // 1: kuyruk püskülü
      _oval(86, 80, 96, 94),
      // 2: sol bacak
      _oval(30, 84, 44, 99),
      // 3: sağ bacak
      _oval(56, 84, 70, 99),
      // 4: gövde
      _oval(20, 50, 80, 92),
      // 5: sol benek
      _oval(28, 58, 44, 72),
      // 6: sağ benek
      _oval(56, 68, 74, 84),
      // 7: sol boynuz
      _cokgen([34, 24, 28, 8, 42, 18]),
      // 8: sağ boynuz
      _cokgen([66, 24, 72, 8, 58, 18]),
      // 9: sol kulak
      _oval(12, 24, 36, 38),
      // 10: sağ kulak
      _oval(64, 24, 88, 38),
      // 11: kafa
      _oval(28, 16, 72, 60),
      // 12: kafa beneği
      _oval(46, 18, 64, 32),
      // 13: burun
      _oval(34, 42, 66, 62),
      // 14: sol burun deliği
      _oval(41, 48, 46, 54),
      // 15: sağ burun deliği
      _oval(54, 48, 59, 54),
      // 16: sol göz
      _oval(36, 28, 44, 36),
      // 17: sağ göz
      _oval(56, 28, 64, 36),
    ],
    Path(),
  );
}

BoyamaSekli _at() {
  return BoyamaSekli(
    [
      // 0: kuyruk
      Path()
        ..moveTo(76, 68)
        ..cubicTo(96, 66, 98, 88, 90, 98)
        ..cubicTo(88, 92, 90, 80, 74, 78)
        ..close(),
      // 1: sol bacak
      _oval(28, 86, 42, 99),
      // 2: sağ bacak
      _oval(58, 86, 72, 99),
      // 3: gövde
      _oval(20, 52, 80, 94),
      // 4: karın
      _oval(36, 64, 64, 88),
      // 5: sol yele
      Path()
        ..moveTo(36, 14)
        ..cubicTo(24, 22, 18, 44, 24, 68)
        ..cubicTo(30, 66, 34, 62, 36, 56)
        ..close(),
      // 6: sağ yele
      Path()
        ..moveTo(64, 14)
        ..cubicTo(76, 22, 82, 44, 76, 68)
        ..cubicTo(70, 66, 66, 62, 64, 56)
        ..close(),
      // 7: sol kulak
      _cokgen([40, 14, 38, 0, 47, 9]),
      // 8: sağ kulak
      _cokgen([60, 14, 62, 0, 53, 9]),
      // 9: kafa
      _oval(34, 8, 66, 56),
      // 10: kakül
      Path()
        ..moveTo(42, 9)
        ..cubicTo(46, 3, 54, 3, 58, 9)
        ..cubicTo(58, 16, 54, 22, 50, 27)
        ..cubicTo(46, 22, 42, 16, 42, 9)
        ..close(),
      // 11: burun
      _oval(40, 40, 60, 62),
      // 12: sol burun deliği
      _oval(44, 51, 48, 57),
      // 13: sağ burun deliği
      _oval(52, 51, 56, 57),
      // 14: sol göz
      _oval(38, 26, 45, 33),
      // 15: sağ göz
      _oval(55, 26, 62, 33),
    ],
    Path(),
  );
}

BoyamaSekli _keci() {
  return BoyamaSekli(
    [
      // 0: kuyruk
      _cokgen([74, 76, 84, 68, 86, 76, 76, 82]),
      // 1: sol bacak
      _oval(30, 86, 44, 99),
      // 2: sağ bacak
      _oval(56, 86, 70, 99),
      // 3: gövde
      _oval(22, 54, 78, 94),
      // 4: karın
      _oval(38, 64, 62, 90),
      // 5: sol boynuz
      Path()
        ..moveTo(38, 24)
        ..cubicTo(28, 20, 24, 8, 32, 3)
        ..cubicTo(31, 10, 37, 16, 45, 20)
        ..close(),
      // 6: sağ boynuz
      Path()
        ..moveTo(62, 24)
        ..cubicTo(72, 20, 76, 8, 68, 3)
        ..cubicTo(69, 10, 63, 16, 55, 20)
        ..close(),
      // 7: sol kulak
      _cokgen([34, 30, 16, 34, 34, 40]),
      // 8: sağ kulak
      _cokgen([66, 30, 84, 34, 66, 40]),
      // 9: kafa
      _oval(32, 14, 68, 58),
      // 10: sakal
      _cokgen([43, 54, 57, 54, 50, 76]),
      // 11: ağız
      _oval(40, 42, 60, 58),
      // 12: sol göz
      _oval(38, 28, 45, 35),
      // 13: sağ göz
      _oval(55, 28, 62, 35),
      // 14: burun
      _oval(44, 44, 56, 50),
    ],
    Path(),
  );
}

BoyamaSekli _horoz() {
  return BoyamaSekli(
    [
      // 0: sol bacak
      _cokgen([44, 86, 50, 86, 50, 95, 57, 99, 44, 99]),
      // 1: sağ bacak
      _cokgen([58, 86, 64, 86, 64, 95, 71, 99, 58, 99]),
      // 2: üst kuyruk
      Path()
        ..moveTo(76, 58)
        ..cubicTo(78, 34, 90, 16, 96, 18)
        ..cubicTo(98, 30, 92, 50, 82, 64)
        ..close(),
      // 3: orta kuyruk
      Path()
        ..moveTo(80, 64)
        ..cubicTo(86, 46, 96, 38, 99, 42)
        ..cubicTo(99, 52, 92, 64, 82, 72)
        ..close(),
      // 4: alt kuyruk
      Path()
        ..moveTo(80, 70)
        ..cubicTo(88, 62, 96, 58, 99, 62)
        ..cubicTo(98, 72, 90, 78, 80, 78)
        ..close(),
      // 5: gövde
      _oval(26, 48, 82, 92),
      // 6: kanat
      Path()
        ..moveTo(42, 60)
        ..cubicTo(40, 76, 56, 84, 70, 70)
        ..cubicTo(62, 70, 50, 66, 42, 60)
        ..close(),
      // 7: ibik
      _birlestir([
        _oval(18, 12, 28, 26),
        _oval(25, 8, 35, 22),
        _oval(32, 12, 42, 26),
      ]),
      // 8: kafa
      _oval(14, 22, 44, 52),
      // 9: gaga
      _cokgen([16, 32, 3, 37, 16, 42]),
      // 10: sakal
      _oval(14, 42, 23, 54),
      // 11: göz
      _oval(21, 29, 28, 36),
    ],
    Path(),
  );
}

BoyamaSekli _aslan() {
  return BoyamaSekli(
    [
      // 0: kuyruk
      Path()
        ..moveTo(70, 80)
        ..cubicTo(96, 82, 98, 55, 88, 46)
        ..cubicTo(85, 43, 80, 47, 83, 51)
        ..cubicTo(88, 58, 86, 68, 68, 70)
        ..close(),
      // 1: kuyruk püskülü
      _oval(80, 38, 94, 52),
      // 2: gövde
      _oval(24, 54, 76, 94),
      // 3: karın
      _oval(38, 64, 62, 90),
      // 4: sol pati
      _oval(30, 88, 47, 98),
      // 5: sağ pati
      _oval(53, 88, 70, 98),
      // 6: yele
      _birlestir([
        _oval(23, 11, 77, 65),
        _oval(65, 28, 85, 48),
        _oval(60.2, 42.7, 80.2, 62.7),
        _oval(47.7, 51.8, 67.7, 71.8),
        _oval(32.3, 51.8, 52.3, 71.8),
        _oval(19.8, 42.7, 39.8, 62.7),
        _oval(15, 28, 35, 48),
        _oval(19.8, 13.3, 39.8, 33.3),
        _oval(32.3, 4.2, 52.3, 24.2),
        _oval(47.7, 4.2, 67.7, 24.2),
        _oval(60.2, 13.3, 80.2, 33.3),
      ]),
      // 7: sol kulak
      _oval(30, 6, 44, 20),
      // 8: sağ kulak
      _oval(56, 6, 70, 20),
      // 9: kafa
      _oval(32, 20, 68, 58),
      // 10: ağız
      _oval(40, 40, 60, 56),
      // 11: sol göz
      _oval(38, 30, 45, 37),
      // 12: sağ göz
      _oval(55, 30, 62, 37),
      // 13: burun
      _cokgen([46, 43, 54, 43, 50, 48]),
    ],
    _cizgiler([50, 48, 50, 52]),
  );
}
