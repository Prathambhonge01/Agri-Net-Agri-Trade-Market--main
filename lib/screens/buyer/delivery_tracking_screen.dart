import 'package:flutter/material.dart';
import '../../config/color_constants.dart';

class DeliveryTrackingScreen extends StatefulWidget {
  const DeliveryTrackingScreen({super.key});

  @override
  State<DeliveryTrackingScreen> createState() => _DeliveryTrackingScreenState();
}

class _DeliveryTrackingScreenState extends State<DeliveryTrackingScreen> {
  int _selectedOrderIndex = 0;
  
  final List<DeliveryOrder> _activeOrders = [
    DeliveryOrder(
      id: 'AGR-2024-0001',
      status: 'shipped',
      estimatedDelivery: '2024-01-22',
      items: [
        OrderItem(crop: 'Wheat', quantity: 50, unit: 'kg'),
        OrderItem(crop: 'Rice', quantity: 25, unit: 'kg'),
      ],
      deliveryPartner: 'AgriExpress',
      trackingNumber: 'AE123456789',
      currentLocation: 'Near Gandhi Nagar, Delhi',
      timeline: [
            'Order Confirmed - Jan 20, 10:30 AM',
            'Processing - Jan 20, 2:00 PM',
            'Picked Up - Jan 21, 9:00 AM',
            'In Transit - Jan 21, 11:00 AM',
            'Out for Delivery - Jan 22, 8:00 AM',
      ],
    ),
    DeliveryOrder(
      id: 'AGR-2024-0002',
      status: 'processing',
      estimatedDelivery: '2024-01-24',
      items: [
        OrderItem(crop: 'Tomato', quantity: 30, unit: 'kg'),
        OrderItem(crop: 'Potato', quantity: 50, unit: 'kg'),
      ],
      deliveryPartner: 'Delhivery',
      trackingNumber: 'DEL987654321',
      currentLocation: 'Warehouse, Gurgaon',
      timeline: [
            'Order Confirmed - Jan 21, 2:30 PM',
            'Processing - Jan 21, 4:00 PM',
            'Picked Up - Pending',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final currentOrder = _activeOrders[_selectedOrderIndex];
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery Tracking'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Order Selector
          Container(
            height: 60,
            margin: const EdgeInsets.all(16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _activeOrders.length,
              itemBuilder: (context, index) {
                final isSelected = _selectedOrderIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedOrderIndex = index;
                    });
                  },
                  child: Container(
                    width: 150,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          currentOrder.id,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentOrder.status,
                          style: TextStyle(
                            color: isSelected ? Colors.white70 : Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Tracking Map (Placeholder)
          Container(
            height: 200,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.map, size: 50, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        'Live Map View',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      Text(
                        'Delivery agent location updates in real-time',
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                // Delivery Location Marker
                Positioned(
                  top: 50,
                  left: 50,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.5),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.local_shipping, color: Colors.white, size: 20),
                  ),
                ),
                // Destination Marker
                Positioned(
                  bottom: 50,
                  right: 50,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.error.withOpacity(0.5),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.location_on, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
          
          // Delivery Details
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progress Timeline
                  const Text(
                    'Delivery Progress',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildTimeline(currentOrder.timeline, currentOrder.status),
                  
                  const SizedBox(height: 24),
                  
                  // Order Details
                  const Text(
                    'Order Details',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Order ID:'),
                              Text(
                                currentOrder.id,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const Divider(),
                          ...currentOrder.items.map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${item.crop} (${item.quantity} ${item.unit})'),
                                Text('₹${item.quantity * 25}'),
                              ],
                            ),
                          )),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total:'),
                              Text(
                                '₹${currentOrder.items.fold(0, (sum, item) => sum + (item.quantity * 25))}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Delivery Info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Delivery Information',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow('Delivery Partner', currentOrder.deliveryPartner),
                          _buildInfoRow('Tracking Number', currentOrder.trackingNumber),
                          _buildInfoRow('Estimated Delivery', currentOrder.estimatedDelivery),
                          _buildInfoRow('Current Location', currentOrder.currentLocation),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Contact Delivery Agent
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.call),
                      label: const Text('Contact Delivery Agent'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(List<String> timeline, String currentStatus) {
    return Column(
      children: timeline.asMap().entries.map((entry) {
        final int index = entry.key;
        final String step = entry.value;
        final bool isCompleted = index < timeline.length - 1 || 
            (index == timeline.length - 1 && currentStatus != 'processing');
        
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted ? AppColors.success : Colors.grey.shade300,
                  ),
                  child: Icon(
                    isCompleted ? Icons.check : Icons.schedule,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
                if (index < timeline.length - 1)
                  Container(
                    width: 2,
                    height: 40,
                    color: isCompleted ? AppColors.success : Colors.grey.shade300,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.split(' - ')[0],
                      style: TextStyle(
                        fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                        color: isCompleted ? Colors.black87 : Colors.grey,
                      ),
                    ),
                    if (step.contains(' - '))
                      Text(
                        step.split(' - ')[1],
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey[600]),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class DeliveryOrder {
  final String id;
  final String status;
  final String estimatedDelivery;
  final List<OrderItem> items;
  final String deliveryPartner;
  final String trackingNumber;
  final String currentLocation;
  final List<String> timeline;

  DeliveryOrder({
    required this.id,
    required this.status,
    required this.estimatedDelivery,
    required this.items,
    required this.deliveryPartner,
    required this.trackingNumber,
    required this.currentLocation,
    required this.timeline,
  });
}

class OrderItem {
  final String crop;
  final int quantity;
  final String unit;

  OrderItem({
    required this.crop,
    required this.quantity,
    required this.unit,
  });
}