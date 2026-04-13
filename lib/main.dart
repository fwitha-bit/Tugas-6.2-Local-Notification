import 'package:flutter/material.dart';
import 'not.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Inisialisasi notification service saat aplikasi dimulai
  await NotificationService().init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Local Notification Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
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

class _MyHomePageState extends State<MyHomePage> {
  int _tekanCount = 0;
  String _lastPressTime = '-';

  Future<void> _onFabPressed() async {
    final DateTime now = DateTime.now();
    final String jam = now.hour.toString().padLeft(2, '0');
    final String menit = now.minute.toString().padLeft(2, '0');
    final String detik = now.second.toString().padLeft(2, '0');

    setState(() {
      _tekanCount++;
      _lastPressTime = '$jam:$menit:$detik';
    });

    // Kirim notifikasi
    await NotificationService().showTimeNotification();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Notifikasi dikirim pada pukul $jam:$menit:$detik'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Local Notification Demo'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.notifications_active,
              size: 80,
              color: Colors.deepPurple,
            ),
            const SizedBox(height: 24),
            const Text(
              'Tekan tombol untuk mengirim notifikasi',
              style: TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (_tekanCount > 0) ...[
              Text(
                'Notifikasi terkirim: $_tekanCount kali',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Terakhir ditekan pukul: $_lastPressTime',
                style: const TextStyle(fontSize: 16),
              ),
            ] else ...[
              const Text(
                'Belum ada notifikasi dikirim',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onFabPressed,
        tooltip: 'Kirim Notifikasi',
        child: const Icon(Icons.notifications),
      ),
    );
  }
}
