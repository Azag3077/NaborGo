class Offer {
  const Offer({
    required this.id,
    required this.name,
    required this.photoFileUri,
    required this.distanceAwayInMetres,
    required this.address,
    required this.response,
    required this.price,
    required this.userId,
    required this.createdOn,
  });

  final int id;
  final String response;
  final double price;
  final num distanceAwayInMetres;
  final String address;
  final String userId;
  final DateTime createdOn;
  final String name;
  final String photoFileUri;

  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      id: json['id'],
      response: json['response'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      address: json['address'],
      price: (json['price'] as num).toDouble(),
      userId: json['userId'],
      createdOn: DateTime.parse(json['createdOn'] + 'Z').toUtc(),
      name: json['name'],
      photoFileUri: json['photoFileUri'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'response': response,
      'price': price,
      'userId': userId,
      'address': address,
      'distanceAwayInMetres': distanceAwayInMetres,
      'createdOn': createdOn.toIso8601String(),
      'name': name,
      'photoFileUri': photoFileUri,
    };
  }
}

class CustomerOffers {
  const CustomerOffers({
    this.customerAddress,
    required this.offers,
  });

  final String? customerAddress;
  final List<Offer> offers;

  factory CustomerOffers.fromJson(Map<String, dynamic> json) {
    return CustomerOffers(
      customerAddress: json['customerAddress'],
      offers: List<Offer>.from(
        json['offers'].map((x) => Offer.fromJson(x)),
      ),
    );
  }

  CustomerOffers copyWith({
    String? customerAddress,
    List<Offer>? offers,
  }) {
    return CustomerOffers(
      customerAddress: customerAddress ?? this.customerAddress,
      offers: offers ?? this.offers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerAddress': customerAddress,
      'offers': offers.map((x) => x.toJson()).toList(),
    };
  }
}
