import 'package:flutter/material.dart';
import '../config/color_constants.dart';
import '../widgets/animated_effects.dart';
import '../widgets/agri_graphics.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            floating: true,
            pinned: true,
            backgroundColor: Colors.white,
            title: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/images/agrinet_logo.jpg',
                    width: 30,
                    height: 30,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.agriculture,
                      color: AppColors.primary,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'AgriNet',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                child: const Text('Login'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/register');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Register'),
              ),
              const SizedBox(width: 16),
            ],
          ),
          
          // Hero Section
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, AppColors.primaryLight],
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.16,
                      child: Image.asset(
                        'assets/images/hero_farm.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  const Positioned.fill(
                    child: AgriFieldPattern(opacity: 0.1),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                children: [
                  const FadeSlideIn(
                    child: Text(
                      'Welcome to AgriNet',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const FadeSlideIn(
                    delay: Duration(milliseconds: 100),
                    child: Text(
                      'India\'s Largest Digital Marketplace for Farmers & Buyers',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 180),
                          child: HoverScaleEffect(
                            child: _buildStatCard('50,000+', 'Farmers'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 260),
                          child: HoverScaleEffect(
                            child: _buildStatCard('₹100 Cr+', 'Transactions'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 340),
                          child: HoverScaleEffect(
                            child: _buildStatCard('10,000+', 'Buyers'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
          
          // Features Section
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  return FadeSlideIn(
                    delay: Duration(milliseconds: 100 + index * 70),
                    child: HoverScaleEffect(
                      child: _buildFeatureCard(
                        features[index]['icon'] as IconData,
                        features[index]['title'] as String,
                        features[index]['description'] as String,
                        features[index]['color'] as Color,
                      ),
                    ),
                  );
                },
                childCount: features.length,
              ),
            ),
          ),
          
          // How It Works
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'How It Works',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 120),
                          child: HoverScaleEffect(
                            child: _buildStepCard('1', 'Register', 'Create free account'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 220),
                          child: HoverScaleEffect(
                            child: _buildStepCard('2', 'Connect', 'Find trading partners'),
                          ),
                        ),
                      ),
                      Expanded(
                        child: FadeSlideIn(
                          delay: const Duration(milliseconds: 320),
                          child: HoverScaleEffect(
                            child: _buildStepCard('3', 'Transact', 'Safe & secure payments'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
  
  Widget _buildStatCard(String value, String label) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFeatureCard(IconData icon, String title, String description, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStepCard(String step, String title, String description) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.primary,
              radius: 20,
              child: Text(
                step,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

final List<Map<String, dynamic>> features = [
  {'icon': Icons.science, 'title': 'Soil Testing', 'description': 'Test your soil health', 'color': AppColors.primary},
  {'icon': Icons.eco, 'title': 'Crop Advisory', 'description': 'Expert farming advice', 'color': AppColors.secondary},
  {'icon': Icons.build, 'title': 'Equipment', 'description': 'Rent farm equipment', 'color': AppColors.info},
  {'icon': Icons.sell, 'title': 'Sell Crops', 'description': 'Get best prices', 'color': AppColors.success},
  {'icon': Icons.payments, 'title': 'Payments', 'description': 'Secure transactions', 'color': AppColors.warning},
  {'icon': Icons.ondemand_video, 'title': 'Training', 'description': 'Learn farming', 'color': AppColors.gradeA},
];