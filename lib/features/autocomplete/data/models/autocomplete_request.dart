class AutocompleteRequest {
  final String text;

  const AutocompleteRequest({required this.text});

  Map<String, dynamic> toJson() {
    return {"text": text};
  }
}
