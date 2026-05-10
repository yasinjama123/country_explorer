class Country {
  final String name;
  final String flagUrl;
  final String capital;
  final String region;
  final int population;
  final double area; // ✅ Added field

  Country({
    required this.name,
    required this.flagUrl,
    required this.capital,
    required this.region,
    required this.population,
    required this.area,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      name: json['name']['common'] as String,
      flagUrl: json['flags']['png'] as String,
      capital: (json['capital'] != null && (json['capital'] as List).isNotEmpty)
          ? json['capital'][0] as String
          : 'N/A',
      region: json['region'] ?? 'N/A',
      population: (json['population'] ?? 0) as int,
      area: (json['area'] ?? 0.0).toDouble(), // ✅ Added parsing
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'flagUrl': flagUrl,
        'capital': capital,
        'region': region,
        'population': population,
        'area': area,
      };
}
