import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CropListingScreen extends StatefulWidget {
  // Receive data from Quality Check Screen
  final String cropType;
  final String qualityGrade;
  final double recommendedPrice;
  final List<String> imagePaths;
  
  const CropListingScreen({
    super.key,
    required this.cropType,
    required this.qualityGrade,
    required this.recommendedPrice,
    required this.imagePaths,
  });

  @override
  State<CropListingScreen> createState() => _CropListingScreenState();
}

class _CropListingScreenState extends State<CropListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _selectedUnit = 'kg';
  bool _isListing = false;
  
  final List<String> _units = ['kg', 'quintal', 'ton'];

  @override
  void initState() {
    super.initState();
    // Pre-fill price with recommended price
    _priceController.text = widget.recommendedPrice.toString();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  
  Future<void> _submitListing() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isListing = true);
    
    final listingData = {
      'crop_type': widget.cropType,
      'variety': '', // Can add variety field if needed
      'quantity': double.parse(_quantityController.text),
      'unit': _selectedUnit,
      'price': double.parse(_priceController.text),
      'quality_grade': widget.qualityGrade,
      'images': widget.imagePaths,
      'description': _descriptionController.text.trim(),
      'status': 'active',
      'expiry_date': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
    };
    
    final response = await ApiService.createCropListing(listingData);
    
    if (mounted) {
      setState(() => _isListing = false);
      
      if (response['success'] == true) {
        // Show success dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Success!'),
            content: const Text('Your crop has been listed successfully.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Go back to Quality Check
                  Navigator.pop(context); // Go back to Dashboard
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Failed to list crop'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('List Crop for Sale'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quality Badge
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified, color: Colors.green, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Quality Certificate',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Your crop has been certified as Grade ${widget.qualityGrade} quality',
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Crop Type (Display only, from assessment)
              const Text('Crop Type', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.eco, size: 20, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      widget.cropType,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Quantity
              const Text('Quantity *', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        hintText: 'Enter quantity',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Invalid number';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField(
                      value: _selectedUnit,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: _units.map((unit) {
                        return DropdownMenuItem(value: unit, child: Text(unit));
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedUnit = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Price
              const Text('Price per Unit (₹) *', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  hintText: 'Enter price',
                  prefixText: '₹ ',
                  helperText: 'Recommended price: ₹${widget.recommendedPrice}/kg',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Required';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Invalid price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Quality Grade (Display only)
              const Text('Quality Grade', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _getGradeColor(widget.qualityGrade).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _getGradeColor(widget.qualityGrade)),
                ),
                child: Text(
                  'Grade ${widget.qualityGrade}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _getGradeColor(widget.qualityGrade),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Description
              const Text('Description (Optional)', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  hintText: 'Add any additional information about your crop',
                ),
              ),
              const SizedBox(height: 32),
              
              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isListing ? null : _submitListing,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isListing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('List Crop', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'A': return Colors.green;
      case 'B': return Colors.orange;
      case 'C': return Colors.red;
      default: return Colors.grey;
    }
  }
}