import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/quote.dart';

class QuoteProvider with ChangeNotifier {
  Quote? _quote;
  bool _isLoading = false;
  bool _hasError = false;

  Quote? get quote => _quote;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  // A built-in list of quotes for offline fallback
  static final List<Quote> _fallbackQuotes = [
    const Quote(
      text: "The secret of getting ahead is getting started.",
      author: "Mark Twain",
    ),
    const Quote(
      text: "The best way to predict the future is to create it.",
      author: "Peter Drucker",
    ),
    const Quote(
      text: "Don't watch the clock; do what it does. Keep going.",
      author: "Sam Levenson",
    ),
  ];

  QuoteProvider() {
    fetchQuote();
  }

  Future<void> fetchQuote() async {
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    try {
      // 1. Fetch the motivational quote
      final quoteResponse = await http.get(
        Uri.parse('https://zenquotes.io/api/random'),
      );

      if (quoteResponse.statusCode == 200) {
        final quoteData = jsonDecode(quoteResponse.body)[0];
        _quote = Quote(
          text: quoteData['q'] ?? 'No quote found',
          author: quoteData['a'] ?? 'Unknown',
        );
      } else {
        throw Exception('Failed to load quote');
      }
    } catch (e) {
      _hasError = true;
      // If fetching fails, pick a random fallback quote
      _quote = _fallbackQuotes[Random().nextInt(_fallbackQuotes.length)];
    }

    _isLoading = false;
    notifyListeners();
  }
}
