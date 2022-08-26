class PromotionalBanner {
  final String id;
  final String banner;
  final DateTime? endDate;
  final String path;
  final String link;

  PromotionalBanner({
    required this.id,
    required this.banner,
    this.endDate,
    required this.path,
    required this.link,
  });

  static PromotionalBanner jsonToBanner(Map banner) => PromotionalBanner(
        id: banner['_id'],
        banner: banner['imageUrl'],
        endDate: banner['endDate'] != null
            ? DateTime.parse(banner['endDate']).toLocal()
            : null,
        path: banner['path'] ?? '',
        link: banner['link'] ?? '',
      );
}
