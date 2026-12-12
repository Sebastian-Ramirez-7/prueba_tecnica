class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.companyName,
    this.username = '',
    this.website = '',
    this.address,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String companyName;
  final String username;
  final String website;
  final Address? address;

  /// Nombre sin títulos al inicio ("Mrs. Dennis Schulist" -> "Dennis Schulist").
  /// Se usa para ordenar, agrupar por letra y sacar iniciales.
  String get sortName {
    final words = name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    while (words.length > 1 && words.first.endsWith('.')) {
      words.removeAt(0);
    }
    return words.join(' ');
  }

  /// Solo `id` es obligatorio. Si falta un texto o un objeto anidado
  /// (por ejemplo `company`) se usa un valor vacío en lugar de romper la lista.
  factory User.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! int) {
      throw FormatException('User sin id válido', json);
    }

    final company = json['company'];
    final address = json['address'];

    return User(
      id: id,
      name: _string(json['name']),
      email: _string(json['email']),
      phone: _string(json['phone']),
      companyName: company is Map<String, dynamic> ? _string(company['name']) : '',
      username: _string(json['username']),
      website: _string(json['website']),
      address: address is Map<String, dynamic> ? Address.fromJson(address) : null,
    );
  }
}

class Address {
  const Address({
    this.street = '',
    this.suite = '',
    this.city = '',
    this.zipcode = '',
  });

  final String street;
  final String suite;
  final String city;
  final String zipcode;

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      street: _string(json['street']),
      suite: _string(json['suite']),
      city: _string(json['city']),
      zipcode: _string(json['zipcode']),
    );
  }

  /// "Kulas Light, Apt. 556, Gwenborough 92998-3874"
  String get formatted {
    final cityLine = [city, zipcode].where((s) => s.isNotEmpty).join(' ');
    return [street, suite, cityLine].where((s) => s.isNotEmpty).join(', ');
  }
}

String _string(Object? value) => value is String ? value.trim() : '';
