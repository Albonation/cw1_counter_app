import 'package:flutter/material.dart';

void main() {
  runApp(const CounterImageToggleApp());
}

class CounterImageToggleApp extends StatefulWidget {
  const CounterImageToggleApp({super.key});

  @override
  State<CounterImageToggleApp> createState() => _CounterImageToggleAppState();
}

class _CounterImageToggleAppState extends State<CounterImageToggleApp> {
  bool _isDark = false;

  void _toggleTheme() => setState(() => _isDark = !_isDark);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CW1 Counter & Toggle',
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: HomePage(
        isDark: _isDark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  int _counter = 0;
  int _step = 1;
  bool _isFirstImage = true;

  late final AnimationController _controller;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.value = 1.0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setStep(int newStep) => setState(() => _step = newStep);

  void _add() => setState(() => _counter += _step);

  void _decrement() {
    if (_counter == 0) return;
    setState(() {
      _counter = (_counter - _step).clamp(0, 1 << 30);
    });
  }

  void _reset() {
    if (_counter == 0) return;
    setState(() => _counter = 0);
  }

  Color _getCounterColor() {
    const int maxCounter = 50;
    final double progress = (_counter / maxCounter).clamp(0.0, 1.0);
    return Color.lerp(Colors.green, Colors.red, progress)!;
  }

  void _toggleImage() {
    _controller.reverse().then((_) {
      setState(() => _isFirstImage = !_isFirstImage);
      _controller.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool atZero = _counter == 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CW1 Counter & Toggle'),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            //counter section
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: _getCounterColor(),
                    fontWeight: FontWeight.bold,
                  ),
              child: Text('Counter: $_counter'),
            ),

            const SizedBox(height: 8),

            Text(
              'Step: $_step',
              style: Theme.of(context).textTheme.titleMedium,
            ),

            const SizedBox(height: 12),

            //step selection section
            Wrap(
              spacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('+1'),
                  selected: _step == 1,
                  onSelected: (_) => _setStep(1),
                ),
                ChoiceChip(
                  label: const Text('+5'),
                  selected: _step == 5,
                  onSelected: (_) => _setStep(5),
                ),
                ChoiceChip(
                  label: const Text('+10'),
                  selected: _step == 10,
                  onSelected: (_) => _setStep(10),
                ),
              ],
            ),

            const SizedBox(height: 12),

            //controls section
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: atZero ? null : _decrement,
                  child: Text('-$_step'),
                ),
                ElevatedButton(
                  onPressed: _add,
                  child: Text('+$_step'),
                ),
                OutlinedButton(
                  onPressed: atZero ? null : _reset,
                  child: const Text('Reset'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            //image section
            FadeTransition(
              opacity: _fade,
              child: Image.asset(
                _isFirstImage ? 'assets/image1.png' : 'assets/image2.png',
                width: 180,
                height: 180,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: _toggleImage,
              child: const Text('Toggle Image'),
            ),

            const SizedBox(height: 24),

            //theme toggle section
            ElevatedButton.icon(
              onPressed: widget.onToggleTheme,
              icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
              label: Text(
                widget.isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
              ),
            ),
          ],
        ),
      ),
    );
  }
}