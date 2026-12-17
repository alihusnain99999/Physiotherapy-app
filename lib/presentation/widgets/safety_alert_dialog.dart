import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_language.dart';

/// Calm, non-alarming clinical safety dialog shown when a patient reports
/// severe pain (8-10) or marks an exercise as painful (Upgrade #5, SRDS 16.3).
Future<void> showClinicalSafetyAlert({
  required BuildContext context,
  required AppLanguage language,
  required bool fromPainfulExercise,
}) {
  final isUrdu = language == AppLanguage.urdu;
  final title = isUrdu
      ? 'آرام کا مشورہ (حفاظتی انتباہ)'
      : 'Take a Pause — Safety Reminder';
  final body = fromPainfulExercise
      ? (isUrdu
          ? 'آپ نے اس ورزش کے دوران درد کی نشاندہی کی ہے۔ براہِ کرم ابھی سیشن روک دیں، آرام کریں، اور جاری رکھنے سے پہلے مستند فزیو تھراپسٹ یا ڈاکٹر سے مشورہ کریں۔'
          : 'You marked this exercise as painful. Please pause your session, rest comfortably, and consult a qualified physiotherapist before continuing.')
      : (isUrdu
          ? 'آپ نے شدید درد (8 سے 10) منتخب کیا ہے۔ براہِ کرم کوئی بھی ورزش احتیاط سے کریں یا ابھی آرام کریں اور مستند فزیو تھراپسٹ سے مشورہ کریں۔ نیچے صرف نہایت نرم حرکات دکھائی گئی ہیں۔'
          : 'You selected severe pain (8–10). Please consider resting and consulting a qualified physiotherapist before exercising. Only gentle, low-impact movements are shown below.');

  return showDialog<void>(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr,
      child: AlertDialog(
        icon: const Icon(Icons.health_and_safety, size: 36),
        title: Text(title),
        content: Text(body),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isUrdu ? 'سمجھ گیا' : 'I Understand'),
          ),
        ],
      ),
    ),
  );
}
