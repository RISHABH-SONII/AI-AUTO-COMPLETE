import 'dart:ui';
import 'package:ai_autocomplete/features/autocomplete/presentation/providers/autocomplete_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AutocompletePage extends ConsumerStatefulWidget {
  const AutocompletePage({super.key});

  @override
  ConsumerState<AutocompletePage> createState() => _AutocompletePageState();
}

class _AutocompletePageState extends ConsumerState<AutocompletePage> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSuggestionSelected(String suggestionSuffix) {
    _controller.text = suggestionSuffix;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: suggestionSuffix.length),
    );

    // Save the completed sentence in history
    ref.read(autocompleteProvider.notifier).addToHistory(suggestionSuffix);

    // Refresh suggestions
    ref.read(autocompleteProvider.notifier).fetchSuggestion(suggestionSuffix);
  }

  void _useQuickPrompt(String promptText) {
    _controller.text = promptText;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: promptText.length),
    );
    _focusNode.requestFocus();
    ref.read(autocompleteProvider.notifier).fetchSuggestion(promptText);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(autocompleteProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A12), // Deeper rich dark background
      body: Stack(
        children: [
          // Ambient Nebula Glow 1
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x2E6366F1),
              ),
            ),
          ),
          // Ambient Nebula Glow 2
          Positioned(
            bottom: -60,
            left: -60,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x24D946EF),
              ),
            ),
          ),
          // Blur Filter to turn blobs into ambient lighting
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
              child: const SizedBox.shrink(),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Beautiful Custom Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [Color(0xFF818CF8), Color(0xFFF472B6)],
                            ).createShader(bounds),
                            child: const Text(
                              'AI Autocomplete',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Smart predictive writing assistant',
                            style: TextStyle(
                              color: Color(0xFF67678A),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      // Model Tag
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F1F35),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF3B3B5E),
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.greenAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Qwen 0.5B',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),

                  // Glowing Gradient Border TextField Wrapper
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(1.5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: _isFocused
                            ? [const Color(0xFF6366F1), const Color(0xFFD946EF)]
                            : [const Color(0xFF23233B), const Color(0xFF23233B)],
                      ),
                      boxShadow: _isFocused
                          ? [
                              BoxShadow(
                                color: const Color(0x406366F1),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F0F1D),
                        borderRadius: BorderRadius.circular(19),
                      ),
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        cursorColor: const Color(0xFF6366F1),
                        minLines: 1,
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                        onSubmitted: (value) async {
                          if (value.trim().isNotEmpty) {
                            final completedText = await ref
                                .read(autocompleteProvider.notifier)
                                .submitAndComplete(value);
                            if (completedText != null) {
                              _controller.text = completedText;
                              _controller.selection = TextSelection.fromPosition(
                                TextPosition(offset: completedText.length),
                              );
                            }
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'Start writing something...',
                          hintStyle: const TextStyle(color: Color(0xFF535375)),
                          filled: true,
                          fillColor: Colors.transparent,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          prefixIcon: const Icon(
                            Icons.edit_note_rounded,
                            color: Color(0xFF818CF8),
                            size: 28,
                          ),
                          suffixIcon: state.isLoading
                              ? const Padding(
                                  padding: EdgeInsets.all(14.0),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Color(0xFF6366F1),
                                      ),
                                    ),
                                  ),
                                )
                              : _controller.text.isNotEmpty
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.check_circle_outline_rounded,
                                            color: Color(0xFF818CF8),
                                          ),
                                          onPressed: () async {
                                            final value = _controller.text;
                                            if (value.trim().isNotEmpty) {
                                              final completedText = await ref
                                                  .read(autocompleteProvider.notifier)
                                                  .submitAndComplete(value);
                                              if (completedText != null) {
                                                _controller.text = completedText;
                                                _controller.selection = TextSelection.fromPosition(
                                                  TextPosition(offset: completedText.length),
                                                );
                                              }
                                            }
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.clear_rounded,
                                            color: Color(0xFF535375),
                                          ),
                                          onPressed: () {
                                            _controller.clear();
                                            ref
                                                .read(autocompleteProvider.notifier)
                                                .fetchSuggestion('');
                                          },
                                        ),
                                      ],
                                    )
                                  : null,
                          border: InputBorder.none,
                        ),
                        onChanged: (value) {
                          ref
                              .read(autocompleteProvider.notifier)
                              .fetchSuggestion(value);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Suggestions or Quick Starter Prompts
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _controller.text.isEmpty
                          ? _buildQuickPromptsSection(state.history)
                          : _buildSuggestionsSection(state.suggestions),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickPromptsSection(List<String> history) {
    return Column(
      key: const ValueKey('quick_prompts'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Icon(
              Icons.bolt_rounded,
              color: Color(0xFFFBBF24),
              size: 20,
            ),
            SizedBox(width: 8),
            Text(
              'Quick Starters',
              style: TextStyle(
                color: Color(0xFF9E9EBF),
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            itemCount: history.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final promptText = history[index];
              return InkWell(
                onTap: () => _useQuickPrompt(promptText),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x99131326),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF23233E),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.subdirectory_arrow_right_rounded,
                        color: Color(0xFF818CF8),
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          promptText,
                          style: const TextStyle(
                            color: Color(0xFFCCCCCC),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_right_rounded,
                        color: Color(0xFF4C4C6D),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSuggestionsSection(List<String> suggestions) {
    if (suggestions.isEmpty) {
      return Center(
        key: const ValueKey('no_suggestions'),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF2E2E4A)),
              ),
              child: const Icon(
                Icons.hourglass_empty_rounded,
                color: Color(0xFF818CF8),
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Waiting for completion ideas...',
              style: TextStyle(
                color: Color(0xFF67678A),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      key: const ValueKey('has_suggestions'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFFFBBF24),
                  size: 18,
                ),
                SizedBox(width: 8),
                Text(
                  'AI Suggestions',
                  style: TextStyle(
                    color: Color(0xFF818CF8),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const Text(
              'Tap to insert',
              style: TextStyle(
                color: Color(0xFF4E4E6A),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            itemCount: suggestions.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final suggestion = suggestions[index];
              return InkWell(
                onTap: () => _onSuggestionSelected(suggestion),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xB317172C),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF252542),
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF282845),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.insights_rounded,
                          color: Color(0xFFFBBF24),
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          suggestion,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Color(0xFF4E4E6A),
                        size: 14,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
