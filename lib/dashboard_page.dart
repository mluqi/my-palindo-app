import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:my_palindo_app/widgets/customer_card.dart';

import 'customer_detail_page.dart';
import 'customer_list_page.dart';
import 'login_page.dart';
import 'news_detail_page.dart';
import 'notification_page.dart';
import 'utils/session_helper.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[HomeTab(), ProfileTab()];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showServicesModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const ServicesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: CustomBottomNavigation(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
        onMenuTapped: _showServicesModal,
      ),
    );
  }
}

class CustomBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;
  final VoidCallback onMenuTapped;

  const CustomBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
    required this.onMenuTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 80,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: Icons.home_rounded,
                label: 'Beranda',
                index: 0,
                isSelected: selectedIndex == 0,
              ),
              _buildCenterButton(),
              _buildNavItem(
                icon: Icons.person_rounded,
                label: 'Profil',
                index: 1,
                isSelected: selectedIndex == 1,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => onItemTapped(index),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 1.0, end: isSelected ? 1.2 : 1.0),
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: Icon(
                    icon,
                    color: isSelected ? const Color(0xFF03E5A2) : Colors.grey,
                    size: 28,
                  ),
                );
              },
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              style: TextStyle(
                color: isSelected ? const Color(0xFF03E5A2) : Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterButton() {
    return GestureDetector(
      onTap: onMenuTapped,
      child: Container(
        width: 56,
        height: 56,
        margin: const EdgeInsets.only(bottom: 8),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [Color(0xFF0045e7), Color(0xFF03E5A2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF03E5A2),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.grid_view_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}

class ServicesSheet extends StatefulWidget {
  const ServicesSheet({super.key});

  @override
  State<ServicesSheet> createState() => _ServicesSheetState();
}

class _ServicesSheetState extends State<ServicesSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.5, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/background_login.png'),
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Layanan PPOB',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          Stack(
            children: [
              IgnorePointer(
                child: Opacity(
                  opacity: 0.3,
                  child: GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 4,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 16,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildServiceItem(
                        Icons.phone_android,
                        'Pulsa',
                        Colors.orange,
                      ),
                      _buildServiceItem(Icons.wifi, 'Paket Data', Colors.blue),
                      _buildServiceItem(
                        Icons.lightbulb,
                        'Listrik',
                        Colors.yellow[700]!,
                      ),
                      _buildServiceItem(Icons.water_drop, 'PDAM', Colors.cyan),
                      _buildServiceItem(
                        Icons.gamepad,
                        'Voucher',
                        Colors.purple,
                      ),
                      _buildServiceItem(Icons.tv, 'TV Kabel', Colors.red),
                      _buildServiceItem(
                        Icons.health_and_safety,
                        'BPJS',
                        Colors.green,
                      ),
                      _buildServiceItem(
                        Icons.more_horiz,
                        'Lainnya',
                        Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: FadeTransition(
                    opacity: _animation,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Coming Soon',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildServiceItem(IconData icon, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  String _userName = '';
  String _userPhone = '';

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_nama') ?? 'User';
      _userPhone = prefs.getString('user_phone') ?? '';
    });
  }

  Future<void> _logout() async {
    final bool? shouldLogout = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          gradient: LinearGradient(
            colors: [Color(0xFF0045e7), Color(0xFF03E5A2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Konfirmasi Logout',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Apakah Anda yakin ingin keluar dari aplikasi?',
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.white.withOpacity(0.5)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Batal',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Keluar',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (shouldLogout == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('tokenakses');
      await prefs.remove('user_nama');
      await prefs.remove('user_phone');

      if (!context.mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Profil',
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(bottom: 20),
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
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: const Color(0xFF03E5A2).withOpacity(0.1),
                  child: const Icon(
                    Icons.person,
                    size: 32,
                    color: Color(0xFF03E5A2),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _userPhone,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(
              Icons.lock_outline_rounded,
              color: Color(0xFF03E5A2),
            ),
            title: const Text(
              'Ubah Password',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (context) => Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: const ChangePasswordSheet(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.red),
            title: const Text(
              'Keluar Aplikasi',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
            ),
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onTap: _logout,
          ),
        ],
      ),
    );
  }
}

class ChangePasswordSheet extends StatefulWidget {
  const ChangePasswordSheet({super.key});

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final _pass1Controller = TextEditingController();
  final _pass2Controller = TextEditingController();
  bool _isLoading = false;
  bool _obscurePass1 = true;
  bool _obscurePass2 = true;
  String? _resultMessage;
  bool _isSuccess = false;

  @override
  void dispose() {
    _pass1Controller.dispose();
    _pass2Controller.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (_pass1Controller.text.isEmpty || _pass2Controller.text.isEmpty) {
      setState(() {
        _isSuccess = false;
        _resultMessage = 'Mohon isi semua kolom password';
      });
      return;
    }

    if (_pass1Controller.text != _pass2Controller.text) {
      setState(() {
        _isSuccess = false;
        _resultMessage = 'Konfirmasi password tidak sama';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _resultMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userPhone = prefs.getString('user_phone') ?? '';
      final token = prefs.getString('tokenakses') ?? '';

      final response = await http.post(
        Uri.parse(
          'https://app.palindo.id/view/model/api/apps/changepassword.php',
        ),
        headers: {
          'Data-User': userPhone,
          'X-Token': token,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'pass1': _pass1Controller.text,
          'pass2': _pass2Controller.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (data['response_code'] == '200') {
        setState(() {
          _isSuccess = true;
          _resultMessage = data['message'] ?? 'Password berhasil diubah';
          _pass1Controller.clear();
          _pass2Controller.clear();
        });

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.pop(context);
        });
      } else if (!await SessionHelper.checkResponse(context, data)) {
        return;
      } else {
        setState(() {
          _isSuccess = false;
          _resultMessage = data['message'] ?? 'Gagal mengubah password';
        });
      }
    } catch (e) {
      setState(() {
        _isSuccess = false;
        _resultMessage = 'Terjadi kesalahan: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        gradient: LinearGradient(
          colors: [Color(0xFF0045e7), Color(0xFF03E5A2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ubah Password',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildPasswordField(
            controller: _pass1Controller,
            label: 'Password Baru',
            obscureText: _obscurePass1,
            onToggleVisibility: () {
              setState(() {
                _obscurePass1 = !_obscurePass1;
              });
            },
          ),
          const SizedBox(height: 16),
          _buildPasswordField(
            controller: _pass2Controller,
            label: 'Konfirmasi Password',
            obscureText: _obscurePass2,
            onToggleVisibility: () {
              setState(() {
                _obscurePass2 = !_obscurePass2;
              });
            },
          ),
          const SizedBox(height: 24),
          if (_resultMessage != null)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: _isSuccess
                    ? Colors.green.withOpacity(0.2)
                    : Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isSuccess ? Icons.check_circle : Icons.error_outline,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _resultMessage!,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _changePassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0045e7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Color(0xFF0045e7),
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Simpan Password',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              style: const TextStyle(fontSize: 16, color: Colors.white),
              decoration: InputDecoration(
                labelText: label,
                border: InputBorder.none,
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                suffixIcon: IconButton(
                  icon: Icon(
                    obscureText
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: Colors.white.withOpacity(0.7),
                  ),
                  onPressed: onToggleVisibility,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _userName = 'User';
  List<Map<String, dynamic>> _savedCustomers = [];
  int _unreadNotifications = 3;
  List<Map<String, dynamic>> _newsData = [];
  bool _isNewsLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadCustomers().then((_) {
      _refreshCustomers();
    });
    _fetchNews();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_nama') ?? 'User';
    });
  }

  Future<void> _loadCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? customersJson = prefs.getString('saved_customers');
    if (customersJson != null) {
      setState(() {
        final List<dynamic> decoded = jsonDecode(customersJson);
        _savedCustomers = decoded
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      });
    }
  }

  Future<void> _saveCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_customers', jsonEncode(_savedCustomers));
  }

  Future<void> _refreshCustomers() async {
    final prefs = await SharedPreferences.getInstance();
    final userPhone = prefs.getString('user_phone') ?? '';
    final token = prefs.getString('tokenakses') ?? '';

    if (userPhone.isEmpty || token.isEmpty) return;

    List<Future<Map<String, dynamic>>> futures = [];

    for (var customer in _savedCustomers) {
      futures.add(_fetchCustomerData(customer, userPhone, token));
    }

    if (futures.isEmpty) return;

    final results = await Future.wait(futures);

    if (mounted) {
      setState(() {
        _savedCustomers = results;
      });
      _saveCustomers();
    }
  }

  Future<void> _refreshSingleCustomer(int index) async {
    if (index < 0 || index >= _savedCustomers.length) return;

    final prefs = await SharedPreferences.getInstance();
    final userPhone = prefs.getString('user_phone') ?? '';
    final token = prefs.getString('tokenakses') ?? '';

    if (userPhone.isEmpty || token.isEmpty) return;

    final customer = _savedCustomers[index];
    final newData = await _fetchCustomerData(customer, userPhone, token);

    if (mounted) {
      setState(() {
        _savedCustomers[index] = newData;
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

  Future<void> _fetchNews() async {
    final prefs = await SharedPreferences.getInstance();
    final userPhone = prefs.getString('user_phone') ?? '';
    final token = prefs.getString('tokenakses') ?? '';

    if (userPhone.isEmpty || token.isEmpty) {
      if (mounted) {
        setState(() {
          _isNewsLoading = false;
        });
      }
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('https://app.palindo.id/view/model/api/apps/information.php'),
        headers: {
          'Data-User': userPhone,
          'X-Token': token,
          'Content-Type': 'application/json',
        },
      );

      final data = jsonDecode(response.body);
      if (data['data'] != null && data['data']['informasi'] is List) {
        final List<dynamic> rawNews = data['data']['informasi'];
        if (mounted) {
          setState(() {
            _newsData = rawNews.map((item) {
              final String type = item['type'] ?? 'Informasi';
              return {
                'title': item['judul'] ?? '',
                'category': type,
                'date': item['tanggal'] ?? '',
                'description': item['deskripsi'] ?? '',
                'color': _getCategoryColor(type),
                'icon': _getCategoryIcon(type),
              };
            }).toList();
            _isNewsLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isNewsLoading = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching news: $e');
      if (mounted) {
        setState(() {
          _isNewsLoading = false;
        });
      }
    }
  }

  MaterialColor _getCategoryColor(String type) {
    switch (type) {
      case 'Maintenance':
        return Colors.orange;
      case 'Gangguan':
        return Colors.red;
      case 'Promosi':
        return Colors.green;
      case 'Informasi':
      default:
        return Colors.blue;
    }
  }

  IconData _getCategoryIcon(String type) {
    switch (type) {
      case 'Maintenance':
        return Icons.build_circle_rounded;
      case 'Gangguan':
        return Icons.warning_rounded;
      case 'Promosi':
        return Icons.local_offer_rounded;
      case 'Informasi':
      default:
        return Icons.info_rounded;
    }
  }

  void _showCheckCustomerModal() async {
    final existingIds = _savedCustomers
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
        _savedCustomers.add(customerData);
      });
      _saveCustomers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Image.asset('assets/palindo-white.png', height: 32),
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0045e7), Color(0xFF03E5A2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined, color: Colors.white),
                if (_unreadNotifications > 0)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Center(
                        child: Text(
                          '$_unreadNotifications',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              setState(() {
                _unreadNotifications = 0;
              });
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshCustomers,
        color: const Color(0xFF03E5A2),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_savedCustomers.isEmpty)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_search_rounded,
                        size: 60,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Belum ada pelanggan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        'Tambahkan pelanggan pertama Anda dengan menekan tombol + di bawah',
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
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
                          child: const Padding(
                            padding: EdgeInsets.all(16),
                            child: Icon(
                              Icons.add,
                              size: 32,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              )
            else ...[
              ..._savedCustomers.take(2).map((customer) {
                final index = _savedCustomers.indexOf(customer);
                return Dismissible(
                  key: Key(customer['data_customerid'] ?? index.toString()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20.0),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    final deletedItem = customer;
                    setState(() {
                      _savedCustomers.remove(customer);
                    });
                    _saveCustomers();
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 2),
                        content: Text('${deletedItem['data_nama']} dihapus'),
                        action: SnackBarAction(
                          label: 'Batal',
                          onPressed: () {
                            setState(() {
                              _savedCustomers.insert(index, deletedItem);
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
                        if (updatedData != null) {
                          setState(() {
                            _savedCustomers[index] = updatedData;
                          });
                          _saveCustomers();
                        }
                        // Refresh data pelanggan ini untuk cek status terbaru (misal setelah bayar)
                        _refreshSingleCustomer(index);
                      });
                    },
                    child: CustomerCard(customer: customer),
                  ),
                );
              }),
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: _showCheckCustomerModal,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0045e7), Color(0xFF03E5A2)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF03E5A2).withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                    if (_savedCustomers.length > 2) ...[
                      const SizedBox(width: 12),
                      Container(
                        height: 26,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0045e7), Color(0xFF03E5A2)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF03E5A2).withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(25),
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CustomerListPage(
                                    initialCustomers: _savedCustomers,
                                  ),
                                ),
                              );

                              if (result != null &&
                                  result is List<Map<String, dynamic>>) {
                                setState(() {
                                  _savedCustomers = result;
                                });
                                _saveCustomers();
                              } else {
                                _loadCustomers();
                              }
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Center(
                                child: Text(
                                  'Lihat Semua Pelanggan',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'Palindo News',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 160,
              child: _isNewsLoading
                  ? ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: 3, // Tampilkan 3 skeleton
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) =>
                          const _NewsSkeletonCard(),
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: _newsData.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final news = _newsData[index];
                        final color = news['color'] as MaterialColor;
                        return Container(
                          width: 260,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: color[50],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: color[100]!),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      news['icon'],
                                      color: color[700],
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      news['title'],
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: color[900],
                                        fontSize: 14,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                news['date'],
                                style: TextStyle(
                                  fontSize: 10,
                                  color: color[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Expanded(
                                child: Text(
                                  news['description'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: color[800],
                                    height: 1.4,
                                  ),
                                  textAlign: TextAlign.justify,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          NewsDetailPage(news: news),
                                    ),
                                  );
                                },
                                child: Row(
                                  children: [
                                    Text(
                                      'Lihat Detail',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: color[700],
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 14,
                                      color: color[700],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewsSkeletonCard extends StatelessWidget {
  const _NewsSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(width: 100, height: 10, color: Colors.white),
            const SizedBox(height: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 10,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 4),
                  Container(height: 10, width: 150, color: Colors.white),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(width: 80, height: 10, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class CheckCustomerSheet extends StatefulWidget {
  final List<String> existingCustomerIds;

  const CheckCustomerSheet({super.key, required this.existingCustomerIds});

  @override
  State<CheckCustomerSheet> createState() => _CheckCustomerSheetState();
}

class _CheckCustomerSheetState extends State<CheckCustomerSheet> {
  final _customerIdController = TextEditingController();
  bool _isLoading = false;
  String? _resultMessage;
  bool _isSuccess = false;

  @override
  void dispose() {
    _customerIdController.dispose();
    super.dispose();
  }

  Future<void> _checkCustomer() async {
    if (_customerIdController.text.isEmpty) {
      setState(() {
        _isSuccess = false;
        _resultMessage = 'Mohon masukkan Customer ID';
      });
      return;
    }

    if (widget.existingCustomerIds.contains(_customerIdController.text)) {
      setState(() {
        _isSuccess = false;
        _resultMessage = 'Pelanggan sudah ditambahkan sebelumnya';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _resultMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userPhone = prefs.getString('user_phone') ?? '';
      final token = prefs.getString('tokenakses') ?? '';

      final response = await http.post(
        Uri.parse(
          'https://app.palindo.id/view/model/api/apps/customer_info.php',
        ),
        headers: {
          'Data-User': userPhone,
          'X-Token': token,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'customerid': _customerIdController.text}),
      );

      final data = jsonDecode(response.body);

      if (data['response_code'] == '200') {
        final customerData = data['data'];
        final String fetchedId =
            customerData['data_customerid']?.toString() ?? '';

        if (widget.existingCustomerIds.contains(fetchedId)) {
          setState(() {
            _isSuccess = false;
            _resultMessage = 'Pelanggan sudah ditambahkan sebelumnya';
          });
        } else {
          if (mounted) {
            Navigator.pop(context, customerData);
          }
        }
      } else if (!await SessionHelper.checkResponse(context, data)) {
        return;
      } else {
        setState(() {
          _isSuccess = false;
          _resultMessage = data['message'] ?? 'Gagal mengecek customer';
        });
      }
    } catch (e) {
      setState(() {
        _isSuccess = false;
        _resultMessage = 'Terjadi kesalahan: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        gradient: LinearGradient(
          colors: [Color(0xFF0045e7), Color(0xFF03E5A2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tambah Pelanggan',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Masukkan ID pelanggan',
                    style: TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                ],
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Customer ID Input
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.person_search_rounded,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _customerIdController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Masukkan ID Pelanggan',
                            border: InputBorder.none,
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Contoh: 32090000715',
            style: TextStyle(fontSize: 12, color: Colors.white70),
          ),

          const SizedBox(height: 24),

          // Error/Success Message
          if (_resultMessage != null)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isSuccess
                    ? Colors.green.withOpacity(0.2)
                    : Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isSuccess ? Icons.check_circle : Icons.error_outline,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _resultMessage!,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          if (_resultMessage != null) const SizedBox(height: 24),

          // Check Button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _checkCustomer,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0045e7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
                shadowColor: Colors.transparent,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Color(0xFF0045e7),
                        strokeWidth: 2,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_rounded, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Cari Pelanggan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
