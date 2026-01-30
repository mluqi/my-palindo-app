import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'payment_code_page.dart';

class PaymentListPage extends StatefulWidget {
  final String invoiceCode;
  final int amount;

  const PaymentListPage({
    super.key,
    required this.invoiceCode,
    required this.amount,
  });

  @override
  State<PaymentListPage> createState() => _PaymentListPageState();
}

class _PaymentListPageState extends State<PaymentListPage> {
  bool _isLoading = true;
  String? _errorMessage;
  List<dynamic> _paymentChannels = [];

  @override
  void initState() {
    super.initState();
    _fetchPaymentChannels();
  }

  Future<void> _fetchPaymentChannels() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userPhone = prefs.getString('user_phone') ?? '';
      final token = prefs.getString('tokenakses') ?? '';

      final response = await http.post(
        Uri.parse(
          'https://app.palindo.id/view/model/api/apps/payment_list.php',
        ),
        headers: {
          'Data-User': userPhone,
          'X-Token': token,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'invoice_code': widget.invoiceCode}),
      );

      final data = jsonDecode(response.body);

      if (mounted) {
        setState(() {
          _isLoading = false;
          if (data['response_code'] == '200') {
            _paymentChannels = data['data']['payment_channel'] ?? [];
          } else {
            _errorMessage = data['message'] ?? 'Gagal memuat metode pembayaran';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Pilih Pembayaran',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Header Total Tagihan
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Tagihan',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Text(
                  'Rp ${_formatCurrency(widget.amount)}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF03E5A2),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Invoice: ${widget.invoiceCode}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ),

          // List Payment Channels
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF03E5A2)),
                  )
                : _errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text(_errorMessage!),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _isLoading = true;
                              _errorMessage = null;
                            });
                            _fetchPaymentChannels();
                          },
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _paymentChannels.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final channel = _paymentChannels[index];
                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          leading: Container(
                            width: 60,
                            height: 30,
                            padding: const EdgeInsets.all(4),
                            child: _buildPaymentLogo(
                              channel['channel_img'],
                              channel['channel_name'],
                            ),
                          ),
                          title: Text(
                            channel['channel_name'] ?? 'Unknown',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.grey,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PaymentCodePage(
                                  invoiceCode: widget.invoiceCode,
                                  amount: widget.amount,
                                  codePayment: channel['code_payment'] ?? '',
                                  vendor: channel['vendor'] ?? '',
                                  channelCode: channel['channel_code'] ?? '',
                                  channelName: channel['channel_name'] ?? '',
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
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
}
