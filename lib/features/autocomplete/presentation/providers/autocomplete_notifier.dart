import 'package:ai_autocomplete/features/autocomplete/domain/usecases/get_autocomplete_usecase.dart';
import 'package:ai_autocomplete/features/autocomplete/presentation/state/autocomplete_state.dart';
import 'package:riverpod/legacy.dart';

class AutocompleteNotifier extends StateNotifier<AutocompleteState> {
  final GetAutocompleteUsecase usecase;

  AutocompleteNotifier(this.usecase) : super(const AutocompleteState());

  Future<void> fetchSuggestion(String text) async {
    state = state.copyWith(isLoading: true);

    final result = await usecase(text);

    state = state.copyWith(suggestion: result.suggestion, isLoading: false);
  }
}
