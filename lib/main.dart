import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jaishri',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.amber[50],
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WidgetsBindingObserver {
  int _counter = 0;
  int _todayCount = 0;
  int _totalSoFar = 2791;
  final int _malaCycle = 108;
  int _mala = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadTodayCount();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      _saveTodayCount();
    }
  }

  Future<void> _loadTodayCount() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _todayCount = (prefs.getInt('todayCount') ?? 0);
      _mala = _todayCount ~/ _malaCycle;
      _counter = _todayCount % _malaCycle;
    });
  }

  Future<void> _saveTodayCount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('todayCount', _todayCount);
  }

  void _incrementCounter() {
    HapticFeedback.lightImpact();
    setState(() {
      _counter++;
      _todayCount++;
      _mala = _todayCount ~/ _malaCycle;

      if (_counter == _malaCycle) {
        _counter = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _incrementCounter,
        behavior: HitTestBehavior.translucent,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                'Radha',
                style: GoogleFonts.dancingScript(
                  fontSize: 80,
                  color: Colors.amber[800],
                ),
              ),
              const SizedBox(height: 40),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 200,
                    height: 200,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: (_counter % _malaCycle) / _malaCycle),
                      duration: const Duration(milliseconds: 200),
                      builder: (context, value, child) => CircularProgressIndicator(
                        value: value,
                        strokeWidth: 20,
                        backgroundColor: Colors.amber[100],
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                      ),
                    ),
                  ),
                  Text(
                    "$_counter",
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              const Text(
                "Today's",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    'Count: $_todayCount',
                    style: const TextStyle(fontSize: 18),
                  ),
                  Text(
                    'Mala: $_mala',
                    style: const TextStyle(fontSize: 18),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Total so Far: ${_totalSoFar + _todayCount}',
                style: const TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
