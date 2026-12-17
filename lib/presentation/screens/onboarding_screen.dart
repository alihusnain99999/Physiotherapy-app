import 'package:material_ui/material_ui.dart';

import '../../core/constants/srds_defaults.dart';
import '../../core/localization/app_language.dart';
import '../../domain/models/patient_account.dart';
import '../../services/storage/local_account_store.dart';

/// Onboarding data collection that automatically creates & stores the patient
/// profile (Features #2 & #3).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.store,
    required this.account,
    required this.onProfileCreated,
  });

  final LocalAccountStore store;
  final PatientAccount account;
  final ValueChanged<PatientAccount> onProfileCreated;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();

  String _gender = 'Male';
  AppLanguage _preferredLanguage = AppLanguage.english;
  bool _facialConsent = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.account.fullName ?? '';
    if (widget.account.age != null) {
      _ageController.text = '${widget.account.age}';
    }
    if (widget.account.weightKg != null) {
      _weightController.text = widget.account.weightKg!.toStringAsFixed(1);
    }
    _gender = widget.account.gender ?? 'Male';
    _preferredLanguage = widget.account.preferredLanguage;
    _facialConsent = widget.account.facialConsentGranted;
    _notesController.text = widget.account.medicalNotes ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final parsedWeight = double.tryParse(_weightController.text.trim());
    final updated = await widget.store.savePatientProfile(
      fullName: _nameController.text,
      age: int.parse(_ageController.text.trim()),
      weightKg: parsedWeight,
      gender: _gender,
      preferredLanguage: _preferredLanguage,
      medicalNotes: _notesController.text,
      facialConsentGranted: _facialConsent,
    );

    if (!mounted) return;
    setState(() => _saving = false);
    widget.onProfileCreated(updated);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Onboarding'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Tell us about yourself',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Your personal patient profile will be created automatically and '
              'used to store your pain reports and recommended exercises.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Full Name *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? 'Enter your full name' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Age (years) *',
                prefixIcon: Icon(Icons.cake_outlined),
              ),
              validator: (v) {
                final age = int.tryParse(v?.trim() ?? '');
                if (age == null || age < 5 || age > 120) {
                  return 'Enter a valid age (5–120)';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Weight (kg, Optional)',
                prefixIcon: Icon(Icons.monitor_weight_outlined),
              ),
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.isEmpty) return null;
                final wt = double.tryParse(text);
                if (wt == null || wt < 15 || wt > 300) {
                  return 'Enter a valid weight in kg (15–300)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Gender *',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Male', label: Text('Male')),
                ButtonSegment(value: 'Female', label: Text('Female')),
                ButtonSegment(value: 'Other', label: Text('Other')),
              ],
              selected: {_gender},
              onSelectionChanged: (sel) => setState(() => _gender = sel.first),
            ),
            const SizedBox(height: 18),
            Text(
              'Preferred Language (Voice & Guidance)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            SegmentedButton<AppLanguage>(
              segments: const [
                ButtonSegment(
                  value: AppLanguage.english,
                  label: Text('English'),
                ),
                ButtonSegment(
                  value: AppLanguage.urdu,
                  label: Text('اردو (Urdu)'),
                ),
              ],
              selected: {
                _preferredLanguage == AppLanguage.urdu
                    ? AppLanguage.urdu
                    : AppLanguage.english
              },
              onSelectionChanged: (sel) =>
                  setState(() => _preferredLanguage = sel.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Prior Injuries or Conditions (Optional)',
                prefixIcon: Icon(Icons.medical_information_outlined),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _facialConsent,
              onChanged: (v) => setState(() => _facialConsent = v),
              title: const Text('Optional Facial Pain-Cue Consent (FR-19)'),
              subtitle: const Text(
                'Off by default. Allow on-device facial discomfort cues during '
                'guided exercises (raw video is never stored).',
              ),
            ),
            const SizedBox(height: 18),
            Card(
              color: scheme.secondaryContainer,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(SrdsDefaults.nonDiagnosticDisclaimer),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _saveProfile,
              icon: const Icon(Icons.check_circle_outline),
              label: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  _saving ? 'Creating Profile...' : 'Create My Patient Profile',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
