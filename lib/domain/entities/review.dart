import 'package:equatable/equatable.dart';

/// Domain entity representing a user review for a destination.
class Review extends Equatable {
  final String id;
  final String destinationId;
  final String userId;
  final String userName;
  final String? userAvatarUrl;
  final double rating;
  final String comment;
  final DateTime createdAt;

  const Review({
    required this.id,
    required this.destinationId,
    required this.userId,
    required this.userName,
    this.userAvatarUrl,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, rating, comment];
}
