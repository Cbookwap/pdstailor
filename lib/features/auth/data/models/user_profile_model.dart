import 'package:hive/hive.dart';
import '../../domain/entities/user_profile.dart';

part 'user_profile_model.g.dart';

@HiveType(typeId: 16)
class UserProfileModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userType;

  @HiveField(2)
  final String fullName;

  @HiveField(3)
  final String? phone;

  @HiveField(4)
  final String? whatsappNumber;

  @HiveField(5)
  final String? email;

  @HiveField(6)
  final String? address;

  @HiveField(7)
  final String? state;

  @HiveField(8)
  final String country;

  @HiveField(9)
  final String? profilePictureUrl;

  @HiveField(10)
  final String? shopName;

  @HiveField(11)
  final String? shopLogoUrl;

  @HiveField(12)
  final Map<String, dynamic>? businessHours;

  @HiveField(13)
  final DateTime createdAt;

  @HiveField(14)
  final DateTime updatedAt;

  UserProfileModel({
    required this.id,
    required this.userType,
    required this.fullName,
    this.phone,
    this.whatsappNumber,
    this.email,
    this.address,
    this.state,
    this.country = 'Nigeria',
    this.profilePictureUrl,
    this.shopName,
    this.shopLogoUrl,
    this.businessHours,
    required this.createdAt,
    required this.updatedAt,
  });

  UserProfile toEntity() {
    return UserProfile(
      id: id,
      userType: userType == 'tailor' ? UserType.tailor : UserType.customer,
      fullName: fullName,
      phone: phone,
      whatsappNumber: whatsappNumber,
      email: email,
      address: address,
      state: state,
      country: country,
      profilePictureUrl: profilePictureUrl,
      shopName: shopName,
      shopLogoUrl: shopLogoUrl,
      businessHours: businessHours,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory UserProfileModel.fromEntity(UserProfile profile) {
    return UserProfileModel(
      id: profile.id,
      userType: profile.userType == UserType.tailor ? 'tailor' : 'customer',
      fullName: profile.fullName,
      phone: profile.phone,
      whatsappNumber: profile.whatsappNumber,
      email: profile.email,
      address: profile.address,
      state: profile.state,
      country: profile.country,
      profilePictureUrl: profile.profilePictureUrl,
      shopName: profile.shopName,
      shopLogoUrl: profile.shopLogoUrl,
      businessHours: profile.businessHours,
      createdAt: profile.createdAt,
      updatedAt: profile.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_type': userType,
      'full_name': fullName,
      'phone': phone,
      'whatsapp_number': whatsappNumber,
      'email': email,
      'address': address,
      'state': state,
      'country': country,
      'profile_picture_url': profilePictureUrl,
      'shop_name': shopName,
      'shop_logo_url': shopLogoUrl,
      'business_hours': businessHours,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'],
      userType: json['user_type'],
      fullName: json['full_name'],
      phone: json['phone'],
      whatsappNumber: json['whatsapp_number'],
      email: json['email'],
      address: json['address'],
      state: json['state'],
      country: json['country'] ?? 'Nigeria',
      profilePictureUrl: json['profile_picture_url'],
      shopName: json['shop_name'],
      shopLogoUrl: json['shop_logo_url'],
      businessHours: json['business_hours'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
