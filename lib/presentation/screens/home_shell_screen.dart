import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_language.dart';
import '../../domain/models/patient_account.dart';
import '../../services/platform/android_native_bridge.dart';
import '../../services/recommendation/pain_exercise_recommender.dart';
import '../../services/storage/local_account_store.dart';
import 'exercise_demo_screen.dart';
import 'pain_input_screen.dart';
import 'profile_history_screen.dart';

/// Main authenticated application shell hosting Pain Input, Exercise Library,
/// and Profile & History tabs.
class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({
    super.key,
    required this.store,
    required this.account,
    required this.onAccountUpdated,
    required this.onLoggedOut,
    this.bridge = const AndroidNativeBridge(),
  });

  final LocalAccountStore store;
  final PatientAccount account;
  final ValueChanged<PatientAccount> onAccountUpdated;
  final VoidCallback onLoggedOut;
  final AndroidNativeBridge bridge;

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final lang = widget.account.preferredLanguage == AppLanguage.urdu
        ? AppLanguage.urdu
        : AppLanguage.english;
    final isUrdu = lang == AppLanguage.urdu;

    final pages = <Widget>[
      PainInputScreen(
        store: widget.store,
        account: widget.account,
        onAccountUpdated: widget.onAccountUpdated,
        bridge: widget.bridge,
      ),
      _ExerciseLibraryTab(
        language: lang,
        store: widget.store,
        account: widget.account,
        onAccountUpdated: widget.onAccountUpdated,
        bridge: widget.bridge,
      ),
      ProfileHistoryScreen(
        store: widget.store,
        account: widget.account,
        onAccountUpdated: widget.onAccountUpdated,
        onLoggedOut: widget.onLoggedOut,
        bridge: widget.bridge,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isUrdu ? 'فزیو تھراپی اسسٹنٹ' : 'AI Physiotherapy Assistant',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 12),
            child: Center(
              child: Chip(
                visualDensity: VisualDensity.compact,
                label: Text(lang.displayName),
              ),
            ),
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.healing_outlined),
            selectedIcon: const Icon(Icons.healing),
            label: isUrdu ? 'درد کی تشخیص' : 'Pain Input',
          ),
          NavigationDestination(
            icon: const Icon(Icons.accessibility_new_outlined),
            selectedIcon: const Icon(Icons.accessibility_new),
            label: isUrdu ? 'ورزشیں' : 'Exercises',
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: isUrdu ? 'پروفائل و ہسٹری' : 'Profile',
          ),
        ],
      ),
    );
  }
}

class _ExerciseLibraryTab extends StatelessWidget {
  const _ExerciseLibraryTab({
    required this.language,
    required this.store,
    required this.account,
    required this.onAccountUpdated,
    required this.bridge,
  });

  final AppLanguage language;
  final LocalAccountStore store;
  final PatientAccount account;
  final ValueChanged<PatientAccount> onAccountUpdated;
  final AndroidNativeBridge bridge;

  @override
  Widget build(BuildContext context) {
    final isUrdu = language == AppLanguage.urdu;
    final scheme = Theme.of(context).colorScheme;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: PainExerciseRecommender.catalog.length,
      itemBuilder: (context, index) {
        final ex = PainExerciseRecommender.catalog[index];
        final done = account.isCompletedToday(ex.id);
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: CircleAvatar(
              backgroundColor:
                  done ? Colors.green.shade100 : scheme.primaryContainer,
              child: Icon(
                done ? Icons.check_circle : Icons.play_arrow_rounded,
                color: done ? Colors.green.shade800 : scheme.onPrimaryContainer,
              ),
            ),
            title: Text(
              ex.name(language),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(ex.targetArea(language)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        ex.targetSeverityTier.label(language),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    if (done)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        backgroundColor: Colors.green.shade100,
                        label: Text(
                          isUrdu ? 'آج مکمل' : 'Completed',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  ex.repsGuidance(language),
                  style: TextStyle(color: scheme.primary, fontSize: 12),
                ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ExerciseDemoScreen(
                    exercise: ex,
                    initialLanguage: language,
                    store: store,
                    account: account,
                    onAccountUpdated: onAccountUpdated,
                    bridge: bridge,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
