import 'package:ai_autocomplete/features/autocomplete/domain/repositories/autocomplete_repository.dart';

class CorrectAndCompleteUsecase {
  final AutocompleteRepository repository;

  CorrectAndCompleteUsecase(this.repository);

  Future<String> call(String text) {
    return repository.correctAndComplete(text);
  }
}
