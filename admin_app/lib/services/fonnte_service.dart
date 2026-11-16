import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class FonnteService {
  static Future<Map<String, dynamic>> sendTestMessage({
    required String token,
    required String targetPhone,
  }) async {
    if (token.trim().isEmpty || targetPhone.trim().isEmpty) {
      return {
        'success': false,
        'message': 'Token Fonnte atau Nomor WhatsApp belum diisi!',
      };
    }

    try {
      final response = await http.post(
        Uri.parse('https://api.fonnte.com/send'),
        headers: {
          'Authorization': token.trim(),
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'target': targetPhone.trim(),
          'message': '🔔 *Test Notifikasi Fonnte Berhasil!* 💖\n\nKoneksi WhatsApp antara aplikasi Will You Be Mine dan akun Fonnte kamu sudah terhubung dengan baik! ✨',
          'countryCode': '62',
        }),
      );

      final resBody = jsonDecode(response.body);
      if (response.statusCode == 200 && resBody['status'] == true) {
        return {
          'success': true,
          'message': 'Pesan test berhasil dikirim ke WhatsApp!',
          'data': resBody,
        };
      } else {
        return {
          'success': false,
          'message': resBody['reason'] ?? 'Gagal mengirim pesan test via Fonnte.',
          'data': resBody,
        };
      }
    } catch (e) {
      debugPrint('Error sending Fonnte test: $e');
      return {
        'success': false,
        'message': 'Error koneksi Fonnte: $e',
      };
    }
  }
}
