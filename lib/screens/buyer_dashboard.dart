import 'package:flutter/material.dart';
import '../config/color_constants.dart';
import 'buyer/delivery_tracking_screen.dart';
import 'common/profile_screen.dart';
import 'common/wallet_screen.dart';
import '../widgets/animated_effects.dart';
import '../widgets/agri_graphics.dart';

class BuyerDashboard extends StatelessWidget {
  const BuyerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marketplace'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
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
          // Welcome Banner
          FadeSlideIn(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary.withOpacity(0.14),
                    AppColors.primaryLight.withOpacity(0.05),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: AnimatedAgriMotionBackground(
                      color: AppColors.primary,
                      opacity: 0.08,
                    ),
                  ),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Fresh from Farm!',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Get the best quality crops directly from farmers',
                                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                'assets/images/stock_market_fresh.jpg',
                                width: 72,
                                height: 52,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                              ),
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
          
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search crops, farmers...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
          ),
          
          // Categories
          SizedBox(
            height: 45,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildChip('All', true),
                _buildChip('Vegetables', false),
                _buildChip('Fruits', false),
                _buildChip('Grains', false),
                _buildChip('Pulses', false),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Products Grid
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth >= 960
                        ? 4
                        : (constraints.maxWidth >= 640 ? 3 : 2);
                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: _sampleProducts.length,
                      itemBuilder: (context, index) {
                        return FadeSlideIn(
                          delay: Duration(milliseconds: 60 + index * 60),
                          child: HoverScaleEffect(
                            child: _buildProductCard(_sampleProducts[index]),
                          ),
                        );
                      },
                    );
                  },
                ),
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
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WalletScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DeliveryTrackingScreen()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Shop'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.local_shipping), label: 'Track'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildChip(String label, bool isSelected) {
    return HoverScaleEffect(
      hoverScale: 1.05,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        child: FilterChip(
          label: Text(label),
          selected: isSelected,
          onSelected: (selected) {},
          backgroundColor: Colors.grey.shade100,
          selectedColor: Colors.green,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: product['color'],
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Image.asset(
                product['image'] as String,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: Icon(
                    product['icon'],
                    size: 50,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          
          // Product Details
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  product['farmer'],
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, size: 12, color: Colors.amber),
                    const SizedBox(width: 2),
                    Text(
                      product['rating'].toString(),
                      style: const TextStyle(fontSize: 11),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: product['grade'] == 'A'
                            ? Colors.green
                            : Colors.orange,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Grade ${product['grade']}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '₹${product['price']}/${product['unit']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Add',
                      style: TextStyle(fontSize: 12),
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
}

// Sample Products Data
final List<Map<String, dynamic>> _sampleProducts = [
  {
    'name': 'Wheat',
    'farmer': 'Ram Singh',
    'price': 25,
    'unit': 'kg',
    'grade': 'A',
    'rating': 4.8,
    'icon': Icons.grass,
    'color': Colors.amber.shade700,
    'image': 'assets/images/crop_wheat.jpg',
  },
  {
    'name': 'Rice',
    'farmer': 'Suresh Kumar',
    'price': 80,
    'unit': 'kg',
    'grade': 'A',
    'rating': 4.9,
    'icon': Icons.agriculture,
    'color': Colors.brown.shade400,
    'image': 'assets/images/crop_rice.jpg',
  },
  {
    'name': 'Tomato',
    'farmer': 'Priya Sharma',
    'price': 40,
    'unit': 'kg',
    'grade': 'B',
    'rating': 4.6,
    'icon': Icons.food_bank,
    'color': Colors.red.shade400,
    'image': 'assets/images/crop_tomato.jpg',
  },
  {
    'name': 'Potato',
    'farmer': 'Amit Patel',
    'price': 25,
    'unit': 'kg',
    'grade': 'A',
    'rating': 4.7,
    'icon': Icons.circle,
    'color': Colors.brown.shade300,
    'image': 'assets/images/crop_potato.jpg',
  },
  {
    'name': 'Onion',
    'farmer': 'Rahul Verma',
    'price': 30,
    'unit': 'kg',
    'grade': 'A',
    'rating': 4.5,
    'icon': Icons.circle,
    'color': Colors.purple.shade300,
    'image': 'assets/images/crop_onion.jpg',
  },
  {
    'name': 'Chilli',
    'farmer': 'Meena Devi',
    'price': 60,
    'unit': 'kg',
    'grade': 'A',
    'rating': 4.8,
    'icon': Icons.local_fire_department,
    'color': Colors.red.shade700,
    'image': 'assets/images/crop_chilli.jpg',
  },
];