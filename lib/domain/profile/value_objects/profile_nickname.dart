class ProfileNickname {
  static const int minLength = 3;
  static const int maxLength = 16;
  static final RegExp _pattern = RegExp(r'^[a-zA-Z0-9_-]+$');

  final String value;

  ProfileNickname(String value) : value = value.trim() {
    final error = validate(this.value);
    if (error != null) {
      throw ArgumentError(error);
    }
  }

  /// Возвращает описание ошибки или null, если ник валиден.
  static String? validate(String raw) {
    final value = raw.trim();

    if (value.length < minLength) {
      return 'Nickname must be at least $minLength characters';
    }

    if (value.length > maxLength) {
      return 'Nickname must be at most $maxLength characters';
    }

    if (!_pattern.hasMatch(value)) {
      return 'Nickname may contain only letters, digits, _ and -';
    }

    return null;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProfileNickname && value == other.value;

  @override
  int get hashCode => value.hashCode;
}
