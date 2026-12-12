import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/custom_word_pack.dart';
import '../../../shared/widgets/animated_gradient_button.dart';

/// Modal bottom sheet to create or edit a custom word pack.
class CustomPackSheet extends StatefulWidget {
  const CustomPackSheet({super.key, required this.palette, this.existingPack});

  final AppPalette palette;
  final CustomWordPack? existingPack;

  static Future<({String name, List<String> words})?> show(
    BuildContext context, {
    required AppPalette palette,
    CustomWordPack? existingPack,
  }) {
    return showModalBottomSheet<({String name, List<String> words})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      builder: (BuildContext ctx) =>
          CustomPackSheet(palette: palette, existingPack: existingPack),
    );
  }

  @override
  State<CustomPackSheet> createState() => _CustomPackSheetState();
}

class _CustomPackSheetState extends State<CustomPackSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _wordsController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingPack?.name ?? '',
    );
    _wordsController = TextEditingController(
      text: widget.existingPack?.words.join(', ') ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _wordsController.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _nameController.text.trim();
    final List<String> words = _wordsController.text
        .split(RegExp(r'[,\n]+'))
        .map((String w) => w.trim())
        .where((String w) => w.isNotEmpty)
        .toSet()
        .toList();

    if (name.isEmpty) {
      setState(() => _error = 'Please enter a pack name.');
      return;
    }
    if (words.length < 3) {
      setState(
        () => _error = 'Add at least 3 distinct words separated by commas.',
      );
      return;
    }
    Navigator.of(context).pop((name: name, words: words));
  }

  @override
  Widget build(BuildContext context) {
    final EdgeInsets viewInsets = MediaQuery.viewInsetsOf(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, 18, 22, 24 + viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  // Icon(LucideIcons.sparkles, color: widget.palette.secondary),
                  // const SizedBox(width: 10),
                  Text(
                    widget.existingPack == null
                        ? 'Create Custom Word Pack'
                        : 'Edit Word Pack',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Pack Name',
                  hintText: 'e.g. Inside Jokes or Office Life',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _wordsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Secret Words (comma or newline separated)',
                  hintText: 'Espresso, Rooftop, Karaoke, Midnight...',
                ),
              ),
              if (_error != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: widget.palette.imposterRed,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              AnimatedGradientButton(
                label: 'SAVE PACK',
                icon: LucideIcons.check,
                palette: widget.palette,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
