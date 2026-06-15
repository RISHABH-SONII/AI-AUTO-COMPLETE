class AutocompleteState {
  final List<String> suggestions;
  final List<String> history;
  final bool isLoading;

  const AutocompleteState({
    this.suggestions = const [],
    this.history = const [],
    this.isLoading = false,
  });

  AutocompleteState copyWith({
    List<String>? suggestions,
    List<String>? history,
    bool? isLoading,
  }) {
    return AutocompleteState(
      suggestions: suggestions ?? this.suggestions,
      history: history ?? this.history,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
