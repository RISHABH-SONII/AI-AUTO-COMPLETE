import 'package:ai_autocomplete/core/network/dio_provider.dart';
import 'package:ai_autocomplete/features/autocomplete/data/datasource/autocomplete_remote_datasource.dart';
import 'package:ai_autocomplete/features/autocomplete/data/repository/autocomplete_repository_impl.dart';
import 'package:ai_autocomplete/features/autocomplete/domain/usecases/get_autocomplete_usecase.dart';
import 'package:ai_autocomplete/features/autocomplete/domain/usecases/correct_and_complete_usecase.dart';
import 'package:ai_autocomplete/features/autocomplete/presentation/providers/autocomplete_notifier.dart';
import 'package:ai_autocomplete/features/autocomplete/presentation/state/autocomplete_state.dart';
import 'package:flutter_riverpod/legacy.dart';

final autocompleteProvider =
    StateNotifierProvider<AutocompleteNotifier, AutocompleteState>((ref) {
      final dio = ref.watch(dioProvider);

      final datasource = AutocompleteRemoteDatasourceImpl(dio);

      final repository = AutocompleteRepositoryImpl(datasource);

      final getUsecase = GetAutocompleteUsecase(repository);
      final correctUsecase = CorrectAndCompleteUsecase(repository);

      return AutocompleteNotifier(
        getAutocompleteUsecase: getUsecase,
        correctAndCompleteUsecase: correctUsecase,
      );
    });
