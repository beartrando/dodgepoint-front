/// Аватарка профиля. Формат значения (совпадает с сервером):
/// - `""`                 — нет аватарки;
/// - `preset:<1..4>`      — предустановленная иконка;
/// - `gravatar:<sha256>`  — Gravatar по sha256-хешу email.
class ProfileAvatar {
  static const int presetCount = 4;

  /// Значение, которое клиент отправляет при выборе Gravatar (вместе с email);
  /// сервер сам превращает его в `gravatar:<sha256>`.
  static const String gravatarRequest = 'gravatar';

  static final RegExp _presetPattern = RegExp('^preset:([1-$presetCount])\$');
  static final RegExp _gravatarPattern = RegExp(r'^gravatar:([0-9a-f]{64})$');

  final String value;

  ProfileAvatar(String value) : value = value.trim() {
    if (this.value.isNotEmpty &&
        !_presetPattern.hasMatch(this.value) &&
        !_gravatarPattern.hasMatch(this.value)) {
      throw ArgumentError('Invalid avatar: ${this.value}');
    }
  }

  ProfileAvatar.none() : value = '';

  factory ProfileAvatar.preset(int index) => ProfileAvatar('preset:$index');

  bool get isNone => value.isEmpty;

  /// Номер пресета 1..4 или null.
  int? get presetIndex {
    final match = _presetPattern.firstMatch(value);
    return match == null ? null : int.parse(match.group(1)!);
  }

  bool get isGravatar => _gravatarPattern.hasMatch(value);

  String? get gravatarHash => _gravatarPattern.firstMatch(value)?.group(1);

  /// URL картинки Gravatar; `d=identicon` — заглушка, если для email нет аватарки.
  String? gravatarUrl({int size = 128}) {
    final hash = gravatarHash;
    return hash == null
        ? null
        : 'https://gravatar.com/avatar/$hash?s=$size&d=identicon';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ProfileAvatar && value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
