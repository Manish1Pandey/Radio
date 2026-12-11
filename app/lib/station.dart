/// A station that can be played: either an FM frequency or an internet stream.
class Station {
  const Station.fm(int this.khz)
    : url = null,
      name = '',
      detail = '',
      logo = '',
      tags = const [],
      codec = '',
      bitrate = 0,
      country = '',
      votes = 0;

  const Station.online({
    required this.name,
    required String this.url,
    this.detail = '',
    this.logo = '',
    this.tags = const [],
    this.codec = '',
    this.bitrate = 0,
    this.country = '',
    this.votes = 0,
  }) : khz = null;

  final int? khz;
  final String? url;
  final String name;

  /// Language and region, e.g. "hindi · maharashtra".
  final String detail;
  final String logo;
  final List<String> tags;
  final String codec;
  final int bitrate;
  final String country;
  final int votes;

  /// Genre tags without the ones that only repeat the language, e.g. "hindi".
  List<String> get genres {
    final words = detail.toLowerCase().split(RegExp(r'[·,\s]+')).toSet();
    return [
      for (final tag in tags)
        if (!words.contains(tag)) tag,
    ];
  }

  bool get isFm => khz != null;
  String get id => isFm ? 'fm:$khz' : url!;
  String get title => isFm ? '${mhz(khz!)} FM' : name;

  /// Country and sound quality on one line.
  String get meta => [
    if (country.isNotEmpty) country,
    if (bitrate > 0) '$bitrate kbps',
    if (codec.isNotEmpty) codec,
  ].join(' · ');

  static String mhz(int khz) => (khz / 1000).toStringAsFixed(1);

  Map<String, Object?> toJson() => {
    'khz': khz,
    'url': url,
    'name': name,
    'detail': detail,
    'logo': logo,
    'tags': tags,
    'codec': codec,
    'bitrate': bitrate,
    'country': country,
    'votes': votes,
  };

  factory Station.fromJson(Map<String, Object?> json) => json['khz'] != null
      ? Station.fm(json['khz']! as int)
      : Station.online(
          name: json['name']! as String,
          url: json['url']! as String,
          detail: json['detail'] as String? ?? '',
          logo: json['logo'] as String? ?? '',
          tags: [for (final tag in json['tags'] as List? ?? const []) '$tag'],
          codec: json['codec'] as String? ?? '',
          bitrate: (json['bitrate'] as num?)?.toInt() ?? 0,
          country: json['country'] as String? ?? '',
          votes: (json['votes'] as num?)?.toInt() ?? 0,
        );
}
