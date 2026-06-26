class JobModel {
  final String id;
  final String title;
  final String? description;
  final String status;
  final String location;
  final DateTime? scheduledDate;
  final String priority;
  final String assignedTo;
  final String? assignedToPhone;
  final String? assignedToDesignation;
  final String? customerName;
  final String? customerPhone;
  final String? customerEmail;
  final String? categoryName;
  final String? categoryParentId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double? latitude;
  final double? longitude;

  JobModel({
    required this.id,
    required this.title,
    this.description,
    required this.status,
    required this.location,
    this.scheduledDate,
    required this.priority,
    required this.assignedTo,
    this.assignedToPhone,
    this.assignedToDesignation,
    this.customerName,
    this.customerPhone,
    this.customerEmail,
    this.categoryName,
    this.categoryParentId,
    this.createdAt,
    this.updatedAt,
    this.latitude,
    this.longitude,
  });

  factory JobModel.fromJson(Map<String, dynamic> json) {
    // Parse assignedTo (technician/staff)
    final rawAssignedTo = json['assignedTo'];
    String assignedToValue = '';
    String? assignedToPhone;
    String? assignedToDesignation;

    if (rawAssignedTo is String) {
      assignedToValue = rawAssignedTo;
    } else if (rawAssignedTo is Map<String, dynamic>) {
      assignedToValue =
          rawAssignedTo['name'] as String? ??
          rawAssignedTo['_id'] as String? ??
          '';
      assignedToPhone = rawAssignedTo['phone'] as String?;
      assignedToDesignation = rawAssignedTo['designation'] as String?;
    }

    // Parse userId (customer/reporter)
    final rawUserId = json['userId'];
    String? customerName;
    String? customerPhone;
    String? customerEmail;

    if (rawUserId is Map<String, dynamic>) {
      customerName = rawUserId['name'] as String?;
      customerPhone = rawUserId['phone'] as String?;
      customerEmail = rawUserId['email'] as String?;
    }

    // Parse categoryId / parentId
    final rawCategoryId = json['categoryId'];
    String? categoryParentId;
    if (rawCategoryId is Map<String, dynamic>) {
      categoryParentId = rawCategoryId['parentId'] as String?;
    }

    // Parse timestamps
    DateTime? createdAt;
    DateTime? updatedAt;

    try {
      if (json['createdAt'] != null) {
        createdAt = DateTime.parse(json['createdAt'] as String);
      }
      if (json['updatedAt'] != null) {
        updatedAt = DateTime.parse(json['updatedAt'] as String);
      }
    } catch (e) {
      // Handle parsing errors silently
    }

    // Parse location coordinates
    final rawUserLocation = json['userLocation'];
    double? latitude;
    double? longitude;
    if (rawUserLocation is Map<String, dynamic>) {
      latitude = (rawUserLocation['lat'] as num?)?.toDouble();
      longitude = (rawUserLocation['lng'] as num?)?.toDouble();
    }

    return JobModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      title: json['title'] as String? ?? json['categoryName'] as String? ?? '',
      description: json['description'] as String?,
      status: json['status'] as String? ?? 'pending',
      location: json['location'] as String? ?? json['address'] as String? ?? '',
      scheduledDate: json['scheduledDate'] != null
          ? DateTime.parse(json['scheduledDate'] as String)
          : null,
      priority: json['priority'] as String? ?? 'medium',
      assignedTo: assignedToValue,
      assignedToPhone: assignedToPhone,
      assignedToDesignation: assignedToDesignation,
      customerName: customerName,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
      categoryName: json['categoryName'] as String?,
      categoryParentId: categoryParentId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      latitude: latitude,
      longitude: longitude,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'status': status,
      'location': location,
      'scheduledDate': scheduledDate?.toIso8601String(),
      'priority': priority,
      'assignedTo': assignedTo,
      'assignedToPhone': assignedToPhone,
      'assignedToDesignation': assignedToDesignation,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
      'categoryName': categoryName,
      'categoryParentId': categoryParentId,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Format createdAt in a readable way (e.g., "Mar 31, 2026")
  String get formattedCreatedDate {
    if (createdAt == null) return '';
    return '${createdAt!.day} ${_monthName(createdAt!.month)} ${createdAt!.year}';
  }

  /// Relative time display (e.g., "2 hours ago")
  String get relativeTime {
    if (createdAt == null) return '';
    final now = DateTime.now();
    final difference = now.difference(createdAt!);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return formattedCreatedDate;
    }
  }

  static String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}

class AttendanceModel {
  final String id;
  final String staffId;
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final double? latitude;
  final double? longitude;

  AttendanceModel({
    required this.id,
    required this.staffId,
    required this.checkInTime,
    this.checkOutTime,
    this.latitude,
    this.longitude,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      staffId: json['staffId'] as String? ?? '',
      checkInTime: json['checkInTime'] != null
          ? DateTime.parse(json['checkInTime'] as String)
          : DateTime.now(),
      checkOutTime: json['checkOutTime'] != null
          ? DateTime.parse(json['checkOutTime'] as String)
          : null,
      latitude: json['location']?['lat']?.toDouble() ?? json['latitude']?.toDouble(),
      longitude: json['location']?['lng']?.toDouble() ?? json['longitude']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      '_id': id,
      'staffId': staffId,
      'checkInTime': checkInTime.toIso8601String(),
      'checkOutTime': checkOutTime?.toIso8601String(),
    };
    
    if (latitude != null && longitude != null) {
      data['location'] = {
        'lat': latitude,
        'lng': longitude,
      };
    }
    
    return data;
  }
}
