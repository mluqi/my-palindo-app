import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

// Nama task unik
const String taskName = 'checkBillTask';

// Entry point untuk background task (harus top-level function)
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    // Pastikan binding terinisialisasi di isolate background
    WidgetsFlutterBinding.ensureInitialized();
    try {
      if (task == taskName) {
        await _checkCustomerBills();
      }
      return Future.value(true);
    } catch (err) {
      debugPrint('Background Task Error: $err');
      return Future.value(
        false,
      ); // Return false agar WorkManager tahu task gagal
    }
  });
}

class BackgroundService {
  static Future<void> initialize() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false, // Otomatis: true saat debug, false saat rilis
    );
  }

  static Future<void> scheduleDailyCheck() async {
    // Hitung durasi delay agar task berjalan jam 09:00
    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, 20, 37);

    // Jika jam 9 hari ini sudah lewat, jadwalkan untuk besok
    if (now.isAfter(scheduledTime)) {
      scheduledTime = scheduledTime.add(const Duration(minutes: 1));
    }

    final initialDelay = scheduledTime.difference(now);

    debugPrint(
      'Background Service: scheduling daily check at $scheduledTime (initialDelay: $initialDelay)',
    );

    await Workmanager().registerPeriodicTask(
      "daily_bill_check",
      taskName,
      frequency: const Duration(minutes: 15), // Ulangi setiap 15 menit
      initialDelay: initialDelay, // Tunggu sampai jam 9 pagi
      constraints: Constraints(
        networkType: NetworkType.connected, // Hanya jalan jika ada internet
      ),
      existingWorkPolicy: ExistingWorkPolicy.replace,
    );
  }
}

// Logika pengecekan tagihan
Future<void> _checkCustomerBills() async {
  // 1. Setup Local Notification
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/launcher_icon');

  // Tambahkan setting untuk iOS agar tidak crash di iPhone
  const DarwinInitializationSettings initializationSettingsDarwin =
      DarwinInitializationSettings();

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // 2. Ambil Data Pelanggan dari API (Real Data)
  debugPrint("Background Service: Memulai pengecekan tagihan per pelanggan...");

  final prefs = await SharedPreferences.getInstance();
  await prefs.reload(); // Pastikan data sinkron sebelum membaca/menulis
  final String? token = prefs.getString('tokenakses'); // Ambil token login
  final String? userPhone = prefs.getString('user_phone'); // Ambil user phone
  final String? savedCustomersJson = prefs.getString(
    'saved_customers',
  ); // Ambil list pelanggan offline

  List<Map<String, dynamic>> billCustomers = [];

  if (token != null && userPhone != null && savedCustomersJson != null) {
    try {
      final List<dynamic> localCustomers = jsonDecode(savedCustomersJson);

      for (var customer in localCustomers) {
        final String customerId = customer['data_customerid'] ?? '';
        if (customerId.isEmpty) continue;

        try {
          final Uri url = Uri.parse(
            'https://app.palindo.id/view/model/api/apps/customer_tagihan.php',
          );

          final response = await http.post(
            url,
            headers: {
              'Data-User': userPhone,
              'X-Token': token,
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'customerid': customerId}),
          );

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            if (data['response_code'] == '200') {
              final List<dynamic> bills = data['data']['data_tagihan'] ?? [];
              int totalUnpaid = 0;

              for (var bill in bills) {
                final int amount =
                    int.tryParse(bill['sisa_tagihan']?.toString() ?? '0') ?? 0;
                if (amount > 0) {
                  totalUnpaid += amount;
                }
              }

              if (totalUnpaid > 0) {
                billCustomers.add({
                  'id': customerId,
                  'name': customer['data_nama'] ?? 'Pelanggan',
                  'amount': totalUnpaid,
                });
              }
            }
          }
        } catch (e) {
          debugPrint("Background Service: Gagal cek tagihan $customerId - $e");
        }
        // Beri jeda sedikit agar tidak membebani server/device
        await Future.delayed(const Duration(milliseconds: 200));
      }
    } catch (e) {
      debugPrint("Background Service: Error processing customers - $e");
    }
  } else {
    debugPrint("Background Service: Data login/pelanggan tidak lengkap");
  }

  if (billCustomers.isNotEmpty) {
    debugPrint(
      "Background Service: Ditemukan ${billCustomers.length} tagihan. Mengirim notifikasi...",
    );

    // 4. Jika ada, simpan ke Local Storage agar muncul di NotificationPage
    final String? existingData = prefs.getString('notifications');
    List<dynamic> savedNotifications = existingData != null
        ? jsonDecode(existingData)
        : [];

    int badgeCount = 0;
    for (var customer in billCustomers) {
      badgeCount++;

      // Pastikan ID unik dan integer untuk notifikasi
      final int notifId = customer['id'] is int
          ? customer['id']
          : (customer['id'].toString().hashCode);

      final newNotif = {
        'title': 'Tagihan Pelanggan Tersedia',
        'message':
            'Pelanggan ${customer['name']} memiliki tagihan sebesar Rp ${customer['amount']}.',
        'time': '09:00',
        'type': 'bill',
        'isRead': false,
        'timestamp': DateTime.now().toIso8601String(),
        'customerId': customer['id'], // Simpan ID untuk navigasi nanti
      };

      // Tambahkan ke paling atas
      savedNotifications.insert(0, newNotif);

      // 5. Trigger Notifikasi di HP
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
            'bill_channel_id',
            'Tagihan Channel',
            channelDescription: 'Notifikasi untuk tagihan pelanggan',
            importance: Importance.max,
            priority: Priority.high,
            channelShowBadge: true, // Mengaktifkan titik notifikasi di Android
            // Tampilkan logo berwarna di samping notifikasi
            largeIcon: DrawableResourceAndroidBitmap('@mipmap/launcher_icon'),
          );

      // Konfigurasi Badge untuk iOS
      final DarwinNotificationDetails darwinPlatformChannelSpecifics =
          DarwinNotificationDetails(
            presentBadge: true,
            badgeNumber: badgeCount, // Menampilkan angka badge (1, 2, dst)
          );

      final NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: darwinPlatformChannelSpecifics,
      );

      await flutterLocalNotificationsPlugin.show(
        notifId, // ID notifikasi unik
        'Tagihan Pelanggan',
        'Pelanggan ${customer['name']} memiliki tagihan baru.',
        platformChannelSpecifics,
        payload: customer['id']
            .toString(), // Kirim ID sebagai payload notifikasi sistem (string)
      );
    }

    // Simpan kembali list yang sudah diupdate
    await prefs.setString('notifications', jsonEncode(savedNotifications));
  }
}
