import 'package:ai_autocomplete/features/autocomplete/data/datasource/autocomplete_remote_datasource.dart';
import 'package:ai_autocomplete/features/autocomplete/domain/entities/autocomplete_entity.dart';
import 'package:ai_autocomplete/features/autocomplete/domain/repositories/autocomplete_repository.dart';

class AutocompleteRepositoryImpl implements AutocompleteRepository {
  final AutocompleteRemoteDatasource datasource;

  AutocompleteRepositoryImpl(this.datasource);

  @override
  Future<AutocompleteEntity> getSuggestion(String text, List<String> history) async {
    final response = await datasource.getSuggestion(text, history);

    return AutocompleteEntity(suggestions: response.suggestions);
  }

  @override
  Stream<String> getSuggestionStream(String text) {
    return datasource.getSuggestionStream(text);
  }

  @override
  Future<String> correctAndComplete(String text) {
    return datasource.correctAndComplete(text);
  }
}
