import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'payment_list_page.dart';

class CustomerDetailPage extends StatefulWidget {
  final Map<String, dynamic> customer;

  const CustomerDetailPage({super.key, required this.customer});

  @override
  State<CustomerDetailPage> createState() => _CustomerDetailPageState();
}

class _CustomerDetailPageState extends State<CustomerDetailPage> {
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _customerData;
  List<dynamic> _bills = [];

  @override
  void initState() {
    super.initState();
    _customerData = Map<String, dynamic>.from(widget.customer);
    if (_customerData!.containsKey('list_tagihan')) {
      _bills = _customerData!['list_tagihan'];
      _isLoading = false;
    }
    _fetchBillDetails(); // Tetap ambil data terbaru di background
  }

  Future<void> _fetchBillDetails() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userPhone = prefs.getString('user_phone') ?? '';
      final token = prefs.getString('tokenakses') ?? '';

      final response = await http.post(
        Uri.parse(
          'https://app.palindo.id/view/model/api/apps/customer_tagihan.php',
        ),
        headers: {
          'Data-User': userPhone,
          'X-Token': token,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'customerid': widget.customer['data_customerid']}),
      );

      final data = jsonDecode(response.body);

      if (mounted) {
        setState(() {
          _isLoading = false;
          if (data['response_code'] == '200') {
            // Simpan list tagihan ke key baru 'list_tagihan' agar tidak menimpa
            // data_tagihan (string nominal) dari dashboard
            _bills = data['data']['data_tagihan'] ?? [];
            if (_customerData != null) {
              _customerData!['list_tagihan'] = _bills;
            }
          } else {
            // Jika gagal tapi kita punya data cache, jangan tampilkan error full screen
            if (_bills.isEmpty) {
              _errorMessage = data['message'] ?? 'Gagal memuat data tagihan';
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          if (_bills.isEmpty) {
            _errorMessage = 'Terjadi kesalahan: $e';
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Kembalikan data terbaru ke halaman sebelumnya
        Navigator.pop(context, _customerData);
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: Text(
            'Detail Pelanggan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.grey[800],
            ),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.grey[800],
          elevation: 1,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.grey[800]),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, _customerData),
          ),
        ),
        body: _isLoading
            ? const _LoadingWidget()
            : (_errorMessage != null && _bills.isEmpty)
            ? _ErrorWidget(
                errorMessage: _errorMessage!,
                onRetry: () {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });
                  _fetchBillDetails();
                },
              )
            : _ContentWidget(
                customerName:
                    _customerData?['data_nama'] ??
                    widget.customer['data_nama'] ??
                    '',
                customerId: widget.customer['data_customerid'] ?? '',
                customerData: _customerData,
                bills: _bills,
                onRefresh: _fetchBillDetails,
              ),
      ),
    );
  }
}

class _LoadingWidget extends StatelessWidget {
  const _LoadingWidget();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(
                const Color(0xFF03E5A2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Memuat detail pelanggan...',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const _ErrorWidget({required this.errorMessage, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red[50],
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: Colors.red[400],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Terjadi Kesalahan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF03E5A2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Coba Lagi',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContentWidget extends StatelessWidget {
  final String customerName;
  final String customerId;
  final Map<String, dynamic>? customerData;
  final List<dynamic> bills;
  final Future<void> Function() onRefresh;

  const _ContentWidget({
    required this.customerName,
    required this.customerId,
    required this.customerData,
    required this.bills,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: const Color(0xFF03E5A2),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Customer Info Card
            _CustomerInfoCard(
              customerName: customerName,
              customerId: customerId,
              customerData: customerData,
            ),
            const SizedBox(height: 20),

            // Connection Status
            _ConnectionStatusCard(customerData: customerData),
            const SizedBox(height: 20),

            // Quick Actions
            const _QuickActionsRow(),
            const SizedBox(height: 20),

            // Usage Summary
            _UsageSummaryCard(customerData: customerData),
            const SizedBox(height: 20),

            // Bills Section
            _BillsSection(bills: bills),
          ],
        ),
      ),
    );
  }
}

class _CustomerInfoCard extends StatelessWidget {
  final String customerName;
  final String customerId;
  final Map<String, dynamic>? customerData;

