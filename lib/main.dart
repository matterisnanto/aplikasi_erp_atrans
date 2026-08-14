import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:external_app_launcher/external_app_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Atrans ERP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  InAppWebViewController? webViewController;

  // Base URL untuk sistem ERP Atrans
  final String erpUrl = "https://erp.atrans.id";

  // Konfigurasi WebView (Mengaktifkan Javascript dan Storage wajib untuk ERP)
  InAppWebViewSettings settings = InAppWebViewSettings(
    javaScriptEnabled: true,
    domStorageEnabled: true,
    databaseEnabled: true,
    useOnDownloadStart: true,
    supportZoom: false,
  );

  void _onItemTapped(int index) async {
    if (index == 0) {
      // Jika tab ERP ditekan, pastikan layar berada di tab 0
      setState(() {
        _selectedIndex = index;
      });
    } else if (index == 1) {
      // Tab ke-2: Langsung eksekusi peluncuran aplikasi EasyGo TMS
      // Note: Package name bisa disesuaikan jika Atrans menggunakan versi spesifik.
      await LaunchApp.openApp(
        androidPackageName: 'com.easygo.tms',
        openStore: true, // Otomatis buka PlayStore jika belum diinstal
      );
    } else if (index == 2) {
      // Tab ke-3: Langsung eksekusi peluncuran aplikasi McEasy
      await LaunchApp.openApp(
        androidPackageName: 'com.mceasy.vsms',
        openStore: true, // Otomatis buka PlayStore jika belum diinstal
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        // Logika agar tombol back di HP tidak langsung menutup aplikasi,
        // melainkan back ke halaman ERP sebelumnya.
        if (didPop) return;
        if (webViewController != null) {
          if (await webViewController!.canGoBack()) {
            webViewController!.goBack();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Atrans ERP',
              style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.blue[800],
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            // Konten Layar 0: Memuat Webview
            InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(erpUrl)),
              initialSettings: settings,
              onWebViewCreated: (controller) {
                webViewController = controller;
              },
            ),
            // Konten Layar 1 dan 2 dibiarkan kosong,
            // karena saat tab ditekan, aplikasi lain langsung diluncurkan di atas layar.
            const SizedBox(),
            const SizedBox(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.white,
          selectedItemColor: Colors.blue[800],
          unselectedItemColor: Colors.grey,
          elevation: 10,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.web),
              label: 'ERP',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_shipping),
              label: 'EasyGo',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.location_on),
              label: 'McEasy',
            ),
          ],
        ),
      ),
    );
  }
}
