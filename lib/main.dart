import 'package:flutter/material.dart' hide Router;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:permission_handler/permission_handler.dart'; // الحزمة الجديدة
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF06623),
          primary: const Color(0xFFF06623),
          secondary: const Color(0xFF00A896),
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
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
  String _roomCode = "A1B2";
  bool _isServerRunning = false;
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    _startServer();
  }

  void _startServer() async {
    setState(() {
      _ipAddress = "جاري التحميل...";
      _isServerRunning = false;
      _errorMessage = "";
    });

    // طلب صلاحية الشبكة المحلية
    if (Platform.isAndroid) {
      final status = await Permission.accessLocalNetwork.request();
      if (!status.isGranted) {
        setState(() { _errorMessage = "تم رفض صلاحية الشبكة المحلية. يرجى السماح بها."; });
        return;
      }
    }

    try {
      final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4, includeLinkLocal: true);
      if (interfaces.isNotEmpty) {
        setState(() { _ipAddress = interfaces.first.addresses.first.address; });
      }
    } catch (e) {
      setState(() { _ipAddress = "تعذر جلب الـ IP"; });
    }

    try {
      final router = Router();
      router.get('/', (Request request) {
        return Response.ok('مرحباً بك في لعبة لمتنا! السيرفر يعمل.');
      });

      final handler = const Pipeline().addHandler(router.call);
      await shelf_io.serve(handler, InternetAddress.anyIPv4, 3000);
      
      setState(() { _isServerRunning = true; });
    } catch (e) {
      setState(() { _errorMessage = "خطأ: $e"; });
    }
  }

  @override
  Widget build(BuildContext context) {
    String qrData = "http://$_ipAddress:3000?room=$_roomCode";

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
              )
            else
              const CircularProgressIndicator(color: Color(0xFFF06623)),
            const SizedBox(height: 20),
            Text('الـ IP: $_ipAddress', style: const TextStyle(fontSize: 18)),
            Text('كود الروم: $_roomCode', style: const TextStyle(fontSize: 18, color: Color(0xFF00A896))),
            
            if (_errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(_errorMessage, style: const TextStyle(color: Colors.red, fontSize: 14)),
              ),
              
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[800],
                foregroundColor: Colors.white,
              ),
              onPressed: _startServer,
              icon: const Icon(Icons.refresh),
              label: const Text('تحديث الـ IP وإعادة التشغيل'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF06623),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              onPressed: () {},
              child: const Text('ابدأ اللعبة', style: TextStyle(fontSize: 20)),
            )
          ],
        ),
      ),
    );
  }
}
