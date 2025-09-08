extension StringExtension on String {
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  String get capitalizeWords {
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  String truncate(int maxLength, {String suffix = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}$suffix';
  }

  bool get isEmail {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(this);
  }

  bool get isPhoneNumber {
    return RegExp(r'^\+?[\d\s\-\(\)]+$').hasMatch(this);
  }

  String get removeWhitespace => replaceAll(RegExp(r'\s+'), '');

  String get camelCase {
    return split(' ')
        .asMap()
        .entries
        .map((entry) => entry.key == 0 
            ? entry.value.toLowerCase() 
            : entry.value.capitalize)
        .join('');
  }

  String get kebabCase => toLowerCase().replaceAll(' ', '-');

  String get snakeCase => toLowerCase().replaceAll(' ', '_');
}
