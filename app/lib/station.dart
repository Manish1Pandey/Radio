/// A station that can be played: either an FM frequency or an internet stream.
class Station {
  const Station.fm(int this.khz)
      : url = null,
        name = '',
        detail = '';

  const Station.online({
    required this.name,
    required String this.url,
    this.detail = '',
  }) : khz = null;

  final int? khz;
  final String? url;
  final String name;
  final String detail;

  bool get isFm => khz != null;
  String get id => isFm ? 'fm:$khz' : url!;
  String get title => isFm ? '${mhz(khz!)} FM' : name;

  static String mhz(int khz) => (khz / 1000).toStringAsFixed(1);

  Map<String, Object?> toJson() =>
      {'khz': khz, 'url': url, 'name': name, 'detail': detail};

  factory Station.fromJson(Map<String, Object?> json) => json['khz'] != null
      ? Station.fm(json['khz']! as int)
      : Station.online(
          name: json['name']! as String,
          url: json['url']! as String,
          detail: json['detail'] as String? ?? '',
        );
}
