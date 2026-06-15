import 'dart:async';

import 'package:ai_autocomplete/features/autocomplete/domain/usecases/correct_and_complete_usecase.dart';
import 'package:ai_autocomplete/features/autocomplete/domain/usecases/get_autocomplete_usecase.dart';
import 'package:ai_autocomplete/features/autocomplete/presentation/state/autocomplete_state.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AutocompleteNotifier extends StateNotifier<AutocompleteState> {
  final GetAutocompleteUsecase getAutocompleteUsecase;
  final CorrectAndCompleteUsecase correctAndCompleteUsecase;
  Timer? _debounceTimer;

  // Cache of the raw suggestion suffixes (e.g., "sports", "optimal solution")
  List<String> _cachedSuffixes = const [];

  // Request ID for race condition protection
  int _currentRequestId = 0;

  AutocompleteNotifier({
    required this.getAutocompleteUsecase,
    required this.correctAndCompleteUsecase,
  }) : super(const AutocompleteState()) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      final saved = prefs.getStringList('completed_sentences_history');
      if (saved != null && saved.isNotEmpty) {
        state = state.copyWith(history: saved);
      } else {
        final defaultQuickStarters = [
          'The best way to start the day is',
          'Artificial intelligence will shape the',
          'Can you please send me the latest',
          'We are pleased to inform you that',
        ];
        state = state.copyWith(history: defaultQuickStarters);
      }
    } catch (e) {
      debugPrint('Error loading history: $e');
    }
  }

  Future<void> addToHistory(String sentence) async {
    final cleanSentence = sentence.trim();
    if (cleanSentence.isEmpty) return;

    final currentHistory = List<String>.from(state.history);

    // Remove if already exists to move it to the top
    currentHistory.removeWhere(
      (item) => item.toLowerCase() == cleanSentence.toLowerCase(),
    );

    // Insert at the top
    currentHistory.insert(0, cleanSentence);

    // Keep max 20 items
    if (currentHistory.length > 20) {
      currentHistory.removeRange(20, currentHistory.length);
    }

    state = state.copyWith(history: currentHistory);

    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      await prefs.setStringList('completed_sentences_history', currentHistory);
      if (!mounted) return;
    } catch (e) {
      debugPrint('Error saving history: $e');
    }
  }

  Future<String?> submitAndComplete(String text) async {
    if (text.trim().isEmpty) return null;

    state = state.copyWith(isLoading: true);
    try {
      final completed = await correctAndCompleteUsecase(text);
      if (!mounted) return null;
      if (completed.trim().isNotEmpty) {
        await addToHistory(completed);
        if (!mounted) return null;
        state = state.copyWith(isLoading: false, suggestions: const []);
        return completed;
      }
    } catch (e) {
      debugPrint('Error completing sentence: $e');
    }
    if (!mounted) return null;
    state = state.copyWith(isLoading: false);
    return null;
  }

  bool _wordMatches(String w1, String w2) {
    final clean1 = w1.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
    final clean2 = w2.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
    if (clean1.isEmpty || clean2.isEmpty) return false;
    if (clean1 == clean2) return true;
    if (clean1.startsWith(clean2) || clean2.startsWith(clean1)) return true;

    // Prefix typo matching (e.g. "aniver" vs "anniversary")
    final minLen = clean1.length < clean2.length ? clean1.length : clean2.length;
    if (minLen >= 2) {
      final prefix1 = clean1.substring(0, 2);
      final prefix2 = clean2.substring(0, 2);
      if (prefix1 == prefix2) {
        // Compare clean1 with clean2 truncated to clean1's length
        if (clean2.length > clean1.length) {
          final truncatedClean2 = clean2.substring(0, clean1.length);
          if (_getSimilarity(clean1, truncatedClean2) >= 0.5) {
            return true;
          }
        } else {
          final truncatedClean1 = clean1.substring(0, clean2.length);
          if (_getSimilarity(truncatedClean1, clean2) >= 0.5) {
            return true;
          }
        }
      }
    }

    if (clean1.length >= 4 && clean2.length >= 4) {
      final similarity = _getSimilarity(clean1, clean2);
      if (similarity >= 0.7) return true;
    }
    return false;
  }

  double _getSimilarity(String s1, String s2) {
    int editDistance(String a, String b) {
      List<int> costs = List<int>.filled(b.length + 1, 0);
      for (int j = 0; j <= b.length; j++) {
        costs[j] = j;
      }
      for (int i = 1; i <= a.length; i++) {
        costs[0] = i;
        int nw = i - 1;
        for (int j = 1; j <= b.length; j++) {
          int cj = costs[j];
          int cost = (a[i - 1] == b[j - 1]) ? 0 : 1;
          costs[j] = [
            costs[j] + 1,
            costs[j - 1] + 1,
            nw + cost
          ].reduce((curr, next) => curr < next ? curr : next);
          nw = cj;
        }
      }
      return costs[b.length];
    }
    final dist = editDistance(s1, s2);
    final maxLen = s1.length > s2.length ? s1.length : s2.length;
    if (maxLen == 0) return 1.0;
    return 1.0 - (dist / maxLen);
  }

  String? _smartMerge(String text, String suffix) {
    final trimmedText = text.trimRight();
    final trimmedSuffix = suffix.trim();
    if (trimmedSuffix.isEmpty) return text;
    if (trimmedText.isEmpty) return trimmedSuffix;

    final textWords = trimmedText.split(RegExp(r'\s+'));
    final suffixWords = trimmedSuffix.split(RegExp(r'\s+'));

    // Pre-validation: Check for invalid partial overlaps
    for (int j = 0; j < textWords.length - 1; j++) {
      if (_wordMatches(textWords[j], suffixWords[0])) {
        final expectedOverlap = textWords.length - j;
        if (j == 0 || expectedOverlap <= 3) {
          if (suffixWords.length < expectedOverlap) {
            return null;
          }
          bool isMatch = true;
          for (int i = 0; i < expectedOverlap; i++) {
            if (!_wordMatches(textWords[j + i], suffixWords[i])) {
              isMatch = false;
              break;
            }
          }
          if (!isMatch) {
            return null;
          }
        }
      }
    }

    // 1. Date overlap check (e.g. "13 june" and "June 13, 2026")
    if (textWords.length >= 2 && suffixWords.length >= 2) {
      final tLast = textWords[textWords.length - 1]
          .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')
          .toLowerCase();
      final tPrev = textWords[textWords.length - 2]
          .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')
          .toLowerCase();
      final sFirst = suffixWords[0].replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
      final sSecond = suffixWords[1]
          .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')
          .toLowerCase();

      if ((tPrev == sFirst && tLast == sSecond) ||
          (tPrev == sSecond && tLast == sFirst)) {
        final tPrevIdx = text.toLowerCase().lastIndexOf(tPrev);
        if (tPrevIdx != -1) {
          return text.substring(0, tPrevIdx) + trimmedSuffix;
        }
      }
    }

    // 2. General word-level overlap check (with spelling/prefix tolerance)
    int overlapCount = 0;
    final maxPossibleOverlap = textWords.length < suffixWords.length 
        ? textWords.length 
        : suffixWords.length;

    for (int k = maxPossibleOverlap; k > 0; k--) {
      bool isMatch = true;
      for (int i = 0; i < k; i++) {
        final textWord = textWords[textWords.length - k + i];
        final suffixWord = suffixWords[i];
        if (!_wordMatches(textWord, suffixWord)) {
          isMatch = false;
          break;
        }
      }
      if (isMatch) {
        overlapCount = k;
        break;
      }
    }

    // If the user is currently mid-word, we MUST complete the word.
    // A suggestion with 0 overlap is invalid.
    if (!text.endsWith(' ') && overlapCount == 0) {
      return null;
    }

    if (overlapCount > 0) {
      final nonOverlappingText = textWords.sublist(0, textWords.length - overlapCount).join(' ');
      if (nonOverlappingText.isEmpty) {
        return trimmedSuffix;
      }
      return '$nonOverlappingText $trimmedSuffix';
    }

    // 3. Fallback
    if (text.endsWith(' ')) {
      return text + trimmedSuffix;
    } else {
      return '$text $trimmedSuffix';
    }
  }

  /// Exposes the merge logic publicly so the view can construct the final sentence upon selection.
  String getMergedText(String currentText, String suffix) {
    return _smartMerge(currentText, suffix) ?? '$currentText ${suffix.trim()}';
  }

  Future<void> fetchSuggestion(String text) async {
    _debounceTimer?.cancel();

    if (text.trim().isEmpty) {
      _cachedSuffixes = const [];
      state = state.copyWith(suggestions: const [], isLoading: false);
      return;
    }

    _currentRequestId++;
    final requestId = _currentRequestId;

    // --- INSTANT MATCHING STEP (0ms delay) ---
    // Check if we have cached suffixes that match the last word of input.
    final List<String> instantMatches = [];
    final textWords = text.trim().split(RegExp(r'\s+'));
    if (textWords.isNotEmpty) {
      final lastWord = textWords.last.toLowerCase();
      for (final suffix in _cachedSuffixes) {
        final trimmedSuffix = suffix.trim();
        final lowerSuffix = trimmedSuffix.toLowerCase();

        // Do not show exact same word as suggestion.
        if (lowerSuffix == lastWord) continue;

        if (lowerSuffix.startsWith(lastWord) && lowerSuffix.length > lastWord.length) {
          final merged = _smartMerge(text, suffix);
          if (merged != null) {
            final normMerged = merged.trim().toLowerCase();
            final normText = text.trim().toLowerCase();
            if (normMerged != normText && normMerged.length > normText.length) {
              instantMatches.add(merged);
            }
          }
        }
      }
    }

    // Update the UI state instantly with local cache hits
    if (instantMatches.isNotEmpty) {
      final uniqueInstant = instantMatches.toSet().toList();
      state = state.copyWith(
        suggestions: uniqueInstant.take(3).toList(),
        isLoading: false,
      );
    } else {
      state = state.copyWith(isLoading: true);
    }

    // --- DEBOUNCED BACKEND REFRESH (150ms) ---
    _debounceTimer = Timer(const Duration(milliseconds: 150), () async {
      if (requestId != _currentRequestId) return;
      try {
        final result = await getAutocompleteUsecase(text, state.history);
        if (!mounted) return;
        if (requestId != _currentRequestId) return;

        _cachedSuffixes = result.suggestions;

        // Map suffixes to full merged sentences for the UI
        final fullSuggestions = result.suggestions
            .map((suffix) => _smartMerge(text, suffix))
            .whereType<String>()
            .where((full) {
              final normFull = full.trim().toLowerCase();
              final normText = text.trim().toLowerCase();
              return normFull != normText && normFull.length > normText.length;
            })
            .toList();

        final uniqueSuggestions = fullSuggestions.toSet().toList();
        final limitedSuggestions = uniqueSuggestions.take(3).toList();

        if (requestId != _currentRequestId) return;
        state = state.copyWith(suggestions: limitedSuggestions, isLoading: false);
      } catch (e, stackTrace) {
        debugPrint('Error fetching suggestions: $e\n$stackTrace');
        if (!mounted) return;
        if (requestId != _currentRequestId) return;
        state = state.copyWith(suggestions: const [], isLoading: false);
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
