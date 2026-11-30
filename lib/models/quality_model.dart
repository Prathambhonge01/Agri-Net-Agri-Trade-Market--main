import 'package:flutter/material.dart'; // ✅ REQUIRED

class QualityAssessment {
  final int id;
  final String cropType;
  final String qualityGrade;
  final double confidenceScore;
  final List<String> imagePaths;
  final double recommendedMinPrice;
  final double recommendedMaxPrice;
  final double recommendedPrice;
  final double marketPrice;
  final DateTime createdAt;

  QualityAssessment({
    required this.id,
    required this.cropType,
    required this.qualityGrade,
    required this.confidenceScore,
    required this.imagePaths,
    required this.recommendedMinPrice,
    required this.recommendedMaxPrice,
    required this.recommendedPrice,
    required this.marketPrice,
    required this.createdAt,
  });

  factory QualityAssessment.fromJson(Map<String, dynamic> json) {
    return QualityAssessment(
      id: json['id'],
      cropType: json['crop_type'],
      qualityGrade: json['quality_grade'],
      confidenceScore: (json['confidence_score'] ?? 0).toDouble(),
      imagePaths: List<String>.from(json['image_paths'] ?? []),
      recommendedMinPrice: (json['recommended_min_price'] ?? 0).toDouble(),
      recommendedMaxPrice: (json['recommended_max_price'] ?? 0).toDouble(),
      recommendedPrice: (json['recommended_price'] ?? 0).toDouble(),
      marketPrice: (json['market_price'] ?? 0).toDouble(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  String getPriceRange() {
    return '₹${recommendedMinPrice.toStringAsFixed(0)} - ₹${recommendedMaxPrice.toStringAsFixed(0)}';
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