import '../entities/autocomplete_entity.dart';

abstract class AutocompleteRepository {
  Future<AutocompleteEntity> getSuggestion(String text);
}
