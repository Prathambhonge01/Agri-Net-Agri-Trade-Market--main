import 'package:flutter/material.dart'; // ✅ IMPORTANT

class CropListing {
  final int id;
  final int farmerId;
  final String farmerName;
  final String cropType;
  final String? variety;
  final double quantity;
  final String unit;
  final double pricePerUnit;
  final double totalPrice;
  final String qualityGrade;
  final String? qualityCertificateUrl;
  final String? description;
  final List<String> images;
  final DateTime? harvestDate;
  final bool isAvailable;
  final double farmerRating;
  final String location;

  CropListing({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.cropType,
    this.variety,
    required this.quantity,
    required this.unit,
    required this.pricePerUnit,
    required this.totalPrice,
    required this.qualityGrade,
    this.qualityCertificateUrl,
    this.description,
    required this.images,
    this.harvestDate,
    required this.isAvailable,
    required this.farmerRating,
    required this.location,
  });

  factory CropListing.fromJson(Map<String, dynamic> json) {
    return CropListing(
      id: json['id'],
      farmerId: json['farmer_id'],
      farmerName: json['farmer_name'],
      cropType: json['crop_type'],
      variety: json['variety'],
      quantity: (json['quantity'] ?? 0).toDouble(),
      unit: json['unit'] ?? 'kg',
      pricePerUnit: (json['price_per_unit'] ?? 0).toDouble(),
      totalPrice: (json['total_price'] ?? 0).toDouble(),
      qualityGrade: json['quality_grade'] ?? 'B',
      qualityCertificateUrl: json['quality_certificate_url'],
      description: json['description'],
      images: List<String>.from(json['images'] ?? []),
      harvestDate: json['harvest_date'] != null
          ? DateTime.parse(json['harvest_date'])
          : null,
      isAvailable: json['is_available'] ?? true,
      farmerRating: (json['farmer_rating'] ?? 0).toDouble(),
      location: json['location'] ?? '',
    );
  }

  String getFormattedPrice() {
    return '₹${pricePerUnit.toStringAsFixed(2)}/$unit';
  }

  String getFormattedTotal() {
    return '₹${totalPrice.toStringAsFixed(2)}';
  }

  Color getGradeColor() {
    switch (qualityGrade) {
      case 'A':
        return const Color(0xFF4CAF50);
      case 'B':
        return const Color(0xFFFFC107);
      case 'C':
        return const Color(0xFFFF9800);
      default:
        return const Color(0xFF9E9E9E);
    }
  }
}
