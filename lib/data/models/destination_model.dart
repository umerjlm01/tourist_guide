import '../../domain/entities/destination.dart';
import '../../domain/entities/category.dart';
import 'review_model.dart';

/// Data model extending [Destination] entity.
/// Handles JSON serialization / deserialization for API and Hive.
class DestinationModel extends Destination {
  const DestinationModel({
    required super.id,
    required super.name,
    required super.description,
    required super.shortDescription,
    required super.imageUrl,
    required super.imageUrls,
    required super.latitude,
    required super.longitude,
    required super.address,
    required super.country,
    required super.city,
    required super.rating,
    required super.reviewCount,
    required super.reviews,
    required super.category,
    required super.tags,
    required super.isFeatured,
    required super.createdAt,
    super.website,
    super.phone,
    super.openingHours,
    super.entryFee,
    super.currency,
  });

  factory DestinationModel.fromJson(Map<String, dynamic> json) {
    return DestinationModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      shortDescription: json['short_description'] as String,
      imageUrl: json['image_url'] as String,
      imageUrls: List<String>.from(json['image_urls'] as List),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String,
      country: json['country'] as String,
      city: json['city'] as String,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['review_count'] as int,
      reviews: (json['reviews'] as List<dynamic>? ?? [])
          .map((r) => ReviewModel.fromJson(r as Map<String, dynamic>))
          .toList(),
      category: _parseCategory(json['category'] as String),
      tags: List<String>.from(json['tags'] as List),
      isFeatured: json['is_featured'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      website: json['website'] as String?,
      phone: json['phone'] as String?,
      openingHours: json['opening_hours'] as String?,
      entryFee: (json['entry_fee'] as num?)?.toDouble(),
      currency: json['currency'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'short_description': shortDescription,
      'image_url': imageUrl,
      'image_urls': imageUrls,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'country': country,
      'city': city,
      'rating': rating,
      'review_count': reviewCount,
      'reviews': reviews
          .map((r) => ReviewModel(
                id: r.id,
                destinationId: r.destinationId,
                userId: r.userId,
                userName: r.userName,
                userAvatarUrl: r.userAvatarUrl,
                rating: r.rating,
                comment: r.comment,
                createdAt: r.createdAt,
              ).toJson())
          .toList(),
      'category': category.type.name,
      'tags': tags,
      'is_featured': isFeatured,
      'created_at': createdAt.toIso8601String(),
      'website': website,
      'phone': phone,
      'opening_hours': openingHours,
      'entry_fee': entryFee,
      'currency': currency,
    };
  }

  /// Creates a [DestinationModel] from a domain [Destination] entity.
  factory DestinationModel.fromEntity(Destination d) {
    return DestinationModel(
      id: d.id,
      name: d.name,
      description: d.description,
      shortDescription: d.shortDescription,
      imageUrl: d.imageUrl,
      imageUrls: d.imageUrls,
      latitude: d.latitude,
      longitude: d.longitude,
      address: d.address,
      country: d.country,
      city: d.city,
      rating: d.rating,
      reviewCount: d.reviewCount,
      reviews: d.reviews,
      category: d.category,
      tags: d.tags,
      isFeatured: d.isFeatured,
      createdAt: d.createdAt,
      website: d.website,
      phone: d.phone,
      openingHours: d.openingHours,
      entryFee: d.entryFee,
      currency: d.currency,
    );
  }

  static DestinationCategory _parseCategory(String categoryStr) {
    final type = DestinationCategoryType.values.firstWhere(
      (e) => e.name == categoryStr,
      orElse: () => DestinationCategoryType.all,
    );
    return DestinationCategory.fromType(type);
  }
}
