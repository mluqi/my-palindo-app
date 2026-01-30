import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dashboard_page.dart';

class PaymentCodePage extends StatefulWidget {
  final String invoiceCode;
  final int amount;
  final String codePayment;
  final String vendor;
  final String channelCode;
  final String channelName;

  const PaymentCodePage({
    super.key,
    required this.invoiceCode,
    required this.amount,
    required this.codePayment,
    required this.vendor,
    required this.channelCode,
    required this.channelName,
  });

  @override
  State<PaymentCodePage> createState() => _PaymentCodePageState();
}

class _PaymentCodePageState extends State<PaymentCodePage> {
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _paymentData;
  final GlobalKey _qrKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _fetchPaymentCode();
  }

  Future<void> _fetchPaymentCode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userPhone = prefs.getString('user_phone') ?? '';
      final token = prefs.getString('tokenakses') ?? '';

      final response = await http.post(
        Uri.parse(
          'https://app.palindo.id/view/model/api/apps/payment_code.php',
        ),
        headers: {
          'Data-User': userPhone,
          'X-Token': token,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'code_payment': widget.codePayment,
          'vendor': widget.vendor,
          'channel_code': widget.channelCode,
        }),
      );

      final data = jsonDecode(response.body);

      if (mounted) {
        setState(() {
          _isLoading = false;
          if (data['response_code'] == '200') {
            _paymentData = data['data'];
          } else {
            _errorMessage = data['message'] ?? 'Gagal memuat kode pembayaran';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Terjadi kesalahan: $e';
        });
      }
    }
  }

  String _formatCurrency(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Kode pembayaran disalin')));
  }

  Future<void> _saveQrImage() async {
    try {
      // Request permissions
      if (await Permission.storage.request().isGranted ||
          await Permission.photos.request().isGranted ||
          await Permission.photosAddOnly.request().isGranted) {
        final boundary =
            _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 3.0);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

        if (byteData != null) {
          final result = await ImageGallerySaverPlus.saveImage(
            byteData.buffer.asUint8List(),
            quality: 100,
            name:
                "QRIS-${widget.invoiceCode}-${DateTime.now().millisecondsSinceEpoch}",
          );

          if (mounted) {
            final isSuccess = result['isSuccess'] ?? false;
            if (isSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('QRIS berhasil disimpan ke galeri'),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Gagal menyimpan QRIS')),
              );
            }
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Izin penyimpanan ditolak')),
          );
        }
      }
    } catch (e) {
      debugPrint('Error saving QR: $e');
    }
  }

  Widget _buildPaymentLogo(String? url, String? channelName) {
    if (channelName != null && channelName.toUpperCase().contains('QRIS')) {
      return SvgPicture.asset('assets/QRIS_logo.svg', fit: BoxFit.contain);
    }

    if (url == null || url.isEmpty) {
      return const Icon(Icons.payment, size: 20, color: Colors.grey);
    }

    // Encode URL untuk menangani spasi (misal: "VA MANDIRI.svg")
    final encodedUrl = Uri.encodeFull(url.trim());

    return SvgPicture.network(
      encodedUrl,
      fit: BoxFit.contain,
      placeholderBuilder: (BuildContext context) => const Center(
        child: Icon(Icons.payment, size: 20, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Pembayaran',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF03E5A2)),
            )
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isLoading = true;
                          _errorMessage = null;
                        });
                        _fetchPaymentCode();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF03E5A2),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Total Amount Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Rp ${_formatCurrency(widget.amount)}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF03E5A2),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange[50],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Bayar sebelum ${_paymentData?['data_expired'] ?? '-'}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange[800],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Payment Code Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_paymentData?['data_logo'] != null)
                              SizedBox(
                                height: 30,
                                child: _buildPaymentLogo(
                                  _paymentData?['data_logo'],
                                  widget.channelName,
                                ),
                              ),
                            const SizedBox(height: 12),
                            Text(
                              widget.channelName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 16),
                        if ((_paymentData?['data_qrcode'] != null &&
                                _paymentData!['data_qrcode']
                                    .toString()
                                    .isNotEmpty) ||
                            (_paymentData?['data_qrurl'] != null &&
                                _paymentData!['data_qrurl']
                                    .toString()
                                    .isNotEmpty)) ...[
                          Text(
                            'Scan QRIS',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 12),
                          RepaintBoundary(
                            key: _qrKey,
                            child:
                                (_paymentData?['data_qrurl'] != null &&
                                    _paymentData!['data_qrurl']
                                        .toString()
                                        .isNotEmpty)
                                ? Container(
                                    color: Colors.white,
                                    child: Image.network(
                                      _paymentData!['data_qrurl'],
                                      width: double.infinity,
                                      fit: BoxFit.fitWidth,
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                            if (loadingProgress == null)
                                              return child;
                                            return const SizedBox(
                                              height: 200,
                                              child: Center(
                                                child:
                                                    CircularProgressIndicator(),
                                              ),
                                            );
                                          },
                                    ),
                                  )
                                : Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Colors.grey.shade200,
                                      ),
                                    ),
                                    child: QrImageView(
                                      data: _paymentData!['data_qrcode'],
                                      version: QrVersions.auto,
                                      size: 200.0,
                                      backgroundColor: Colors.white,
                                    ),
                                  ),
                          ),
                          // const SizedBox(height: 16),
                          // OutlinedButton.icon(
                          //   onPressed: _saveQrImage,
                          //   icon: const Icon(Icons.save_alt_rounded, size: 18),
                          //   label: const Text('Simpan QRIS'),
                          //   style: OutlinedButton.styleFrom(
                          //     foregroundColor: const Color(0xFF03E5A2),
                          //     side: const BorderSide(color: Color(0xFF03E5A2)),
                          //     shape: RoundedRectangleBorder(
                          //       borderRadius: BorderRadius.circular(8),
                          //     ),
                          //   ),
                          // ),
                        ] else ...[
                          Text(
                            'Nomor Virtual Account',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            // Wrap the Text widget with Flexible to prevent overflow
                            children: [
                              Flexible(
                                child: Text(
                                  _paymentData?['data_paycode'] ?? '-',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                onPressed: () => _copyToClipboard(
                                  _paymentData?['data_paycode'] ?? '',
                                ),
                                icon: const Icon(
                                  Icons.copy_rounded,
                                  color: Color(0xFF03E5A2),
                                ),
                                tooltip: 'Salin Kode',
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 16),
                        Text(
                          ((_paymentData?['data_qrcode'] != null &&
                                      _paymentData!['data_qrcode']
                                          .toString()
                                          .isNotEmpty) ||
                                  (_paymentData?['data_qrurl'] != null &&
                                      _paymentData!['data_qrurl']
                                          .toString()
                                          .isNotEmpty))
                              ? 'Scan QRIS di atas menggunakan aplikasi e-wallet atau mobile banking.'
                              : 'Salin kode di atas dan lakukan pembayaran melalui ATM, Internet Banking, atau Mobile Banking.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Done Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        // Kembali ke halaman dashboard (root) dan refresh
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DashboardPage(),
                          ),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF03E5A2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Selesai',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
