class AutocompleteResponse {
  final List<String> suggestions;

  const AutocompleteResponse({required this.suggestions});

  factory AutocompleteResponse.fromJson(Map<String, dynamic> json) {
    final list = json['suggestions'] as List<dynamic>?;
    final suggestionsList = list?.map((e) => e.toString()).toList() ?? [];
    return AutocompleteResponse(suggestions: suggestionsList);
  }
}
