import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../login_page.dart';
import '../main.dart';

class SessionHelper {
  /// Memeriksa respons API. Jika token invalid (401 atau pesan error token),
  /// akan melakukan logout otomatis dan mengembalikan false.
  /// Mengembalikan true jika sesi masih valid (atau error lain).
  static Future<bool> checkResponse(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    final responseCode = data['response_code']?.toString();
    final message = data['message']?.toString().toLowerCase() ?? '';

    if (message.contains('token tidak sesuai') ||
        (responseCode == '99' &&
            (message.contains('token') || message.contains('sesi')))) {
      if (context.mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(color: Color(0xFF03E5A2)),
          ),
        );
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('tokenakses');
      await prefs.remove('user_nama');
      await prefs.remove('user_phone');

      await Future.delayed(const Duration(seconds: 1));

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi telah berakhir, silakan login kembali'),
            backgroundColor: Colors.red,
          ),
        );
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
      }
      return false;
    }
    return true;
  }
}