  const _CustomerInfoCard({
    required this.customerName,
    required this.customerId,
    required this.customerData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF03E5A2),
                  const Color(0xFF03E5A2).withOpacity(0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customerName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.badge_outlined,
                      size: 16,
                      color: Colors.grey[500],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      customerId,
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConnectionStatusCard extends StatelessWidget {
  final Map<String, dynamic>? customerData;

  const _ConnectionStatusCard({required this.customerData});

  @override
  Widget build(BuildContext context) {
    final isConnected = customerData?['data_koneksi'] == 'Terhubung';
    final statusColor = isConnected ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusColor.withOpacity(0.1),
                ),
                child: Icon(
                  isConnected ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                  color: statusColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status Koneksi',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Text(
                      customerData?['data_koneksi'] ?? 'Tidak diketahui',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (customerData?['last_updated'] != null) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey[200]),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.update_rounded, size: 16, color: Colors.grey[500]),
                const SizedBox(width: 8),
                Text(
                  'Terakhir update: ${_formatTimeAgo(customerData?['last_updated'])}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _ActionItem(
            icon: Icons.speed_rounded,
            label: 'Tes\nKecepatan',
            color: Colors.blue,
            onTap: () async {
              final Uri url = Uri.parse('https://www.speedtest.net/');
              try {
                if (!await launchUrl(
                  url,
                  mode: LaunchMode.externalApplication,
                )) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Gagal membuka halaman Speedtest'),
                      ),
                    );
                  }
                }
              } catch (e) {
                debugPrint('Gagal membuka URL: $e');
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Gagal membuka browser. Silakan restart aplikasi.',
                      ),
                    ),
                  );
                }
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionItem(
            icon: Icons.router_rounded,
            label: 'Kelola\nJaringan',
            color: Colors.orange,
            onTap: null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionItem(
            icon: Icons.support_agent_rounded,
            label: 'Bantuan',
            color: Colors.green,
            onTap: null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionItem(
            icon: Icons.grid_view_rounded,
            label: 'Lainnya',
            color: Colors.purple,
            onTap: null,
          ),
        ),
      ],
    );
  }
}

class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _ActionItem({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null;
    final displayColor = isEnabled ? color : Colors.grey;
    final textColor = isEnabled ? Colors.grey[700] : Colors.grey[400];

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Icon(icon, color: displayColor, size: 28),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: textColor,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _UsageSummaryCard extends StatelessWidget {
  final Map<String, dynamic>? customerData;

  const _UsageSummaryCard({required this.customerData});

  @override
  Widget build(BuildContext context) {
    final uploadGB =
        double.tryParse(customerData?['data_upload']?.toString() ?? '0') ?? 0;
    final downloadGB =
        double.tryParse(customerData?['data_download']?.toString() ?? '0') ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Penggunaan Data',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 150,
            child: _DataUsageChart(upload: uploadGB, download: downloadGB),
          ),
        ],
      ),
    );
  }
}

class _BillsSection extends StatelessWidget {
  final List<dynamic> bills;

  const _BillsSection({required this.bills});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daftar Tagihan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${bills.length} tagihan ditemukan',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 16),
        if (bills.isEmpty)
          _EmptyBillsWidget()
        else
          Column(
            children: bills.asMap().entries.map((entry) {
              final index = entry.key;
              final bill = entry.value;
              return _BillCard(bill: bill, index: index + 1);
            }).toList(),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _EmptyBillsWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, // Ambil lebar penuh parent
      margin: const EdgeInsets.symmetric(
        horizontal: 4,
      ), // Beri jarak kanan kiri
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.receipt_long_rounded, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Tidak ada tagihan',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Semua tagihan telah dilunasi',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _BillCard extends StatelessWidget {
  final dynamic bill;
  final int index;

  const _BillCard({required this.bill, required this.index});

  @override
  Widget build(BuildContext context) {
    // Parse bill data based on actual structure
    final billData = _parseBillData(bill);
    final isPaid = billData['status'] == 'LUNAS';
    final amount = billData['amount'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPaid ? Colors.grey.shade200 : Colors.orange.shade100,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon Container
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isPaid
                        ? Colors.green.shade50
                        : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isPaid
                        ? Icons.check_circle_outline_rounded
                        : Icons.receipt_long_rounded,
                    color: isPaid
                        ? Colors.green.shade600
                        : Colors.orange.shade600,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              billData['period'] ?? 'Tagihan #$index',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                          ),
                          if (isPaid)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: Colors.green.shade100,
                                ),
                              ),
                              child: Text(
                                'LUNAS',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        billData['description'] ?? bill.toString(),
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Tagihan',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Rp ${_formatCurrency(amount)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isPaid
                                      ? Colors.grey.shade800
                                      : Colors.orange.shade700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Action Button Area for Unpaid Bills
          if (!isPaid)
            Container(
              decoration: BoxDecoration(
                color: Colors.orange.shade50.withOpacity(0.3),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: Colors.orange.shade700,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Segera lakukan pembayaran',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.orange.shade800,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 36,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PaymentListPage(
                              invoiceCode: billData['description'],
                              amount: amount,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[400],
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Bayar Sekarang',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Map<String, dynamic> _parseBillData(dynamic bill) {
    // Implement parsing based on actual bill structure
    if (bill is Map) {
      // Handle API response structure
      if (bill.containsKey('invoice_code') ||
          bill.containsKey('sisa_tagihan')) {
        final amount =
            int.tryParse(bill['sisa_tagihan']?.toString() ?? '0') ?? 0;
        return {
          'period': bill['invoice_date'] ?? 'Tagihan',
          'amount': amount,
          'status': amount <= 0 ? 'LUNAS' : 'BELUM BAYAR',
          'description': bill['invoice_code'] ?? '',
        };
      }

      return {
        'period': bill['period'] ?? 'Tagihan',
        'amount': int.tryParse(bill['amount']?.toString() ?? '0') ?? 0,
        'status': bill['status'] ?? 'BELUM BAYAR',
        'description': bill['description'] ?? bill.toString(),
      };
    } else if (bill is String) {
      // Try to extract amount from string
      final regex = RegExp(r'Rp?\s*(\d+(?:\.\d+)*)');
      final match = regex.firstMatch(bill);
      final amount = match != null
          ? int.tryParse(match.group(1)?.replaceAll('.', '') ?? '0') ?? 0
          : 0;

      return {
        'period': 'Tagihan',
        'amount': amount,
        'status': bill.toLowerCase().contains('lunas')
            ? 'LUNAS'
            : 'BELUM BAYAR',
        'description': bill,
      };
    }

    return {
      'period': 'Tagihan',
      'amount': 0,
      'status': 'BELUM BAYAR',
      'description': bill.toString(),
    };
  }
}

String _formatCurrency(int amount) {
  return amount.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]}.',
  );
}

