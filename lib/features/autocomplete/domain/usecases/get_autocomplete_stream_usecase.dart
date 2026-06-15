import 'package:ai_autocomplete/features/autocomplete/domain/repositories/autocomplete_repository.dart';

class GetAutocompleteStreamUsecase {
  final AutocompleteRepository repository;

  GetAutocompleteStreamUsecase(this.repository);

  Stream<String> call(String text) {
    return repository.getSuggestionStream(text);
  }
}
