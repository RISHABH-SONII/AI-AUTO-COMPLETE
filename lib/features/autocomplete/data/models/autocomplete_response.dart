class AutocompleteResponse {
  final String suggestion;

  const AutocompleteResponse({required this.suggestion});

  factory AutocompleteResponse.fromJson(Map<String, dynamic> json) {
    return AutocompleteResponse(suggestion: json['suggestion'] ?? '');
  }
}
