class UserModel {
  final int id;
  final String name;
  final String phone;
  final String? email;
  final String role;
  final String? profilePic;
  final bool isVerified;
  final double rating;
  final double walletBalance;
  
  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.role,
    this.profilePic,
    this.isVerified = false,
    this.rating = 0,
    this.walletBalance = 0,
  });
  
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'] ?? json['full_name'] ?? '',
      phone: json['phone'],
      email: json['email'],
      role: json['role'],
      profilePic: json['profile_pic'],
      isVerified: json['is_verified'] ?? false,
      rating: (json['rating'] ?? 0).toDouble(),
      walletBalance: (json['wallet_balance'] ?? 0).toDouble(),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
      'profile_pic': profilePic,
      'is_verified': isVerified,
      'rating': rating,
      'wallet_balance': walletBalance,
    };
  }
}