String _formatTimeAgo(dynamic timestamp) {
  if (timestamp == null) return 'Baru saja';

  try {
    final now = DateTime.now();
    DateTime lastUpdated;

    if (timestamp is int) {
      lastUpdated = DateTime.fromMillisecondsSinceEpoch(timestamp);
    } else if (timestamp is String) {
      lastUpdated = DateTime.parse(timestamp);
    } else {
      return 'Baru saja';
    }

    final difference = now.difference(lastUpdated);

    if (difference.inMinutes < 1) return 'Baru saja';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m lalu';
    if (difference.inHours < 24) return '${difference.inHours}j lalu';
    if (difference.inDays < 7) return '${difference.inDays}h lalu';

    return '${lastUpdated.day}/${lastUpdated.month}/${lastUpdated.year}';
  } catch (e) {
    return 'Baru saja';
  }
}

class _DataUsageChart extends StatefulWidget {
  final double upload;
  final double download;

  const _DataUsageChart({required this.upload, required this.download});

  @override
  State<_DataUsageChart> createState() => _DataUsageChartState();
}

class _DataUsageChartState extends State<_DataUsageChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.upload + widget.download;
    final safeTotal = total == 0 ? 1.0 : total;
    final uploadPct = widget.upload / safeTotal;
    final downloadPct = widget.download / safeTotal;

    return Row(
      children: [
        // Chart
        SizedBox(
          width: 150,
          height: 150,
          child: Stack(
            children: [
              Center(
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: _DonutChartPainter(
                          uploadPct: uploadPct,
                          downloadPct: downloadPct,
                          uploadColor: Colors.blue,
                          downloadColor: Colors.purple,
                          bgColor: Colors.grey[100]!,
                          animationValue: _animation.value,
                        ),
                      );
                    },
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Text(
                      '${total.toStringAsFixed(1)} GB',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        // Legend
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(
                color: Colors.blue,
                label: 'Upload',
                value: widget.upload,
                percentage: uploadPct,
              ),
              const SizedBox(height: 16),
              _LegendItem(
                color: Colors.purple,
                label: 'Download',
                value: widget.download,
                percentage: downloadPct,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final double value;
  final double percentage;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.value,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            Row(
              children: [
                Text(
                  '${value.toStringAsFixed(1)} GB',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '(${(percentage * 100).toStringAsFixed(0)}%)',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final double uploadPct;
  final double downloadPct;
  final Color uploadColor;
  final Color downloadColor;
  final Color bgColor;
  final double animationValue;

  _DonutChartPainter({
    required this.uploadPct,
    required this.downloadPct,
    required this.uploadColor,
    required this.downloadColor,
    required this.bgColor,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 16.0;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw background circle
    paint.color = bgColor;
    canvas.drawCircle(center, radius, paint);

    if (uploadPct == 0 && downloadPct == 0) return;

    double startAngle = -90 * (3.1415926535 / 180);

    // Draw Upload
    if (uploadPct > 0) {
      paint.color = uploadColor;
      final sweepAngle = (uploadPct * 2 * 3.1415926535) * animationValue;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }

    // Draw Download
    if (downloadPct > 0) {
      paint.color = downloadColor;
      final sweepAngle = (downloadPct * 2 * 3.1415926535) * animationValue;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
