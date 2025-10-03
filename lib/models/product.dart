// lib/models/product.dart

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final String category;
  final TemperatureRequirement temperatureRequirement;
  final double weight;
  final DateTime expiryDate;
  final String vendorId;
  final int stockQuantity;
  final double rating;
  final List<ProductReview> reviews;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
    required this.category,
    required this.temperatureRequirement,
    required this.weight,
    required this.expiryDate,
    required this.vendorId,
    this.stockQuantity = 0,
    this.rating = 0.0,
    this.reviews = const [],
  });

  // Convert Product to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'temperatureRequirement': temperatureRequirement.toMap(),
      'weight': weight,
      'expiryDate': expiryDate.millisecondsSinceEpoch,
      'vendorId': vendorId,
      'stockQuantity': stockQuantity,
      'rating': rating,
      'reviews': reviews.map((e) => e.toMap()).toList(),
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle ID field which might come as _id or id
    final String id = json['_id']?.toString() ?? json['id']?.toString() ?? '';
    
    // Safely convert price to double
    double price = 0.0;
    if (json['price'] != null) {
      if (json['price'] is num) {
        price = (json['price'] as num).toDouble();
      } else if (json['price'] is String) {
        price = double.tryParse(json['price']) ?? 0.0;
      } else if (json['price'] is Map) {
        // Handle case where price might be a nested object
        price = 0.0;
      }
    }
    
    // Safely handle temperature requirement
    TemperatureRequirement tempReq;
    if (json['temperatureRequirement'] is Map<String, dynamic>) {
      final tempData = json['temperatureRequirement'] as Map<String, dynamic>;
      
      // Safely extract min temperature
      double minTemp = 0.0;
      if (tempData['minTemperature'] != null) {
        if (tempData['minTemperature'] is num) {
          minTemp = (tempData['minTemperature'] as num).toDouble();
        } else if (tempData['minTemperature'] is String) {
          minTemp = double.tryParse(tempData['minTemperature']) ?? 0.0;
        }
      }
      
      // Safely extract max temperature
      double maxTemp = 0.0;
      if (tempData['maxTemperature'] != null) {
        if (tempData['maxTemperature'] is num) {
          maxTemp = (tempData['maxTemperature'] as num).toDouble();
        } else if (tempData['maxTemperature'] is String) {
          maxTemp = double.tryParse(tempData['maxTemperature']) ?? 0.0;
        }
      }
      
      // Get zone
      String zoneStr = tempData['zone']?.toString() ?? 'chilled';
      TemperatureZone zone = TemperatureZone.values.firstWhere(
        (e) => e.name == zoneStr || e.toString().split('.').last == zoneStr,
        orElse: () => TemperatureZone.chilled,
      );
      
      tempReq = TemperatureRequirement(
        minTemperature: minTemp,
        maxTemperature: maxTemp,
        zone: zone,
      );
    } else {
      // Default temperature requirement if not provided
      tempReq = TemperatureRequirement(
        minTemperature: 0.0,
        maxTemperature: 10.0,
        zone: TemperatureZone.chilled,
      );
    }
    
    // Safely convert weight to double
    double weight = 0.0;
    if (json['weight'] != null) {
      if (json['weight'] is num) {
        weight = (json['weight'] as num).toDouble();
      } else if (json['weight'] is String) {
        weight = double.tryParse(json['weight']) ?? 0.0;
      }
    }
    
    // Safely handle expiry date
    DateTime expiryDate;
    try {
      if (json['expiryDate'] is String) {
        expiryDate = DateTime.parse(json['expiryDate']);
      } else {
        expiryDate = DateTime.now().add(const Duration(days: 30)); // Default expiry
      }
    } catch (e) {
      expiryDate = DateTime.now().add(const Duration(days: 30)); // Default expiry
    }
    
    // Safely convert stock quantity to int
    int stockQty = 0;
    if (json['stockQuantity'] != null) {
      if (json['stockQuantity'] is int) {
        stockQty = json['stockQuantity'];
      } else if (json['stockQuantity'] is String) {
        stockQty = int.tryParse(json['stockQuantity']) ?? 0;
      } else if (json['stockQuantity'] is num) {
        stockQty = (json['stockQuantity'] as num).toInt();
      }
    }
    
    // Safely convert rating to double
    double rating = 0.0;
    if (json['rating'] != null) {
      if (json['rating'] is num) {
        rating = (json['rating'] as num).toDouble();
      } else if (json['rating'] is String) {
        rating = double.tryParse(json['rating']) ?? 0.0;
      } else if (json['rating'] is Map && json['rating']['average'] != null) {
        // Handle case where rating might be an object with average field
        final ratingValue = json['rating']['average'];
        if (ratingValue is num) {
          rating = ratingValue.toDouble();
        } else if (ratingValue is String) {
          rating = double.tryParse(ratingValue) ?? 0.0;
        }
      }
    }
    
    return Product(
      id: id,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: price,
      imageUrl: json['imageUrl']?.toString(),
      category: json['category']?.toString() ?? 'Uncategorized',
      temperatureRequirement: tempReq,
      weight: weight,
      expiryDate: expiryDate,
      vendorId: json['vendorId']?.toString() ?? '',
      stockQuantity: stockQty,
      rating: rating,
      reviews: [],
    );
  }

  // Create Product from Map
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      price: map['price'],
      imageUrl: map['imageUrl'],
      category: map['category'],
      temperatureRequirement: TemperatureRequirement.fromMap(map['temperatureRequirement']),
      weight: map['weight'],
      expiryDate: DateTime.fromMillisecondsSinceEpoch(map['expiryDate']),
      vendorId: map['vendorId'],
      stockQuantity: map['stockQuantity'] ?? 0,
      rating: map['rating'] ?? 0.0,
      reviews: List<ProductReview>.from(map['reviews'].map((e) => ProductReview.fromMap(e))),
    );
  }

  // Copy product with modifications
  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    String? category,
    TemperatureRequirement? temperatureRequirement,
    double? weight,
    DateTime? expiryDate,
    String? vendorId,
    int? stockQuantity,
    double? rating,
    List<ProductReview>? reviews,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      temperatureRequirement: temperatureRequirement ?? this.temperatureRequirement,
      weight: weight ?? this.weight,
      expiryDate: expiryDate ?? this.expiryDate,
      vendorId: vendorId ?? this.vendorId,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      rating: rating ?? this.rating,
      reviews: reviews ?? this.reviews,
    );
  }
}

