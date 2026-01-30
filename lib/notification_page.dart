import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'customer_detail_page.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  List<Map<String, dynamic>> notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs
        .reload(); // Paksa reload agar data dari background service terbaca
    final String? data = prefs.getString('notifications');

    if (data != null) {
      setState(() {
        notifications = List<Map<String, dynamic>>.from(jsonDecode(data));
        isLoading = false;
      });
    } else {
      // Jika kosong, bisa gunakan data dummy awal atau biarkan kosong
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _deleteNotification(int index) async {
    setState(() {
      notifications.removeAt(index);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('notifications', jsonEncode(notifications));
  }

  void _onNotificationTap(Map<String, dynamic> notif) async {
    if (notif['customerId'] != null) {
      final prefs = await SharedPreferences.getInstance();
      final String? savedCustomersJson = prefs.getString('saved_customers');
      if (savedCustomersJson != null) {
        final List<dynamic> localCustomers = jsonDecode(savedCustomersJson);
        final customer = localCustomers.firstWhere(
          (c) => c['data_customerid'] == notif['customerId'],
          orElse: () => null,
        );

        if (customer != null && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CustomerDetailPage(customer: customer),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Notifikasi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 64,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada notifikasi',
                    style: TextStyle(color: Colors.grey[500], fontSize: 16),
                  ),
                ],
              ),
            )
          : ListView.separated(
              itemCount: notifications.length,
              separatorBuilder: (context, index) =>
                  Divider(height: 1, color: Colors.grey[200]),
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return Dismissible(
                  key: Key(notif['timestamp'] ?? UniqueKey().toString()),
                  direction:
                      DismissDirection.endToStart, // Swipe dari kanan ke kiri
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    _deleteNotification(index);
                  },
                  child: _NotificationItem(
                    notification: notif,
                    onTap: () => _onNotificationTap(notif),
                  ),
                );
              },
            ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final Map<String, dynamic> notification;
  final VoidCallback? onTap;

  const _NotificationItem({required this.notification, this.onTap});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;

    switch (notification['type']) {
      case 'bill':
        icon = Icons.receipt_long_rounded;
        color = Colors.orange;
        break;
      case 'payment':
        icon = Icons.check_circle_outline_rounded;
        color = Colors.green;
        break;
      case 'promo':
        icon = Icons.local_offer_outlined;
        color = Colors.blue;
        break;
      case 'reminder':
        icon = Icons.access_alarm_rounded;
        color = Colors.red;
        break;
      default:
        icon = Icons.notifications_outlined;
        color = Colors.grey;
    }

    final isRead = notification['isRead'] as bool;

    return Container(
      color: isRead ? Colors.white : Colors.blue[50]!.withOpacity(0.3),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            notification['title'],
                            style: TextStyle(
                              fontWeight: isRead
                                  ? FontWeight.w600
                                  : FontWeight.bold,
                              fontSize: 15,
                              color: const Color(0xFF1A1A1A),
                            ),
                          ),
                        ),
                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification['message'],
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      notification['time'],
                      style: TextStyle(color: Colors.grey[400], fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
