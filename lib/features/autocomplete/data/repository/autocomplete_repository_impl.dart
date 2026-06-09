import 'package:ai_autocomplete/features/autocomplete/data/datasource/autocomplete_remote_datasource.dart';
import 'package:ai_autocomplete/features/autocomplete/domain/entities/autocomplete_entity.dart';
import 'package:ai_autocomplete/features/autocomplete/domain/repositories/autocomplete_repository.dart';

class AutocompleteRepositoryImpl implements AutocompleteRepository {
  final AutocompleteRemoteDatasource datasource;

  AutocompleteRepositoryImpl(this.datasource);

  @override
  Future<AutocompleteEntity> getSuggestion(String text) async {
    final response = await datasource.getSuggestion(text);

    return AutocompleteEntity(suggestion: response.suggestion);
  }
}
