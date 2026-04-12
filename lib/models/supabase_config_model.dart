class SupabaseConfigModel {
  final String url;
  final String anonKey;

  const SupabaseConfigModel({
    required this.url,
    required this.anonKey,
  });

  bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static const empty = SupabaseConfigModel(url: '', anonKey: '');

  Map<String, dynamic> toMap() {
    return {
      'url': url,
      'anon_key': anonKey,
    };
  }

  factory SupabaseConfigModel.fromMap(Map<String, dynamic> map) {
    return SupabaseConfigModel(
      url: map['url'] as String? ?? '',
      anonKey: map['anon_key'] as String? ?? '',
    );
  }

  @override
  String toString() => 'SupabaseConfigModel(url: $url, configured: $isConfigured)';
}
