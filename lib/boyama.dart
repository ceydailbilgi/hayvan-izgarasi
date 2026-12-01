import 'package:flutter/material.dart';

/// Kedi boyama sayfası: renge dokun, sonra kedinin bir bölgesine dokun.
class KediBoyama extends StatefulWidget {
  const KediBoyama({super.key});

  @override
  State<KediBoyama> createState() => _KediBoyamaState();
}

class _KediBoyamaState extends State<KediBoyama> {
  // Çizim 100x100'lük bir koordinat sisteminde yapılır, ekrana ölçeklenir.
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

  final List<Path> _bolgeler = _kediBolgeleri();
  late List<Color> _renkler = List.filled(_bolgeler.length, Colors.white);
  Color _secili = Colors.red;

  void _dokun(Offset nokta) {
    // Üstteki bölgeden başlayarak ara (gözler kafanın üstünde, vb.).
    for (var i = _bolgeler.length - 1; i >= 0; i--) {
      if (_bolgeler[i].contains(nokta)) {
        setState(() => _renkler[i] = _secili);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kediyi Boya'),
        actions: [
          IconButton(
            tooltip: 'Baştan başla',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {
              _renkler = List.filled(_bolgeler.length, Colors.white);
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
                            painter: _KediCizici(_bolgeler, _renkler, olcek),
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

class _KediCizici extends CustomPainter {
  _KediCizici(this.bolgeler, this.renkler, this.olcek);

  final List<Path> bolgeler;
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
      ..color = Colors.black;

    for (var i = 0; i < bolgeler.length; i++) {
      dolgu.color = renkler[i];
      canvas.drawPath(bolgeler[i], dolgu);
      canvas.drawPath(bolgeler[i], cizgi);
    }

    // Bıyıklar: sadece süs, boyanmaz.
    final biyik = Path()
      ..moveTo(44, 47)
      ..lineTo(30, 44)
      ..moveTo(44, 49)
      ..lineTo(30, 51)
      ..moveTo(56, 47)
      ..lineTo(70, 44)
      ..moveTo(56, 49)
      ..lineTo(70, 51);
    canvas.drawPath(biyik, cizgi);
  }

  @override
  bool shouldRepaint(covariant _KediCizici eski) => true;
}

/// Boyanabilir bölgeler, alttan üste doğru çizim sırasıyla.
List<Path> _kediBolgeleri() {
  return [
    // 0: kuyruk
    Path()
      ..moveTo(70, 80)
      ..cubicTo(96, 82, 98, 55, 88, 46)
      ..cubicTo(85, 43, 80, 47, 83, 51)
      ..cubicTo(88, 58, 86, 68, 68, 70)
      ..close(),
    // 1: gövde
    Path()..addOval(const Rect.fromLTRB(24, 54, 76, 94)),
    // 2: karın
    Path()..addOval(const Rect.fromLTRB(38, 64, 62, 90)),
    // 3: sol pati
    Path()..addOval(const Rect.fromLTRB(30, 88, 47, 98)),
    // 4: sağ pati
    Path()..addOval(const Rect.fromLTRB(53, 88, 70, 98)),
    // 5: sol kulak
    Path()
      ..moveTo(30, 30)
      ..lineTo(31, 6)
      ..lineTo(47, 17)
      ..close(),
    // 6: sağ kulak
    Path()
      ..moveTo(70, 30)
      ..lineTo(69, 6)
      ..lineTo(53, 17)
      ..close(),
    // 7: kafa
    Path()..addOval(const Rect.fromLTRB(28, 16, 72, 60)),
    // 8: sol göz
    Path()..addOval(const Rect.fromLTRB(36, 32, 46, 42)),
    // 9: sağ göz
    Path()..addOval(const Rect.fromLTRB(54, 32, 64, 42)),
    // 10: burun
    Path()
      ..moveTo(46, 45)
      ..lineTo(54, 45)
      ..lineTo(50, 50)
      ..close(),
  ];
}
