import 'package:equatable/equatable.dart';
import 'review.dart';
import 'category.dart';

/// Core domain entity representing a tourist destination.
/// Pure Dart class — has NO dependency on Flutter or data-layer packages.
class Destination extends Equatable {
  final String id;
  final String name;
  final String description;
  final String shortDescription;
  final String imageUrl;
  final List<String> imageUrls;
  final double latitude;
  final double longitude;
  final String address;
  final String country;
  final String city;
  final double rating;
  final int reviewCount;
  final List<Review> reviews;
  final DestinationCategory category;
  final List<String> tags;
  final bool isFeatured;
  final String? website;
  final String? phone;
  final String? openingHours;
  final double? entryFee;
  final String? currency;
  final DateTime createdAt;

  const Destination({
    required this.id,
    required this.name,
    required this.description,
    required this.shortDescription,
    required this.imageUrl,
    required this.imageUrls,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.country,
    required this.city,
    required this.rating,
    required this.reviewCount,
    required this.reviews,
    required this.category,
    required this.tags,
    required this.isFeatured,
    required this.createdAt,
    this.website,
    this.phone,
    this.openingHours,
    this.entryFee,
    this.currency,
  });

  @override
  List<Object?> get props => [id, name, rating, category];

  /// Creates a copy with updated fields.
  Destination copyWith({
    String? id,
    String? name,
    String? description,
    String? shortDescription,
    String? imageUrl,
    List<String>? imageUrls,
    double? latitude,
    double? longitude,
    String? address,
    String? country,
    String? city,
    double? rating,
    int? reviewCount,
    List<Review>? reviews,
    DestinationCategory? category,
    List<String>? tags,
    bool? isFeatured,
    DateTime? createdAt,
    String? website,
    String? phone,
    String? openingHours,
    double? entryFee,
    String? currency,
  }) {
    return Destination(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      imageUrl: imageUrl ?? this.imageUrl,
      imageUrls: imageUrls ?? this.imageUrls,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      country: country ?? this.country,
      city: city ?? this.city,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      reviews: reviews ?? this.reviews,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt ?? this.createdAt,
      website: website ?? this.website,
      phone: phone ?? this.phone,
      openingHours: openingHours ?? this.openingHours,
      entryFee: entryFee ?? this.entryFee,
      currency: currency ?? this.currency,
    );
  }
}
