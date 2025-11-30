enum UserType { tailor, customer }

class UserProfile {
  final String id;
  final UserType userType;
  final String fullName;
  final String? phone;
  final String? whatsappNumber;
  final String? email;
  final String? address;
  final String? state;
  final String country;
  final String? profilePictureUrl;
  final String? shopName;
  final String? shopLogoUrl;
  final Map<String, dynamic>? businessHours;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile({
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

  bool get isTailor => userType == UserType.tailor;
  bool get isCustomer => userType == UserType.customer;

  UserProfile copyWith({
    String? id,
    UserType? userType,
    String? fullName,
    String? phone,
    String? whatsappNumber,
    String? email,
    String? address,
    String? state,
    String? country,
    String? profilePictureUrl,
    String? shopName,
    String? shopLogoUrl,
    Map<String, dynamic>? businessHours,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      userType: userType ?? this.userType,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      state: state ?? this.state,
      country: country ?? this.country,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      shopName: shopName ?? this.shopName,
      shopLogoUrl: shopLogoUrl ?? this.shopLogoUrl,
      businessHours: businessHours ?? this.businessHours,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
