import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class SoilTestsScreen extends StatefulWidget {
  const SoilTestsScreen({super.key});

  @override
  State<SoilTestsScreen> createState() => _SoilTestsScreenState();
}

class _SoilTestsScreenState extends State<SoilTestsScreen> {
  List<Map<String, dynamic>> _previousTests = [];
  bool _isLoading = true;
  bool _isBooking = false;

  @override
  void initState() {
    super.initState();
    _loadSoilTests();
  }

  Future<void> _loadSoilTests() async {
    setState(() => _isLoading = true);
    
    final response = await ApiService.getSoilTests();
    
    if (response['success'] == true && mounted) {
      setState(() {
        _previousTests = List<Map<String, dynamic>>.from(response['data']);
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load soil tests')),
        );
      }
    }
  }

  Future<void> _bookTest(String cropType, String labName, String area) async {
    setState(() => _isBooking = true);
    
    final response = await ApiService.bookSoilTest({
      'crop_type': cropType,
      'lab_name': labName,
      'area': double.tryParse(area) ?? 0,
    });
    
    if (mounted) {
      setState(() => _isBooking = false);
      
      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test booked successfully! Our team will contact you.'),
            backgroundColor: Colors.green,
          ),
        );
        await _loadSoilTests(); // Refresh the list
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

  void _showBookTestDialog() {
    final cropController = TextEditingController();
    final areaController = TextEditingController();
    String selectedLab = 'Government Lab';
    
    final List<String> labs = ['Government Lab', 'Private Lab', 'Mobile Van'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Book Soil Test'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedLab,
                      decoration: const InputDecoration(
                        labelText: 'Select Lab',
                        border: OutlineInputBorder(),
                      ),
                      items: labs.map((lab) {
                        return DropdownMenuItem(value: lab, child: Text(lab));
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedLab = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: cropController,
                      decoration: const InputDecoration(
                        labelText: 'Crop Type',
                        border: OutlineInputBorder(),
                        hintText: 'e.g., Wheat, Rice, Tomato',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: areaController,
                      decoration: const InputDecoration(
                        labelText: 'Area (in acres)',
                        border: OutlineInputBorder(),
                        hintText: 'Enter farm area',
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (cropController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter crop type')),
                      );
                      return;
                    }
                    if (areaController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter area')),
                      );
                      return;
                    }
                    Navigator.pop(context);
                    _bookTest(
                      cropController.text.trim(),
                      selectedLab,
                      areaController.text.trim(),
                    );
                  },
                  child: const Text('Book Now'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showTestDetails(Map<String, dynamic> test) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.science, size: 30, color: Colors.green),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              test['crop_type'] ?? 'Unknown Crop',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Test ID: ${test['id']}',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            Text(
                              'Booked on: ${test['created_at']?.toString().split(' ')[0] ?? 'N/A'}',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: test['status'] == 'completed' 
                          ? Colors.green.shade100 
                          : Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      test['status'] == 'completed' ? 'Completed' : 'Pending',
                      style: TextStyle(
                        color: test['status'] == 'completed' ? Colors.green : Colors.orange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  if (test['status'] == 'completed') ...[
                    const Text(
                      'Soil Parameters',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    _buildParameterRow('pH Level', test['ph_level']?.toString() ?? 'Pending', 'Optimal: 6.0-7.0'),
                    _buildParameterRow('Nitrogen (N)', test['nitrogen'] != null ? '${test['nitrogen']} kg/ha' : 'Pending', 'Optimal: 250-300'),
                    _buildParameterRow('Phosphorus (P)', test['phosphorus'] != null ? '${test['phosphorus']} kg/ha' : 'Pending', 'Optimal: 40-60'),
                    _buildParameterRow('Potassium (K)', test['potassium'] != null ? '${test['potassium']} kg/ha' : 'Pending', 'Optimal: 300-350'),
                    const SizedBox(height: 20),
                    const Text(
                      'Recommendation',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        test['recommendation'] ?? 'Results pending. We will update soon.',
                        style: const TextStyle(height: 1.5),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Report download started')),
                          );
                        },
                        icon: const Icon(Icons.download),
                        label: const Text('Download Full Report'),
                      ),
                    ),
                  ] else ...[
                    Center(
                      child: Column(
                        children: [
                          const Icon(Icons.pending, size: 60, color: Colors.orange),
                          const SizedBox(height: 16),
                          const Text(
                            'Test in Progress',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your soil sample is being tested. Results will be available within 3-5 business days.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildParameterRow(String label, String value, String optimal) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text(optimal, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soil Tests'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Book Test Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.shade700, Colors.green.shade400],
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'Get Your Soil Tested',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Know your soil health and get expert recommendations',
                  style: TextStyle(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isBooking ? null : _showBookTestDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.green,
                    ),
                    child: _isBooking
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                            ),
                          )
                        : const Text('Book New Test'),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Previous Tests Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Previous Tests',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: _loadSoilTests,
                  child: const Text('Refresh'),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _previousTests.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.science, size: 80, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text(
                              'No soil tests yet',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Book your first soil test above',
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _previousTests.length,
                        itemBuilder: (context, index) {
                          final test = _previousTests[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: test['status'] == 'completed' 
                                      ? Colors.green.shade100 
                                      : Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  test['status'] == 'completed' 
                                      ? Icons.check_circle 
                                      : Icons.pending,
                                  color: test['status'] == 'completed' 
                                      ? Colors.green 
                                      : Colors.orange,
                                ),
                              ),
                              title: Text(
                                test['crop_type'] ?? 'Unknown',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'Booked: ${test['created_at']?.toString().split(' ')[0] ?? 'N/A'}',
                              ),
                              trailing: Chip(
                                label: Text(
                                  test['status'] == 'completed' ? 'Completed' : 'Pending',
                                  style: TextStyle(
                                    color: test['status'] == 'completed' 
                                        ? Colors.green 
                                        : Colors.orange,
                                  ),
                                ),
                                backgroundColor: test['status'] == 'completed' 
                                    ? Colors.green.shade100 
                                    : Colors.orange.shade100,
                              ),
                              onTap: () => _showTestDetails(test),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}