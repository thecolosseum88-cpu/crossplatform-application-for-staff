class StaffModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String designation;
  final String businessType;
  final String? cscStoreId;
  final List<String> permissions;
  final bool isTechnician;
  final String createdBy;
  final bool isActive;
  final List<String> roles;
  final DateTime createdAt;
  final DateTime updatedAt;

  StaffModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.designation,
    required this.businessType,
    this.cscStoreId,
    required this.permissions,
    required this.isTechnician,
    required this.createdBy,
    required this.isActive,
    required this.roles,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      id: json['_id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
      designation: json['designation'] as String,
      businessType: json['businessType'] as String,
      cscStoreId: json['cscStoreId'] as String?,
      permissions: List<String>.from(json['permissions'] as List? ?? []),
      isTechnician: json['isTechnician'] as bool? ?? false,
      createdBy: json['createdBy'] as String,
      isActive: json['isActive'] as bool? ?? true,
      roles: List<String>.from(json['roles'] as List? ?? []),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'designation': designation,
      'businessType': businessType,
      'cscStoreId': cscStoreId,
      'permissions': permissions,
      'isTechnician': isTechnician,
      'createdBy': createdBy,
      'isActive': isActive,
      'roles': roles,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class LoginResponse {
  final StaffModel staff;
  final String token;

  LoginResponse({
    required this.staff,
    required this.token,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      staff: StaffModel.fromJson(json['staff'] as Map<String, dynamic>),
      token: json['token'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'staff': staff.toJson(),
      'token': token,
    };
  }
}
