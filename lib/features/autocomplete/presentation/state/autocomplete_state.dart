class AutocompleteState {
  final String suggestion;
  final bool isLoading;

  const AutocompleteState({this.suggestion = '', this.isLoading = false});

  AutocompleteState copyWith({String? suggestion, bool? isLoading}) {
    return AutocompleteState(
      suggestion: suggestion ?? this.suggestion,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
