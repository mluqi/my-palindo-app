import 'package:flutter/material.dart';

class CustomerCard extends StatelessWidget {
  final Map<String, dynamic> customer;

  const CustomerCard({Key? key, required this.customer}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isConnected = customer['data_koneksi'] == 'Terhubung';
    final billAmount =
        double.tryParse(customer['data_tagihan']?.toString() ?? '0') ?? 0;
    final uploadGB =
        double.tryParse(customer['data_upload']?.toString() ?? '0') ?? 0;
    final downloadGB =
        double.tryParse(customer['data_download']?.toString() ?? '0') ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header dengan nama, ID, dan status
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status indicator dot
                Container(
                  margin: const EdgeInsets.only(top: 4, right: 10),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isConnected ? Colors.green : Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              customer['data_nama'] ?? 'Unknown',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                                height: 1.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Status text and icon
                          Container(
                            // Use a Row to combine icon and text
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isConnected
                                  ? Colors.green[50]
                                  : Colors.orange[50],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            // Use a Row to combine icon and text
                            child: Row(
                              children: [
                                Icon(
                                  isConnected
                                      ? Icons.wifi_rounded
                                      : Icons.wifi_off_rounded,
                                  color: isConnected
                                      ? Colors.green[800]
                                      : Colors.orange[800],
                                  size: 12,
                                ),
                                const SizedBox(
                                  width: 4,
                                ), // Spacing between icon and text
                                Text(
                                  isConnected ? 'Terhubung' : 'Terputus',
                                  style: TextStyle(
                                    color: isConnected
                                        ? Colors.green[800]
                                        : Colors.orange[800],
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ID: ${customer['data_customerid'] ?? '-'}',
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Container untuk Tagihan dan Data Usage dengan ukuran sama
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200, width: 1),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    // Tagihan Section
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: billAmount > 0
                              ? Colors.orange[50]
                              : Colors.green[50],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                            bottomLeft: Radius.circular(10),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  billAmount > 0
                                      ? Icons.receipt
                                      : Icons.check_circle,
                                  color: billAmount > 0
                                      ? Colors.orange[700]
                                      : Colors.green[700],
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Tagihan',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: billAmount > 0
                                        ? Colors.orange[800]
                                        : Colors.green[800],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Rp ${_formatCurrency(billAmount.toInt())}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: billAmount > 0
                                    ? Colors.orange[900]
                                    : Colors.green[900],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                billAmount > 0 ? 'Belum bayar' : 'Lunas',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: billAmount > 0
                                      ? Colors.orange[700]
                                      : Colors.green[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Divider vertikal
                    Container(width: 1, color: Colors.grey.shade200),

                    // Data Usage Section
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.data_usage,
                                  color: Colors.blue[700],
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Data Usage',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.blue[800],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildCompactDataItem(
                                  icon: Icons.cloud_upload,
                                  value: uploadGB,
                                  color: Colors.blue,
                                  label: 'UP',
                                ),
                                _buildCompactDataItem(
                                  icon: Icons.cloud_download,
                                  value: downloadGB,
                                  color: Colors.purple,
                                  label: 'DOWN',
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                'Total: ${(uploadGB + downloadGB).toStringAsFixed(1)} GB',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.blue[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactDataItem({
    required IconData icon,
    required double value,
    required Color color,
    required String label,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 12),
            const SizedBox(width: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '${value.toStringAsFixed(1)} GB',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  String _formatCurrency(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}
