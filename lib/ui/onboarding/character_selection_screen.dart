import 'package:material_ui/material_ui.dart';

/// First-run character preset selection.
///
/// The selected preset is persisted as a stable identifier; visual character
/// assets are intentionally not required by this onboarding step.
class CharacterSelectionScreen extends StatefulWidget {
  const CharacterSelectionScreen({
    required this.initialAppearance,
    required this.onComplete,
    super.key,
  });

  final Map<String, Object?> initialAppearance;
  final ValueChanged<Map<String, Object?>> onComplete;

  @override
  State<CharacterSelectionScreen> createState() =>
      _CharacterSelectionScreenState();
}

class _CharacterSelectionScreenState extends State<CharacterSelectionScreen> {
  static const _presets = <_CharacterPreset>[
    _CharacterPreset(
      id: 'plant_lover',
      icon: Icons.eco_outlined,
      germanName: 'Pflanzenfreund',
      englishName: 'Plant enthusiast',
      germanDescription: 'Neugierig, geduldig und nah an der Natur.',
      englishDescription: 'Curious, patient and close to nature.',
    ),
    _CharacterPreset(
      id: 'technician',
      icon: Icons.handyman_outlined,
      germanName: 'Technik-Fan',
      englishName: 'Tech enthusiast',
      germanDescription: 'Interessiert an Geräten, Messwerten und Präzision.',
      englishDescription:
          'Interested in equipment, measurements and precision.',
    ),
    _CharacterPreset(
      id: 'urban_grower',
      icon: Icons.person_outline,
      germanName: 'Urban Gardener',
      englishName: 'Urban gardener',
      germanDescription: 'Findet auch auf kleinem Raum kreative Lösungen.',
      englishDescription: 'Finds creative solutions even in small spaces.',
    ),
  ];

  late String? _selectedId;

  @override
  void initState() {
    super.initState();
    final savedId = widget.initialAppearance['characterId'];
    _selectedId =
        savedId is String && _presets.any((preset) => preset.id == savedId)
        ? savedId
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final isEnglish = Localizations.localeOf(context).languageCode == 'en';
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.face_retouching_natural_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isEnglish
                        ? 'Choose your character'
                        : 'Wähle deinen Charakter',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isEnglish
                        ? 'Choose a starting profile for your academy journey.'
                        : 'Wähle ein Startprofil für deinen Weg durch die Academy.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  for (final preset in _presets)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: ListTile(
                          key: Key('character-preset-${preset.id}'),
                          selected: _selectedId == preset.id,
                          leading: Icon(
                            preset.icon,
                            size: 32,
                            color: _selectedId == preset.id
                                ? Theme.of(context).colorScheme.primary
                                : null,
                          ),
                          title: Text(
                            isEnglish ? preset.englishName : preset.germanName,
                          ),
                          subtitle: Text(
                            isEnglish
                                ? preset.englishDescription
                                : preset.germanDescription,
                          ),
                          trailing: _selectedId == preset.id
                              ? const Icon(Icons.check_circle)
                              : const Icon(Icons.circle_outlined),
                          onTap: () => setState(() => _selectedId = preset.id),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const Key('character-selection-continue'),
                    onPressed: _selectedId == null
                        ? null
                        : () => widget.onComplete({
                            ...widget.initialAppearance,
                            'characterId': _selectedId!,
                          }),
                    child: Text(isEnglish ? 'Continue' : 'Weiter'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CharacterPreset {
  const _CharacterPreset({
    required this.id,
    required this.icon,
    required this.germanName,
    required this.englishName,
    required this.germanDescription,
    required this.englishDescription,
  });

  final String id;
  final IconData icon;
  final String germanName;
  final String englishName;
  final String germanDescription;
  final String englishDescription;
}
