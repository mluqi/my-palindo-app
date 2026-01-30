import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'customer_detail_page.dart';
import 'dashboard_page.dart';
import 'widgets/customer_card.dart';

class CustomerListPage extends StatefulWidget {
  final List<Map<String, dynamic>> initialCustomers;

  const CustomerListPage({super.key, required this.initialCustomers});

  @override
  State<CustomerListPage> createState() => _CustomerListPageState();
}

class _CustomerListPageState extends State<CustomerListPage> {
  late List<Map<String, dynamic>> _customers;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _customers = List.from(widget.initialCustomers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _saveCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_customers', jsonEncode(_customers));
  }

  Future<void> _refreshCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    final userPhone = prefs.getString('user_phone') ?? '';
    final token = prefs.getString('tokenakses') ?? '';

    if (userPhone.isEmpty || token.isEmpty) return;

    List<Future<Map<String, dynamic>>> futures = [];

    for (var customer in _customers) {
      futures.add(_fetchCustomerData(customer, userPhone, token));
    }

    if (futures.isEmpty) return;

    final results = await Future.wait(futures);

    if (mounted) {
      setState(() {
        _customers = results;
      });
      _saveCustomers();
    }
  }

  Future<void> _refreshSingleCustomer(int index) async {
    if (index < 0 || index >= _customers.length) return;

    final prefs = await SharedPreferences.getInstance();
    final userPhone = prefs.getString('user_phone') ?? '';
    final token = prefs.getString('tokenakses') ?? '';

    if (userPhone.isEmpty || token.isEmpty) return;

    final customer = _customers[index];
    final newData = await _fetchCustomerData(customer, userPhone, token);

    if (mounted) {
      setState(() {
        _customers[index] = newData;
      });
      _saveCustomers();
    }
  }

  Future<Map<String, dynamic>> _fetchCustomerData(
    Map<String, dynamic> oldData,
    String userPhone,
    String token,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(
          'https://app.palindo.id/view/model/api/apps/customer_info.php',
        ),
        headers: {
          'Data-User': userPhone,
          'X-Token': token,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'customerid': oldData['data_customerid']}),
      );

      final data = jsonDecode(response.body);
      if (data['response_code'] == '200') {
        final newData = Map<String, dynamic>.from(data['data']);
        newData['last_updated'] = DateTime.now().millisecondsSinceEpoch;
        return newData;
      }
    } catch (e) {
      // ignore
    }
    return oldData;
  }

  void _showCheckCustomerModal() async {
    final existingIds = _customers
        .map((c) => c['data_customerid']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toList();

    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: CheckCustomerSheet(existingCustomerIds: existingIds),
      ),
    );

    if (result != null && result is Map) {
      final Map<String, dynamic> customerData = Map<String, dynamic>.from(
        result,
      );
      customerData['last_updated'] = DateTime.now().millisecondsSinceEpoch;

      setState(() {
        _customers.add(customerData);
      });
      _saveCustomers();
    }
  }

  List<Map<String, dynamic>> get _filteredCustomers {
    if (_searchQuery.isEmpty) {
      return _customers;
    }
    return _customers.where((customer) {
      final name = (customer['data_nama'] ?? '').toString().toLowerCase();
      final id = (customer['data_customerid'] ?? '').toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || id.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filteredCustomers;

    return WillPopScope(
      onWillPop: () async {
        ScaffoldMessenger.of(context).clearSnackBars();
        Navigator.pop(context, _customers);
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Text(
            'Daftar Pelanggan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0045e7), Color(0xFF03E5A2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButton: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF0045e7), Color(0xFF03E5A2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF03E5A2).withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _showCheckCustomerModal,
              customBorder: const CircleBorder(),
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ),
        body: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              color: Colors.grey[50],
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari nama atau ID pelanggan...',
                  hintStyle: TextStyle(color: Colors.grey[500]),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color.fromARGB(255, 186, 186, 186),
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF03E5A2),
                      width: 1.5,
                    ),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshCustomers,
                color: const Color(0xFF03E5A2),
                child: filteredList.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 64,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Pelanggan tidak ditemukan',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          final customer = filteredList[index];
                          final originalIndex = _customers.indexOf(customer);

                          return Dismissible(
                            key: Key(
                              customer['data_customerid'] ??
                                  customer.hashCode.toString(),
                            ),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20.0),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            onDismissed: (direction) {
                              final deletedItem = customer;
                              setState(() {
                                _customers.remove(deletedItem);
                              });
                              _saveCustomers();
                              ScaffoldMessenger.of(context).clearSnackBars();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  duration: const Duration(seconds: 2),
                                  content: Text(
                                    '${deletedItem['data_nama']} dihapus',
                                  ),
                                  action: SnackBarAction(
                                    label: 'Batal',
                                    onPressed: () {
                                      setState(() {
                                        if (originalIndex >= 0 &&
                                            originalIndex <=
                                                _customers.length) {
                                          _customers.insert(
                                            originalIndex,
                                            deletedItem,
                                          );
                                        } else {
                                          _customers.add(deletedItem);
                                        }
                                      });
                                      _saveCustomers();
                                    },
                                  ),
                                ),
                              );
                            },
                            child: InkWell(
                              onTap: () {
                                Navigator.push<Map<String, dynamic>>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        CustomerDetailPage(customer: customer),
                                  ),
                                ).then((updatedData) {
                                  // Cari index di list utama karena list yang ditampilkan mungkin hasil filter
                                  final masterIndex = _customers.indexWhere(
                                    (c) =>
                                        c['data_customerid'] ==
                                        customer['data_customerid'],
                                  );

                                  if (masterIndex != -1) {
                                    if (updatedData != null) {
                                      setState(() {
                                        _customers[masterIndex] = updatedData;
                                      });
                                      _saveCustomers();
                                    }
                                    _refreshSingleCustomer(masterIndex);
                                  }
                                });
                              },
                              child: CustomerCard(customer: customer),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
