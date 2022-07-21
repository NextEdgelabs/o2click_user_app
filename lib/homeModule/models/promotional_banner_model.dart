class PromotionalBanner {
  final String id;
  final String banner;
  final DateTime? endDate;
  final String route;

  PromotionalBanner({
    required this.id,
    required this.banner,
    this.endDate,
    required this.route,
  });

  static PromotionalBanner jsonToBanner(Map banner) => PromotionalBanner(
        id: banner['_id'],
        banner: banner['banner'],
        endDate: banner['endDate'] != null
            ? DateTime.parse(banner['endDate']).toLocal()
            : null,
        route: banner['route'],
      );
}
