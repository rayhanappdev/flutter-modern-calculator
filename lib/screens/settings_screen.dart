import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/calculator_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';

/// Settings tab: theme, haptics, decimal places, scientific pad
/// default and the about section.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _SectionTitle('Appearance'),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Theme',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Light, dark, or follow your device.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.phone_android_outlined),
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (selection) =>
                        settings.setThemeMode(selection.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionTitle('Calculator'),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.vibration),
                  title: const Text('Haptic feedback'),
                  subtitle: const Text('Vibrate lightly on key presses'),
                  value: settings.hapticsEnabled,
                  onChanged: settings.setHapticsEnabled,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: const Icon(Icons.science_outlined),
                  title: const Text('Scientific pad by default'),
                  subtitle: const Text('Open with scientific keys expanded'),
                  value: settings.settings.scientificByDefault,
                  onChanged: (value) {
                    settings.setScientificByDefault(value);
                    context.read<CalculatorProvider>().setScientific(value);
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.pin_outlined),
                  title: const Text('Decimal places'),
                  subtitle: const Text('Maximum digits after the point'),
                  trailing: DropdownButton<int>(
                    value: settings.decimalPlaces,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final places in AppConstants.decimalPlaceOptions)
                        DropdownMenuItem(value: places, child: Text('$places')),
                    ],
                    onChanged: (places) {
                      if (places != null) settings.setDecimalPlaces(places);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionTitle('About'),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(
                      Icons.calculate_outlined,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  title: const Text(
                    '${AppConstants.appName} — ${AppConstants.appTagline}',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Version ${AppConstants.version}'),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                const ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('Developed by'),
                  subtitle: Text(AppConstants.author),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('What it does'),
                  subtitle: Text(
                    'Standard + scientific calculator with memory keys, '
                    'saved history and a unit converter. Works fully '
                    'offline — history and settings stay on your device.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
