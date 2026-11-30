import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _profileData = {};
  String _userRole = 'farmer';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _userRole = authProvider.isFarmer() ? 'farmer' : 'buyer';
    
    final data = await ApiService.getProfile();
    if (data['success'] == true) {
      setState(() {
        _profileData = data['data'];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load profile')),
      );
    }
  }

  Future<void> _editField(String field, String currentValue, String label, String apiField) async {
    final controller = TextEditingController(text: currentValue);
    
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit $label'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newValue = controller.text.trim();
              if (newValue.isNotEmpty && newValue != currentValue) {
                final success = await ApiService.updateProfile(apiField, newValue);
                if (success) {
                  Navigator.pop(context, {'field': apiField, 'value': newValue});
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Update failed')),
                  );
                }
              } else {
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    
    if (result != null && mounted) {
      setState(() {
        if (_userRole == 'farmer') {
          _profileData['farmer'][result['field']] = result['value'];
        } else {
          _profileData['buyer'][result['field']] = result['value'];
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final userData = _profileData['user'] ?? {};
    final isFarmer = _userRole == 'farmer';
    final roleData = isFarmer ? (_profileData['farmer'] ?? {}) : (_profileData['buyer'] ?? {});
    final bankData = _profileData['bank'] ?? {};
    final stats = _profileData['stats'] ?? {};

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Picture Section
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 50,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.camera_alt, size: 16),
                    label: const Text('Change Photo'),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Basic Information Card
            _buildSectionCard(
              title: 'Basic Information',
              icon: Icons.person_outline,
              children: [
                _buildInfoRow('Full Name', userData['full_name'] ?? 'Not set', 'full_name'),
                _buildInfoRow('Phone', userData['phone'] ?? 'Not set', 'phone'),
                _buildInfoRow('Email', userData['email'] ?? 'Not set', 'email'),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Role Specific Information Card
            _buildSectionCard(
              title: isFarmer ? 'Farm Information' : 'Business Information',
              icon: isFarmer ? Icons.agriculture : Icons.store,
              children: isFarmer
                  ? [
                      _buildInfoRow('Farm Name', roleData['farm_name'] ?? 'Not set', 'farm_name'),
                      _buildInfoRow('Farm Size', roleData['farm_size'] != null ? '${roleData['farm_size']} acres' : 'Not set', 'farm_size'),
                      _buildInfoRow('City', roleData['city'] ?? 'Not set', 'city'),
                      _buildInfoRow('State', roleData['state'] ?? 'Not set', 'state'),
                      _buildInfoRow('Address', roleData['address'] ?? 'Not set', 'address'),
                      _buildInfoRow('Pincode', roleData['pincode'] ?? 'Not set', 'pincode'),
                    ]
                  : [
                      _buildInfoRow('Business Name', roleData['business_name'] ?? 'Not set', 'business_name'),
                      _buildInfoRow('Business Type', roleData['business_type'] ?? 'Not set', 'business_type'),
                      _buildInfoRow('City', roleData['city'] ?? 'Not set', 'city'),
                      _buildInfoRow('State', roleData['state'] ?? 'Not set', 'state'),
                      _buildInfoRow('Address', roleData['address'] ?? 'Not set', 'address'),
                      _buildInfoRow('Pincode', roleData['pincode'] ?? 'Not set', 'pincode'),
                      _buildInfoRow('GST Number', roleData['gst_number'] ?? 'Not set', 'gst_number'),
                    ],
            ),
            
            const SizedBox(height: 16),
            
            // Payment Details Card (Only for Farmers)
            if (isFarmer)
              _buildSectionCard(
                title: 'Payment Details',
                icon: Icons.payments,
                children: [
                  _buildInfoRow('Bank Account Number', _maskString(bankData['bank_account_number']), 'bank_account_number'),
                  _buildInfoRow('IFSC Code', bankData['bank_ifsc'] ?? 'Not set', 'bank_ifsc'),
                  _buildInfoRow('UPI ID', bankData['upi_id'] ?? 'Not set', 'upi_id'),
                ],
              ),
            
            const SizedBox(height: 16),
            
            // Statistics Card
            _buildSectionCard(
              title: 'Statistics',
              icon: Icons.bar_chart,
              children: [
                _buildStatRow('Total Sales', '₹${stats['total_sales'] ?? 0}', Icons.currency_rupee),
                _buildStatRow('Total Orders', '${stats['total_orders'] ?? 0}', Icons.shopping_bag),
                _buildStatRow('Rating', '${stats['rating'] ?? 0} ★', Icons.star),
                _buildStatRow('Member Since', _formatDate(stats['created_at']), Icons.calendar_today),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Action Buttons
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.lock_outline),
                label: const Text('Change Password'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            
            const SizedBox(height: 12),
            
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  _showLogoutDialog(context);
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Logout', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Colors.green),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, String field) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, size: 18, color: Colors.green),
            onPressed: () => _editField(field, value, label, field),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.green),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  String _maskString(String? value) {
    if (value == null || value.isEmpty) return 'Not set';
    if (value.length <= 4) return value;
    return 'XXXX${value.substring(value.length - 4)}';
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'Not available';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Not available';
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              authProvider.logout();
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}