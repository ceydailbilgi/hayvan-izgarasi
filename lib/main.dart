import 'package:flutter/material.dart';

void main() => runApp(const HayvanApp());

class HayvanApp extends StatelessWidget {
  const HayvanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hayvan Izgarası',
      theme: ThemeData(colorSchemeSeed: Colors.green),
      home: const HayvanIzgarasi(),
    );
  }
}

class HayvanIzgarasi extends StatelessWidget {
  const HayvanIzgarasi({super.key});

  static const hayvanlar = [
    ('Kedi', '🐱'), ('Köpek', '🐶'), ('Aslan', '🦁'), ('Fil', '🐘'),
    ('Tavşan', '🐰'), ('Maymun', '🐵'), ('Penguen', '🐧'), ('Kurbağa', '🐸'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hayvanlar')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final (ad, emoji) in hayvanlar)
            Card(
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => HayvanDetay(ad: ad, emoji: emoji),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 64)),
                    const SizedBox(height: 8),
                    Text(ad, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class HayvanDetay extends StatefulWidget {
  const HayvanDetay({super.key, required this.ad, required this.emoji});
  final String ad;
  final String emoji;

  @override
  State<HayvanDetay> createState() => _HayvanDetayState();
}

class _HayvanDetayState extends State<HayvanDetay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final Animation<double> _olcek = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 1),
  ]).animate(CurvedAnimation(parent: _kontrol, curve: Curves.easeInOut));

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  void _sesCikar() {
    // Ses dosyaları gelince burada çalacağız.
    _kontrol.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.ad)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: _olcek,
              child: Text(widget.emoji, style: const TextStyle(fontSize: 160)),
            ),
            const SizedBox(height: 32),
            IconButton.filled(
              iconSize: 56,
              onPressed: _sesCikar,
              icon: const Icon(Icons.volume_up),
            ),
          ],
        ),
      ),
    );
  }
}