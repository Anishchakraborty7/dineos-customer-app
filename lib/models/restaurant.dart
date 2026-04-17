class Restaurant {
  final String name;
  final String? tagline;
  final String? aboutText;
  final String? logoUrl;
  final String? heroImageUrl;
  final String primaryColor;
  final String secondaryColor;
  final String? city;
  final String? address;
  final String? phone;
  final String? instagram;
  final String? facebook;
  final String? whatsapp;
  final String? mapsLink;
  final Map<String, dynamic> features;

  const Restaurant({
    required this.name,
    this.tagline,
    this.aboutText,
    this.logoUrl,
    this.heroImageUrl,
    this.primaryColor = '#E63946',
    this.secondaryColor = '#1D3557',
    this.city,
    this.address,
    this.phone,
    this.instagram,
    this.facebook,
    this.whatsapp,
    this.mapsLink,
    this.features = const {},
  });

  factory Restaurant.fromJson(Map<String, dynamic> j) => Restaurant(
    name:           j['name'] ?? 'Restaurant',
    tagline:        j['tagline'],
    aboutText:      j['about_text'],
    logoUrl:        j['logo_url'],
    heroImageUrl:   j['hero_image_url'],
    primaryColor:   j['primary_color'] ?? '#E63946',
    secondaryColor: j['secondary_color'] ?? '#1D3557',
    city:           j['city'],
    address:        j['address'],
    phone:          j['owner_phone'],
    instagram:      j['social_instagram'],
    facebook:       j['social_facebook'],
    whatsapp:       j['social_whatsapp'],
    mapsLink:       j['maps_link'],
    features:       (j['plan_limits_features'] as Map<String, dynamic>?) ?? (j['features_enabled'] as Map<String, dynamic>?) ?? {},
  );

  bool get hasOnlineOrdering => features['online_ordering'] == true;
  bool get hasReservations    => features['table_reservation'] == true;
  bool get hasEvents          => features['events'] == true;
}
