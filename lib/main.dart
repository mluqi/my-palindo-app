import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/background_service.dart';

import 'customer_detail_page.dart';
import 'login_page.dart';

// Key global untuk navigasi tanpa context
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Setup Listener Notifikasi (Agar bisa diklik)
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/launcher_icon');
  const DarwinInitializationSettings initializationSettingsDarwin =
      DarwinInitializationSettings();
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      if (response.payload != null) {
        _navigateToCustomer(response.payload!);
      }
    },
  );

  // Minta izin notifikasi untuk Android 13+
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.requestNotificationsPermission();

  try {
    await BackgroundService.initialize();

    await BackgroundService.scheduleDailyCheck();
  } catch (e) {
    debugPrint("Gagal inisialisasi background service: $e");
  }

  runApp(const MyApp());
}

// Fungsi helper untuk mencari data pelanggan dan navigasi
void _navigateToCustomer(String customerId) async {
  final prefs = await SharedPreferences.getInstance();
  final String? savedCustomersJson = prefs.getString('saved_customers');
  if (savedCustomersJson != null) {
    final List<dynamic> localCustomers = jsonDecode(savedCustomersJson);
    final customer = localCustomers.firstWhere(
      (c) => c['data_customerid'] == customerId,
      orElse: () => null,
    );

    if (customer != null && navigatorKey.currentState != null) {
      navigatorKey.currentState!.push(
        MaterialPageRoute(
          builder: (context) => CustomerDetailPage(customer: customer),
        ),
      );
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey, // Pasang navigator key
      title: 'MyPalindo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF31A572)),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}
