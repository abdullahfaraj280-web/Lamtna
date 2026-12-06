import 'package:flutter/material.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'dart:io';

void main() {
  runApp(const LamtnaApp());
}

class LamtnaApp extends StatelessWidget {
  const LamtnaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'لمتنا',
      theme: ThemeData(
        fontFamily: 'Tajawal', // خط عربي
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF06623), // برتقالي الشعار
          primary: const Color(0xFFF06623),
          secondary: const Color(0xFF00A896), // فيروزي الشعار
        ),
        scaffoldBackgroundColor: const Color(0xFF121212), // أسود هادئ
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
        ),
      ),
      home: const HostScreen(),
    );
  }
}

class HostScreen extends StatefulWidget {
  const HostScreen({super.key});

  @override
  State<HostScreen> createState() => _HostScreenState();
}

class _HostScreenState extends State<HostScreen> {
  String _ipAddress = "جاري التحميل...";
  String _roomCode = "A1B2"; // كود تجريبي
  bool _isServerRunning = false;

  @override
  void initState() {
    super.initState();
    _startServer();
  }

  void _startServer() async {
    // 1. جلب الـ IP الخاص بالهوت سبوت
    final info = NetworkInfo();
    String? wifiIP = await info.getWifiIP();
    if (wifiIP != null) {
      setState(() { _ipAddress = wifiIP; });
    }

    // 2. تشغيل السيرفر المحلي على منفذ 8080
    final router = Router();
    router.get('/', (Request request) {
      return Response.ok('مرحباً بك في لعبة لمتنا! السيرفر يعمل.');
    });

    final handler = const Pipeline().addHandler(router.call);
    await shelf_io.serve(handler, InternetAddress.anyIPv4, 8080);
    
    setState(() { _isServerRunning = true; });
  }

  @override
  Widget build(BuildContext context) {
    String qrData = "http://$_ipAddress:8080?room=$_roomCode";

    return Scaffold(
      appBar: AppBar(
        title: const Text('لمتنا - المضيف', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'امسح الكود للانضمام',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFF06623)),
            ),
            const SizedBox(height: 20),
            if (_isServerRunning)
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: 250.0,
                ),
              ),
            const SizedBox(height: 20),
            Text('الـ IP: $_ipAddress', style: const TextStyle(fontSize: 18)),
            Text('كود الروم: $_roomCode', style: const TextStyle(fontSize: 18, color: Color(0xFF00A896))),
            const SizedBox(height: 40),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF06623),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              onPressed: () {
                // هنا بنشغل اللعبة لاحقاً
              },
              child: const Text('ابدأ اللعبة', style: TextStyle(fontSize: 20)),
            )
          ],
        ),
      ),
    );
  }
}
