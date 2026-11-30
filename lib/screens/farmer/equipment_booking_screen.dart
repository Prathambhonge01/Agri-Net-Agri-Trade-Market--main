import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EquipmentBookingScreen extends StatefulWidget {
  const EquipmentBookingScreen({super.key});

  @override
  State<EquipmentBookingScreen> createState() => _EquipmentBookingScreenState();
}

class _EquipmentBookingScreenState extends State<EquipmentBookingScreen> {
  List<Map<String, dynamic>> _equipmentList = [];
  bool _isLoading = true;
  bool _isBooking = false;
  String _selectedCategory = 'All';
  
  final List<String> _categories = ['All', 'Tractor', 'Harvester', 'Irrigation', 'Seeding', 'Tillage', 'Spraying'];

  @override
  void initState() {
    super.initState();
    _loadEquipment();
  }

  Future<void> _loadEquipment() async {
    setState(() => _isLoading = true);
    
    final response = await ApiService.getEquipment();
    
    if (response['success'] == true && mounted) {
      setState(() {
        _equipmentList = List<Map<String, dynamic>>.from(response['data']);
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load equipment')),
      );
    }
  }

  Future<void> _bookEquipment(Map<String, dynamic> equipment) async {
    DateTime selectedDate = DateTime.now();
    int days = 1;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Book ${equipment['name']}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Select Booking Details'),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Start Date'),
                    subtitle: Text(selectedDate.toString().split(' ')[0]),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (date != null) {
                        setState(() {
                          selectedDate = date;
                        });
                      }
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.timer),
                    title: const Text('Duration (days)'),
                    subtitle: Text('$days day(s)'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            if (days > 1) {
                              setState(() {
                                days--;
                              });
                            }
                          },
                        ),
                        Text('$days'),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            if (days < 7) {
                              setState(() {
                                days++;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    title: const Text('Total Amount'),
                    subtitle: Text(
                      '₹${equipment['price_per_day'] * days}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, {
                      'equipment_id': equipment['id'],
                      'start_date': selectedDate.toIso8601String().split('T')[0],
                      'end_date': selectedDate.add(Duration(days: days - 1)).toIso8601String().split('T')[0],
                      'total_price': equipment['price_per_day'] * days,
                    });
                  },
                  child: const Text('Confirm Booking'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null && mounted) {
      setState(() => _isBooking = true);
      
      final response = await ApiService.bookEquipment(result);
      
      if (mounted) {
        setState(() => _isBooking = false);
        
        if (response['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Equipment booked successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response['message'] ?? 'Booking failed'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredEquipment = _selectedCategory == 'All'
        ? _equipmentList
        : _equipmentList.where((e) => e['category'] == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipment Booking'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Categories Filter
          Container(
            height: 50,
            margin: const EdgeInsets.symmetric(vertical: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: FilterChip(
                    label: Text(category),
                    selected: _selectedCategory == category,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    backgroundColor: Colors.grey.shade100,
                    selectedColor: Colors.green,
                    labelStyle: TextStyle(
                      color: _selectedCategory == category ? Colors.white : Colors.black87,
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Equipment Grid
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredEquipment.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.build, size: 80, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('No equipment found'),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadEquipment,
                        child: GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.85,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                          itemCount: filteredEquipment.length,
                          itemBuilder: (context, index) {
                            final equipment = filteredEquipment[index];
                            return _buildEquipmentCard(equipment);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquipmentCard(Map<String, dynamic> equipment) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Equipment Image Placeholder
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: _getCategoryColor(equipment['category']).withOpacity(0.2),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Center(
              child: Icon(
                _getCategoryIcon(equipment['category']),
                size: 50,
                color: _getCategoryColor(equipment['category']),
              ),
            ),
          ),
          
          // Details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    equipment['name'] ?? 'Unknown',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    equipment['category'] ?? 'General',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: equipment['is_available'] ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          equipment['is_available'] ? 'Available' : 'Booked',
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹${equipment['price_per_day']}/day',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    equipment['description'] ?? '',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          
          // Book Button
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: equipment['is_available'] && !_isBooking
                    ? () => _bookEquipment(equipment)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Book Now', style: TextStyle(fontSize: 12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Tractor': return Icons.agriculture;
      case 'Harvester': return Icons.cut;
      case 'Irrigation': return Icons.water_drop;
      case 'Seeding': return Icons.grass;
      case 'Tillage': return Icons.build;
      case 'Spraying': return Icons.water_drop;
      default: return Icons.build;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Tractor': return Colors.blue;
      case 'Harvester': return Colors.orange;
      case 'Irrigation': return Colors.cyan;
      case 'Seeding': return Colors.green;
      case 'Tillage': return Colors.brown;
      case 'Spraying': return Colors.purple;
      default: return Colors.grey;
    }
  }
}