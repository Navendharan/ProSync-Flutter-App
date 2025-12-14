import 'package:flutter/foundation.dart';

@immutable
class Quote {
  final String text;
  final String author;

  const Quote({required this.text, required this.author});
}
