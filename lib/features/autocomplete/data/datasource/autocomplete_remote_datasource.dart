import 'dart:convert';

import 'package:ai_autocomplete/features/autocomplete/data/models/autocomplete_response.dart';
import 'package:dio/dio.dart';

abstract class AutocompleteRemoteDatasource {
  Future<AutocompleteResponse> getSuggestion(String text, List<String> history);
  Stream<String> getSuggestionStream(String text);
  Future<String> correctAndComplete(String text);
}

class AutocompleteRemoteDatasourceImpl implements AutocompleteRemoteDatasource {
  final Dio dio;

  AutocompleteRemoteDatasourceImpl(this.dio);

  @override
  Future<AutocompleteResponse> getSuggestion(String text, List<String> history) async {
    final response = await dio.post(
      '/autocomplete',
      data: {'text': text, "context": history.take(5).toList()},
    );
    return AutocompleteResponse.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Stream<String> getSuggestionStream(String text) async* {
    final response = await dio.post(
      '/autocomplete/stream',
      data: {'text': text},
      options: Options(responseType: ResponseType.stream),
    );

    final responseBody = response.data as ResponseBody;
    yield* responseBody.stream.cast<List<int>>().transform(utf8.decoder);
  }

  @override
  Future<String> correctAndComplete(String text) async {
    final response = await dio.post(
      '/autocomplete/correct-and-complete',
      data: {'text': text},
    );
    return (response.data as Map<String, dynamic>)['text'] as String;
  }
}
