import 'package:ai_autocomplete/features/autocomplete/presentation/providers/autocomplete_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AutocompletePage extends ConsumerWidget {
  const AutocompletePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(autocompleteProvider);

    return Scaffold(
      body: Column(
        children: [
          TextField(
            onChanged: (value) {
              ref.read(autocompleteProvider.notifier).fetchSuggestion(value);
            },
          ),

          Text(state.suggestion),
        ],
      ),
    );
  }
}
