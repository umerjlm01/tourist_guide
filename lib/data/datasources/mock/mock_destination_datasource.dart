import '../../../domain/entities/category.dart';
import '../../models/destination_model.dart';
import '../../models/review_model.dart';

/// Mock in-memory data source simulating a real REST API.
///
/// Returns hardcoded [DestinationModel] objects with a simulated network delay.
/// Replace this with a real [DioClient]-based implementation to connect to a live API.
class MockDestinationDataSource {
  static final List<DestinationModel> _destinations = _buildDestinations();

  /// Returns a paginated list. Optionally filtered by category.
  Future<List<DestinationModel>> getDestinations({
    int page = 1,
    int pageSize = 10,
    DestinationCategoryType? categoryType,
  }) async {
    await _simulateDelay();
    var filtered = _destinations;
    if (categoryType != null && categoryType != DestinationCategoryType.all) {
      filtered = _destinations
          .where((d) => d.category.type == categoryType)
          .toList();
    }
    final start = (page - 1) * pageSize;
    if (start >= filtered.length) return [];
    final end = (start + pageSize).clamp(0, filtered.length);
    return filtered.sublist(start, end);
  }

  /// Searches destinations by name, description, city, country, or tags.
  Future<List<DestinationModel>> searchDestinations({
    required String query,
    DestinationCategoryType? categoryType,
  }) async {
    await _simulateDelay(ms: 300);
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return _destinations;
    var results = _destinations.where((d) {
      return d.name.toLowerCase().contains(q) ||
          d.description.toLowerCase().contains(q) ||
          d.city.toLowerCase().contains(q) ||
          d.country.toLowerCase().contains(q) ||
          d.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
    if (categoryType != null && categoryType != DestinationCategoryType.all) {
      results = results.where((d) => d.category.type == categoryType).toList();
    }
    return results;
  }

  /// Returns a single destination by ID.
  Future<DestinationModel> getDestinationById(String id) async {
    await _simulateDelay();
    return _destinations.firstWhere(
      (d) => d.id == id,
      orElse: () => throw StateError('Destination not found: $id'),
    );
  }

  /// Returns featured destinations.
  Future<List<DestinationModel>> getFeaturedDestinations() async {
    await _simulateDelay(ms: 400);
    return _destinations.where((d) => d.isFeatured).toList();
  }

  Future<void> _simulateDelay({int ms = 600}) async {
    await Future.delayed(Duration(milliseconds: ms));
  }

  static List<ReviewModel> _makeReviews(String destId) {
    return [
      ReviewModel(
        id: '${destId}_r1',
        destinationId: destId,
        userId: 'u1',
        userName: 'Sarah Johnson',
        userAvatarUrl: 'https://i.pravatar.cc/150?img=1',
        rating: 5.0,
        comment:
            'Absolutely breathtaking! One of the most beautiful places I\'ve ever visited. The views are unmatched.',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      ReviewModel(
        id: '${destId}_r2',
        destinationId: destId,
        userId: 'u2',
        userName: 'Michael Chen',
        userAvatarUrl: 'https://i.pravatar.cc/150?img=3',
        rating: 4.5,
        comment:
            'Amazing experience overall. A must-visit if you\'re in the region. Highly recommended!',
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
      ),
      ReviewModel(
        id: '${destId}_r3',
        destinationId: destId,
        userId: 'u3',
        userName: 'Emma Davis',
        userAvatarUrl: 'https://i.pravatar.cc/150?img=5',
        rating: 4.0,
        comment:
            'Beautiful place, though it can get crowded during peak season. Go early morning for the best experience.',
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
    ];
  }

  static List<DestinationModel> _buildDestinations() {
    return [
      DestinationModel(
        id: 'd001',
        name: 'Machu Picchu',
        description:
            'Machu Picchu is an Incan citadel set high in the Andes Mountains in Peru, above the Sacred Valley. Built in the 15th century and later abandoned, it\'s renowned for its sophisticated dry-stone walls that fuse huge blocks without the use of mortar, intriguing buildings that play on astronomical alignments, and panoramic views. Its exact former use remains a mystery.',
        shortDescription: 'Ancient Incan citadel in the clouds of the Andes',
        imageUrl: 'https://images.unsplash.com/photo-1587595431973-160d0d94add1?w=800',
        imageUrls: [
          'https://images.unsplash.com/photo-1587595431973-160d0d94add1?w=800',
          'https://images.unsplash.com/photo-1526392060635-9d6019884377?w=800',
          'https://images.unsplash.com/photo-1580968028-5e4b42e62e3f?w=800',
        ],
        latitude: -13.1631,
        longitude: -72.5450,
        address: 'Aguas Calientes, Cusco Region',
        country: 'Peru',
        city: 'Aguas Calientes',
        rating: 4.9,
        reviewCount: 12850,
        reviews: _makeReviews('d001'),
        category: DestinationCategory.fromType(DestinationCategoryType.historical),
        tags: ['UNESCO', 'inca', 'ruins', 'mountains', 'history', 'peru'],
        isFeatured: true,
        createdAt: DateTime(2024, 1, 15),
        openingHours: '6:00 AM - 5:30 PM',
        entryFee: 45.0,
        currency: 'USD',
        website: 'https://machupicchu.gob.pe',
      ),
      DestinationModel(
        id: 'd002',
        name: 'Santorini',
        description:
            'Santorini is a stunning Greek island in the Aegean Sea, famous for its dramatic views, white-washed buildings topped with blue domes, and magnificent sunsets. The island was shaped by a volcanic eruption in ancient times and offers a unique landscape with black, red, and white beaches. Oia village is the most famous spot for breathtaking sunset views.',
        shortDescription: 'Iconic Greek island with white-washed domes and blue seas',
        imageUrl: 'https://images.unsplash.com/photo-1570077188670-e3a8d69ac5ff?w=800',
        imageUrls: [
          'https://images.unsplash.com/photo-1570077188670-e3a8d69ac5ff?w=800',
          'https://images.unsplash.com/photo-1613395877344-13d4a8e0d49e?w=800',
          'https://images.unsplash.com/photo-1601581975053-7c899da7347e?w=800',
        ],
        latitude: 36.3932,
        longitude: 25.4615,
        address: 'Fira, Santorini',
        country: 'Greece',
        city: 'Santorini',
        rating: 4.8,
        reviewCount: 9420,
        reviews: _makeReviews('d002'),
        category: DestinationCategory.fromType(DestinationCategoryType.islands),
        tags: ['island', 'greece', 'sunset', 'sea', 'beaches', 'romantic'],
        isFeatured: true,
        createdAt: DateTime(2024, 2, 10),
        website: 'https://santorini.gr',
      ),
      DestinationModel(
        id: 'd003',
        name: 'Mount Fuji',
        description:
            'Mount Fuji is Japan\'s highest peak at 3,776 meters, and one of the country\'s most iconic symbols. This active volcano is a UNESCO World Heritage Site and a holy mountain to Shinto and Buddhist worshippers. It\'s surrounded by national parks and five beautiful lakes (Fuji Five Lakes) with unparalleled views of the mountain\'s perfect symmetrical cone.',
        shortDescription: "Japan's sacred volcano and highest peak",
        imageUrl: 'https://images.unsplash.com/photo-1490806843957-31f4c9a91c65?w=800',
        imageUrls: [
          'https://images.unsplash.com/photo-1490806843957-31f4c9a91c65?w=800',
          'https://images.unsplash.com/photo-1553284965-83fd3e82fa5a?w=800',
          'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
        ],
        latitude: 35.3606,
        longitude: 138.7274,
        address: 'Fujinomiya, Shizuoka',
        country: 'Japan',
        city: 'Fujinomiya',
        rating: 4.9,
        reviewCount: 15600,
        reviews: _makeReviews('d003'),
        category: DestinationCategory.fromType(DestinationCategoryType.mountains),
        tags: ['volcano', 'japan', 'mountain', 'hiking', 'UNESCO', 'nature'],
        isFeatured: true,
        createdAt: DateTime(2024, 1, 5),
        openingHours: 'Climbing season: July - September',
        entryFee: 2000,
        currency: 'JPY',
      ),
      DestinationModel(
        id: 'd004',
        name: 'Maldives Atolls',
        description:
            'The Maldives is a tropical paradise in the Indian Ocean known for its crystal-clear turquoise waters, vibrant coral reefs, and pristine white-sand beaches. This island nation consists of 26 atolls and over 1,000 coral islands. It\'s renowned for its luxury overwater bungalows and incredible marine biodiversity, making it a top destination for snorkeling and diving.',
        shortDescription: 'Tropical paradise with overwater bungalows and coral reefs',
        imageUrl: 'https://images.unsplash.com/photo-1514282401047-d79a71a590e8?w=800',
        imageUrls: [
          'https://images.unsplash.com/photo-1514282401047-d79a71a590e8?w=800',
          'https://images.unsplash.com/photo-1573843981267-be1999ff37cd?w=800',
          'https://images.unsplash.com/photo-1565373677928-80869e757b52?w=800',
        ],
        latitude: 3.2028,
        longitude: 73.2207,
        address: 'North Malé Atoll',
        country: 'Maldives',
        city: 'Malé',
        rating: 4.9,
        reviewCount: 7830,
        reviews: _makeReviews('d004'),
        category: DestinationCategory.fromType(DestinationCategoryType.beaches),
        tags: ['beach', 'ocean', 'luxury', 'diving', 'tropical', 'island'],
        isFeatured: true,
        createdAt: DateTime(2024, 3, 1),
        entryFee: 0,
        currency: 'USD',
      ),
      DestinationModel(
        id: 'd005',
        name: 'Colosseum',
        description:
            'The Colosseum is an oval amphitheatre in the centre of Rome, Italy. Built of travertine limestone, tuff, and brick-faced concrete, it is the largest ancient amphitheatre ever built, and is still the largest standing amphitheatre in the world. Construction began under the emperor Vespasian in AD 72 and was completed in AD 80 under his successor Titus.',
        shortDescription: 'Ancient Roman amphitheatre icon in the heart of Rome',
        imageUrl: 'https://images.unsplash.com/photo-1552832230-c0197dd311b5?w=800',
        imageUrls: [
          'https://images.unsplash.com/photo-1552832230-c0197dd311b5?w=800',
          'https://images.unsplash.com/photo-1555992336-03a23c7b20ee?w=800',
          'https://images.unsplash.com/photo-1503707565879-af168ba9bff8?w=800',
        ],
        latitude: 41.8902,
        longitude: 12.4922,
        address: 'Piazza del Colosseo, 1, Rome',
        country: 'Italy',
        city: 'Rome',
        rating: 4.8,
        reviewCount: 22400,
        reviews: _makeReviews('d005'),
        category: DestinationCategory.fromType(DestinationCategoryType.historical),
        tags: ['roman', 'ancient', 'italy', 'ruins', 'UNESCO', 'history'],
        isFeatured: false,
        createdAt: DateTime(2024, 2, 20),
        openingHours: '9:00 AM - 7:00 PM',
        entryFee: 18.0,
        currency: 'EUR',
        website: 'https://www.colosseo.it',
      ),
      DestinationModel(
        id: 'd006',
        name: 'Bali',
        description:
            'Bali is a province of Indonesia and also the name of the main island. Bali is part of the Lesser Sunda Islands and is renowned for its highly developed arts, including traditional and modern dance, sculpture, painting, leather, metalworking, and music. It is known for its volcanic mountains, terraced rice fields, beaches, and coral reefs, all set against a backdrop of lush, green landscape.',
        shortDescription: 'Island of the Gods with temples, rice terraces & beaches',
        imageUrl: 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800',
        imageUrls: [
          'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800',
          'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800',
          'https://images.unsplash.com/photo-1539367628448-4bc5c9d171c8?w=800',
        ],
        latitude: -8.3405,
        longitude: 115.0920,
        address: 'Ubud, Bali',
        country: 'Indonesia',
        city: 'Ubud',
        rating: 4.7,
        reviewCount: 18300,
        reviews: _makeReviews('d006'),
        category: DestinationCategory.fromType(DestinationCategoryType.cultural),
        tags: ['temples', 'rice terraces', 'culture', 'beaches', 'surf', 'yoga'],
        isFeatured: true,
        createdAt: DateTime(2024, 1, 25),
      ),
      DestinationModel(
        id: 'd007',
        name: 'Amazon Rainforest',
        description:
            'The Amazon rainforest, also known locally as the Amazonia, is a moist broadleaf tropical rainforest in the Amazon biome that covers most of the Amazon basin of South America. This basin encompasses 7,000,000 km² (2,700,000 sq mi), of which 5,500,000 km² (2,100,000 sq mi) are covered by the rainforest. It is the world\'s largest rainforest.',
        shortDescription: "World's largest rainforest teeming with biodiversity",
        imageUrl: 'https://images.unsplash.com/photo-1447684808650-354e57f5f4fd?w=800',
        imageUrls: [
          'https://images.unsplash.com/photo-1447684808650-354e57f5f4fd?w=800',
          'https://images.unsplash.com/photo-1516026672322-bc52d61a55d5?w=800',
          'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=800',
        ],
        latitude: -3.4653,
        longitude: -62.2159,
        address: 'Manaus, Amazonas',
        country: 'Brazil',
        city: 'Manaus',
        rating: 4.8,
        reviewCount: 5200,
        reviews: _makeReviews('d007'),
        category: DestinationCategory.fromType(DestinationCategoryType.nature),
        tags: ['jungle', 'wildlife', 'amazon', 'eco-tourism', 'adventure', 'nature'],
        isFeatured: false,
        createdAt: DateTime(2024, 4, 12),
        entryFee: 50.0,
        currency: 'USD',
      ),
      DestinationModel(
        id: 'd008',
        name: 'Banff National Park',
        description:
            'Banff National Park is Canada\'s oldest national park and the third-oldest in the world. Located in the Canadian Rockies in Alberta, it spans 6,641 km². Peaks, glaciers, and vivid turquoise lakes define the landscape. Highlights include glacially fed Lake Louise and Moraine Lake, the Icefields Parkway, and the charming town of Banff.',
        shortDescription: 'Turquoise lakes and glacier peaks in the Canadian Rockies',
        imageUrl: 'https://images.unsplash.com/photo-1561836043-cfc6bf2cc5cb?w=800',
        imageUrls: [
          'https://images.unsplash.com/photo-1561836043-cfc6bf2cc5cb?w=800',
          'https://images.unsplash.com/photo-1598524374912-e7a2a77e8f8f?w=800',
          'https://images.unsplash.com/photo-1508193638397-1c4234db14d8?w=800',
        ],
        latitude: 51.4968,
        longitude: -115.9281,
        address: 'Banff, Alberta',
        country: 'Canada',
        city: 'Banff',
        rating: 4.9,
        reviewCount: 11200,
        reviews: _makeReviews('d008'),
        category: DestinationCategory.fromType(DestinationCategoryType.mountains),
        tags: ['canada', 'rockies', 'lakes', 'hiking', 'wildlife', 'photography'],
        isFeatured: true,
        createdAt: DateTime(2024, 3, 8),
        entryFee: 21.5,
        currency: 'CAD',
        website: 'https://www.pc.gc.ca/banff',
      ),
      DestinationModel(
        id: 'd009',
        name: 'Angkor Wat',
        description:
            'Angkor Wat is a temple complex in Cambodia and one of the largest religious monuments in the world. It was originally constructed as a Hindu temple of worship for the Khmer Empire, before gradually transforming into a Buddhist temple by the end of the 12th century. The temple is at the top of Cambodian architectural achievement and is regarded as a UNESCO World Heritage Site.',
        shortDescription: 'Magnificent Khmer temple amid ancient jungle ruins',
        imageUrl: 'https://images.unsplash.com/photo-1528181304800-259b08848526?w=800',
        imageUrls: [
          'https://images.unsplash.com/photo-1528181304800-259b08848526?w=800',
          'https://images.unsplash.com/photo-1563492065599-3520f775eeed?w=800',
          'https://images.unsplash.com/photo-1583417319070-4a69db38a482?w=800',
        ],
        latitude: 13.4125,
        longitude: 103.8670,
        address: 'Siem Reap Province',
        country: 'Cambodia',
        city: 'Siem Reap',
        rating: 4.8,
        reviewCount: 14700,
        reviews: _makeReviews('d009'),
        category: DestinationCategory.fromType(DestinationCategoryType.historical),
        tags: ['temple', 'UNESCO', 'khmer', 'ruins', 'cambodia', 'archaeology'],
        isFeatured: false,
        createdAt: DateTime(2024, 2, 5),
        openingHours: '5:00 AM - 5:30 PM',
        entryFee: 37.0,
        currency: 'USD',
      ),
      DestinationModel(
        id: 'd010',
        name: 'Patagonia',
        description:
            'Patagonia is the southernmost tip of the world, shared between Chile and Argentina. It features extraordinary national parks such as Torres del Paine and Los Glaciares, which contain dramatic landscapes of granite towers, turquoise lakes, and massive glaciers. It\'s a paradise for hikers, trekkers, and nature lovers seeking remote, wild beauty.',
        shortDescription: 'Wild glacial wilderness at the end of the world',
        imageUrl: 'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=800',
        imageUrls: [
          'https://images.unsplash.com/photo-1519681393784-d120267933ba?w=800',
          'https://images.unsplash.com/photo-1551632811-561732d1e306?w=800',
          'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800',
        ],
        latitude: -50.9423,
        longitude: -73.4068,
        address: 'Torres del Paine, Magallanes',
        country: 'Chile',
        city: 'Puerto Natales',
        rating: 4.9,
        reviewCount: 6300,
        reviews: _makeReviews('d010'),
        category: DestinationCategory.fromType(DestinationCategoryType.adventure),
        tags: ['hiking', 'glaciers', 'trekking', 'wilderness', 'chile', 'argentina'],
        isFeatured: false,
        createdAt: DateTime(2024, 4, 20),
        entryFee: 21500,
        currency: 'CLP',
      ),
      DestinationModel(
        id: 'd011',
        name: 'Kyoto',
        description:
            'Kyoto, once the capital of Japan, is well-known for its numerous classical Buddhist temples, as well as gardens, imperial palaces, Shinto shrines, and traditional wooden houses. Kyoto is also known for formal traditions such as kaiseki dining and geisha arts performances. In autumn, the hills of the city come alive with brilliant foliage colors.',
        shortDescription: 'Ancient Japanese capital of temples, shrines and geisha',
        imageUrl: 'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?w=800',
        imageUrls: [
          'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?w=800',
          'https://images.unsplash.com/photo-1545569341-9eb8b30979d9?w=800',
          'https://images.unsplash.com/photo-1528360983277-13d401cdc186?w=800',
        ],
        latitude: 35.0116,
        longitude: 135.7681,
        address: 'Higashiyama, Kyoto',
        country: 'Japan',
        city: 'Kyoto',
        rating: 4.8,
        reviewCount: 19500,
        reviews: _makeReviews('d011'),
        category: DestinationCategory.fromType(DestinationCategoryType.cultural),
        tags: ['japan', 'temples', 'culture', 'geisha', 'gardens', 'history'],
        isFeatured: false,
        createdAt: DateTime(2024, 1, 30),
        website: 'https://kyoto.travel',
      ),
      DestinationModel(
        id: 'd012',
        name: 'New York City',
        description:
            'New York City comprises 5 boroughs sitting where the Hudson River meets the Atlantic Ocean. At its core is Manhattan, a densely populated borough that\'s among the world\'s major commercial, financial and cultural centers. Its iconic sites include skyscrapers such as the Empire State Building and sprawling Central Park. Broadway theater and world-class museums make it a top destination.',
        shortDescription: 'The city that never sleeps: iconic skyline and culture',
        imageUrl: 'https://images.unsplash.com/photo-1534430480872-3498386e7856?w=800',
        imageUrls: [
          'https://images.unsplash.com/photo-1534430480872-3498386e7856?w=800',
          'https://images.unsplash.com/photo-1496442226666-8d4d0e62e6e9?w=800',
          'https://images.unsplash.com/photo-1541336032412-2048a678540d?w=800',
        ],
        latitude: 40.7128,
        longitude: -74.0060,
        address: 'Manhattan, New York',
        country: 'USA',
        city: 'New York',
        rating: 4.7,
        reviewCount: 31200,
        reviews: _makeReviews('d012'),
        category: DestinationCategory.fromType(DestinationCategoryType.cityBreaks),
        tags: ['city', 'skyline', 'broadway', 'museums', 'food', 'shopping'],
        isFeatured: true,
        createdAt: DateTime(2024, 3, 15),
      ),
    ];
  }
}
