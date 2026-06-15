import '../entities/autocomplete_entity.dart';

abstract class AutocompleteRepository {
  Future<AutocompleteEntity> getSuggestion(String text, List<String> history);
  Stream<String> getSuggestionStream(String text);
  Future<String> correctAndComplete(String text);
}
