import 'package:dio/dio.dart';
import 'package:ai_autocomplete/features/autocomplete/data/models/autocomplete_response.dart';

abstract class AutocompleteRemoteDatasource {
  Future<AutocompleteResponse> getSuggestion(String text);
}

class AutocompleteRemoteDatasourceImpl implements AutocompleteRemoteDatasource {
  final Dio dio;

  AutocompleteRemoteDatasourceImpl(this.dio);

  @override
  Future<AutocompleteResponse> getSuggestion(String text) async {
    final response = await dio.post('/autocomplete', data: {'text': text});
    return AutocompleteResponse.fromJson(response.data as Map<String, dynamic>);
  }
}
