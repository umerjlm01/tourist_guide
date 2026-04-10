import 'package:equatable/equatable.dart';

/// Enum for all available destination categories.
enum DestinationCategoryType {
  all,
  mountains,
  beaches,
  historical,
  cultural,
  adventure,
  cityBreaks,
  nature,
  islands,
}

/// Domain entity representing a category with display metadata.
class DestinationCategory extends Equatable {
  final DestinationCategoryType type;
  final String label;
  final String emoji;

  const DestinationCategory({
    required this.type,
    required this.label,
    required this.emoji,
  });

  @override
  List<Object?> get props => [type];

  /// All available categories for display in the UI.
  static List<DestinationCategory> get all => [
        const DestinationCategory(
            type: DestinationCategoryType.all, label: 'All', emoji: '🌍'),
        const DestinationCategory(
            type: DestinationCategoryType.mountains,
            label: 'Mountains',
            emoji: '🏔️'),
        const DestinationCategory(
            type: DestinationCategoryType.beaches, label: 'Beaches', emoji: '🏖️'),
        const DestinationCategory(
            type: DestinationCategoryType.historical,
            label: 'Historical',
            emoji: '🏛️'),
        const DestinationCategory(
            type: DestinationCategoryType.cultural,
            label: 'Cultural',
            emoji: '🎭'),
        const DestinationCategory(
            type: DestinationCategoryType.adventure,
            label: 'Adventure',
            emoji: '🧗'),
        const DestinationCategory(
            type: DestinationCategoryType.cityBreaks,
            label: 'City Breaks',
            emoji: '🏙️'),
        const DestinationCategory(
            type: DestinationCategoryType.nature, label: 'Nature', emoji: '🌿'),
        const DestinationCategory(
            type: DestinationCategoryType.islands, label: 'Islands', emoji: '🏝️'),
      ];

  static DestinationCategory fromType(DestinationCategoryType type) {
    return all.firstWhere((c) => c.type == type);
  }
}
