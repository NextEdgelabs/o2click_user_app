class Service {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final Map price;

  Service(
      {required this.id,
      required this.name,
      required this.description,
      required this.imageUrl,
      required this.price});

  static Service jsonToService(Map serviceData) => Service(
      id: serviceData['_id'],
      name: serviceData['name'],
      description: serviceData['description'] ?? '',
      imageUrl: serviceData['imageUrl'] ?? '',
      price: serviceData['price']);
}
