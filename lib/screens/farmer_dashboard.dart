import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/color_constants.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'farmer/soil_tests_screen.dart';
import 'farmer/crop_advisory_screen.dart';
import 'farmer/equipment_booking_screen.dart';
import 'farmer/training_videos_screen.dart';
import 'farmer/farmer_payments_screen.dart';
import 'farmer/equipment_history_screen.dart';
import 'quality_check_screen.dart';
import 'common/profile_screen.dart';
import 'common/wallet_screen.dart';
import '../widgets/animated_effects.dart';
import '../widgets/agri_graphics.dart';

class FarmerDashboard extends StatefulWidget {
  const FarmerDashboard({super.key});

  @override
  State<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  double _balance = 0;
  int _listingsCount = 0;
  int _ordersCount = 0;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        ApiService.getWallet(),
        ApiService.getMyListings(),
      ]);
      if (!mounted) return;

      final walletRes = results[0];
      final listingsRes = results[1];
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final profileOrders = authProvider.profileData?['total_orders'] ??
          authProvider.currentUser?['roleData']?['total_orders'] ??
          0;

      setState(() {
        if (walletRes['success'] == true && walletRes['data'] != null) {
          _balance = double.tryParse(walletRes['data']['balance'].toString()) ?? 0;
        }
        if (listingsRes['success'] == true && listingsRes['data'] is List) {
          _listingsCount = (listingsRes['data'] as List).length;
        }
        _ordersCount = int.tryParse(profileOrders.toString()) ?? 0;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not load dashboard metrics';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final farmerName = authProvider.currentUser?['name']?.toString() ?? 'Farmer';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Farmer Dashboard'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadDashboard,
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboard,
        child: Column(
          children: [
            // Welcome Section
            FadeSlideIn(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryDark,
                      AppColors.primary,
                      AppColors.primaryLight,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.16,
                        child: Image.asset(
                          'assets/images/stock_harvest_banner.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                    const Positioned.fill(
                      child: AnimatedAgriMotionBackground(opacity: 0.12),
                    ),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Welcome Back,',
                                style: TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                              Text(
                                farmerName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (_isLoading)
                                const LinearProgressIndicator(
                                  backgroundColor: Colors.white24,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                )
                              else if (_errorMessage != null)
                                Row(
                                  children: [
                                    Text(
                                      _errorMessage!,
                                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                                    ),
                                    const SizedBox(width: 8),
                                    TextButton(
                                      onPressed: _loadDashboard,
                                      child: const Text('Retry', style: TextStyle(color: Colors.white)),
                                    ),
                                  ],
                                )
                              else
                                Row(
                                  children: [
                                    _buildInfoCard('₹${_balance.toStringAsFixed(0)}', 'Balance'),
                                    const SizedBox(width: 14),
                                    _buildInfoCard('$_listingsCount', 'Listings'),
                                    const SizedBox(width: 14),
                                    _buildInfoCard('$_ordersCount', 'Orders'),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Section Title
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Functions Grid - 6 Cards
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = constraints.maxWidth >= 720 ? 3 : 2;
                        return GridView.count(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: constraints.maxWidth >= 720 ? 1.25 : 1.0,
                          children: [
                            _buildFunctionCard(
                              'Soil Tests',
                              Icons.science,
                              Colors.blue,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const SoilTestsScreen()),
                                );
                              },
                            ),
                            _buildFunctionCard(
                              'Crop Advisory',
                              Icons.eco,
                              Colors.green,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const CropAdvisoryScreen()),
                                );
                              },
                            ),
                            _buildFunctionCard(
                              'Equipment',
                              Icons.build,
                              Colors.orange,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const EquipmentBookingScreen()),
                                );
                              },
                            ),
                            _buildFunctionCard(
                              'Sell Crops',
                              Icons.sell,
                              Colors.purple,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const QualityCheckScreen()),
                                );
                              },
                            ),
                            _buildFunctionCard(
                              'Payments',
                              Icons.payments,
                              Colors.teal,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const FarmerPaymentsScreen()),
                                );
                              },
                            ),
                            _buildFunctionCard(
                              'Training',
                              Icons.ondemand_video,
                              Colors.red,
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const TrainingVideosScreen()),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EquipmentHistoryScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WalletScreen()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.wallet), label: 'Wallet'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildFunctionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 120),
      child: HoverScaleEffect(
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 40,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
