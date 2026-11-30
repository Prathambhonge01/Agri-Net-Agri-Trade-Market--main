import 'package:flutter/material.dart';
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

class FarmerDashboard extends StatelessWidget {
  const FarmerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farmer Dashboard'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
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
      body: Column(
        children: [
          // Welcome Section
          FadeSlideIn(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
              ),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: AgriFieldPattern(
                      color: Colors.green,
                      opacity: 0.08,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome Back,',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                        const Text(
                          'Farmer',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _buildInfoCard('₹0', 'Balance'),
                            const SizedBox(width: 20),
                            _buildInfoCard('0', 'Listings'),
                            const SizedBox(width: 20),
                            _buildInfoCard('0', 'Orders'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Section Title
          const Padding(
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
          
          const SizedBox(height: 16),
          
          // Functions Grid - 6 Cards
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.0,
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
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            // Navigate to Equipment History
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EquipmentHistoryScreen()),
            );
          } else if (index == 2) {
            // Navigate to Wallet
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WalletScreen()),
            );
          } else if (index == 3) {
            // Profile - already handled in AppBar, but can also navigate here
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
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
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