class TemperatureRequirement {
  final double minTemperature;
  final double maxTemperature;
  final TemperatureZone zone;

  TemperatureRequirement({
    required this.minTemperature,
    required this.maxTemperature,
    required this.zone,
  });

  // Convert TemperatureRequirement to Map
  Map<String, dynamic> toMap() {
    return {
      'minTemperature': minTemperature,
      'maxTemperature': maxTemperature,
      'zone': zone.toString().split('.').last,
    };
  }

  // Create TemperatureRequirement from Map
  factory TemperatureRequirement.fromJson(Map<String, dynamic> json) {
    // Safely convert minTemperature to double
    double minTemp = 0.0;
    if (json['minTemperature'] != null) {
      if (json['minTemperature'] is num) {
        minTemp = (json['minTemperature'] as num).toDouble();
      } else if (json['minTemperature'] is String) {
        minTemp = double.tryParse(json['minTemperature']) ?? 0.0;
      }
    }
    
    // Safely convert maxTemperature to double
    double maxTemp = 10.0;
    if (json['maxTemperature'] != null) {
      if (json['maxTemperature'] is num) {
        maxTemp = (json['maxTemperature'] as num).toDouble();
      } else if (json['maxTemperature'] is String) {
        maxTemp = double.tryParse(json['maxTemperature']) ?? 10.0;
      }
    }
    
    // Get zone safely
    String zoneStr = json['zone']?.toString() ?? 'chilled';
    TemperatureZone zone = TemperatureZone.values.firstWhere(
      (e) => e.name == zoneStr || e.toString().split('.').last == zoneStr,
      orElse: () => TemperatureZone.chilled,
    );
    
    return TemperatureRequirement(
      minTemperature: minTemp,
      maxTemperature: maxTemp,
      zone: zone,
    );
  }

  //======== FIX: ADDED THIS FACTORY ========
  factory TemperatureRequirement.fromMap(Map<String, dynamic> map) {
    return TemperatureRequirement.fromJson(map); // Delegate to fromJson
  }
}

enum TemperatureZone { frozen, chilled, cool, ambient }

extension TemperatureZoneExtension on TemperatureZone {
  String get displayName {
    switch (this) {
      case TemperatureZone.frozen:
        return 'Frozen';
      case TemperatureZone.chilled:
        return 'Chilled';
      case TemperatureZone.cool:
        return 'Cool';
      case TemperatureZone.ambient:
        return 'Ambient';
    }
  }
  
  String get temperatureRange {
    switch (this) {
      case TemperatureZone.frozen:
        return '-25°C to -18°C';
      case TemperatureZone.chilled:
        return '0°C to 4°C';
      case TemperatureZone.cool:
        return '8°C to 15°C';
      case TemperatureZone.ambient:
        return '15°C to 25°C';
    }
  }
  
  static TemperatureZone fromString(String value) {
    switch (value.toLowerCase()) {
      case 'frozen':
        return TemperatureZone.frozen;
      case 'chilled':
        return TemperatureZone.chilled;
      case 'cool':
        return TemperatureZone.cool;
      case 'ambient':
        return TemperatureZone.ambient;
      default:
        return TemperatureZone.chilled;
    }
  }
}

class ProductReview {
  final String id;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime date;
  
  ProductReview({
    required this.id,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.date,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'date': date.toIso8601String(),
    };
  }
  
  factory ProductReview.fromMap(Map<String, dynamic> map) {
    // Safely convert rating to double
    double rating = 0.0;
    if (map['rating'] != null) {
      if (map['rating'] is num) {
        rating = (map['rating'] as num).toDouble();
      } else if (map['rating'] is String) {
        rating = double.tryParse(map['rating']) ?? 0.0;
      }
    }
    
    // Safely handle date parsing
    DateTime date;
    try {
      date = map['date'] != null ? DateTime.parse(map['date']) : DateTime.now();
    } catch (e) {
      date = DateTime.now();
    }
    
    return ProductReview(
      id: map['_id']?.toString() ?? map['id']?.toString() ?? '',
      userId: map['userId']?.toString() ?? '',
      userName: map['userName']?.toString() ?? '',
      rating: rating,
      comment: map['comment']?.toString() ?? '',
      date: date,
    );
  }
}