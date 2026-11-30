import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EquipmentHistoryScreen extends StatefulWidget {
  const EquipmentHistoryScreen({super.key});

  @override
  State<EquipmentHistoryScreen> createState() => _EquipmentHistoryScreenState();
}

class _EquipmentHistoryScreenState extends State<EquipmentHistoryScreen> {
  List<Map<String, dynamic>> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    
    final response = await ApiService.getEquipmentBookings();
    
    if (response['success'] == true && mounted) {
      setState(() {
        _bookings = List<Map<String, dynamic>>.from(response['data']);
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipment Booking History'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _bookings.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No bookings yet'),
                      SizedBox(height: 8),
                      Text('Book equipment from the Equipment section'),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadBookings,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _bookings.length,
                    itemBuilder: (context, index) {
                      final booking = _bookings[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: _getStatusColor(booking['status']).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.build,
                              color: _getStatusColor(booking['status']),
                            ),
                          ),
                          title: Text(booking['equipment_name'] ?? 'Equipment'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${booking['start_date']} to ${booking['end_date']}'),
                              const SizedBox(height: 4),
                              Text('Total: ₹${booking['total_price']}'),
                            ],
                          ),
                          trailing: Chip(
                            label: Text(
                              booking['status'] ?? 'pending',
                              style: TextStyle(
                                color: _getStatusColor(booking['status']),
                              ),
                            ),
                            backgroundColor: _getStatusColor(booking['status']).withOpacity(0.1),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'confirmed': return Colors.green;
      case 'pending': return Colors.orange;
      case 'cancelled': return Colors.red;
      case 'completed': return Colors.blue;
      default: return Colors.grey;
    }
  }
}