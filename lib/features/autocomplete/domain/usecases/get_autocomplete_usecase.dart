import 'package:ai_autocomplete/features/autocomplete/domain/entities/autocomplete_entity.dart';
import 'package:ai_autocomplete/features/autocomplete/domain/repositories/autocomplete_repository.dart';

class GetAutocompleteUsecase {
  final AutocompleteRepository repository;

  GetAutocompleteUsecase(this.repository);

  Future<AutocompleteEntity> call(String text, List<String> history) {
    return repository.getSuggestion(text, history);
  }
}
