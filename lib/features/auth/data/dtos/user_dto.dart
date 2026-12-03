

import 'package:taqueria_vargas/features/auth/data/dtos/dtos.dart';

class UserDTO {

  final String id;
  final String email;
  final String fullName;
  final String phone;
  final String? imgProfile;
  final List<RolesDto> roles;
  final CompanyDto? company;
  final PosInfoDto? posInfo;
  final bool? isOpenToday;
  final String role;
  final List<String> permissions;
  final bool online;
  final String? fcmToken;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLoginDate;

  UserDTO({
    required this.id,
    required this.email, 
    required this.fullName, 
    required this.phone,
    required this. imgProfile,
    required this.roles,
    this.company,
    required this.posInfo,
    required this.isOpenToday,
    required this.role,
    required this.permissions,
    required this.online,
    this.fcmToken,
    this.createdAt,
    this.updatedAt,
    this.lastLoginDate,
  });

  factory UserDTO.fromJson(Map<String, dynamic> map) {
    final legacyRoles = map['roles'];
    final role = map['role']?.toString() ?? '';

    return UserDTO(
      id: map['id'].toString(),
      email: map['email'],
      fullName: (map['name'] ?? map['full_name'] ?? '').toString(),
      phone: map['phone'],
      imgProfile : map['img_profile'], 
      roles: legacyRoles is List
          ? RolesDto.fromJsonList(legacyRoles)
          : role.isEmpty
              ? const []
              : [
                  RolesDto(
                    id: 0,
                    code: role,
                    description: role,
                    saleTypes: const [],
                  ),
                ],
      company: map['company'] is Map
          ? CompanyDto.fromJson(Map<String, dynamic>.from(map['company']))
          : null,
      posInfo: map['pos'] is Map
          ? PosInfoDto.fromJson(Map<String, dynamic>.from(map['pos']))
          : null,
      isOpenToday: map['isOpenToday'] ?? false, 
      role: role,
      permissions: (map['permissions'] as List? ?? const [])
          .map((permission) => permission.toString())
          .toList(),
      online: map['online'] == true,
      fcmToken: map['fcmToken']?.toString(),
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? ''),
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? ''),
      lastLoginDate: DateTime.tryParse(map['last_login_date']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': fullName,
      'phone': phone,
      'role': role,
      'permissions': permissions,
      'online': online,
      'fcmToken': fcmToken,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'last_login_date': lastLoginDate?.toIso8601String(),
    };
  }

}