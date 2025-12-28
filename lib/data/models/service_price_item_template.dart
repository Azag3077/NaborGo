class ServicePriceItemTemplate {
  const ServicePriceItemTemplate({
    required this.id,
    required this.serviceId,
    required this.name,
    required this.sortOrder,
    required this.isActive,
  });

  final String id;
  final int serviceId;
  final String name;
  final int sortOrder;
  final bool isActive;

  factory ServicePriceItemTemplate.fromJson(Map<String, dynamic> json) {
    return ServicePriceItemTemplate(
      id: json['id'],
      serviceId: json['serviceId'],
      name: json['name'],
      sortOrder: json['sortOrder'],
      isActive: json['isActive'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceId': serviceId,
      'name': name,
      'sortOrder': sortOrder,
      'isActive': isActive,
    };
  }
}
