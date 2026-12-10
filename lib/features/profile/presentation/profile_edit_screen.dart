import 'package:astralia/core/widgets/section_frame.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:astralia/shared/models/zodiac_sign.dart';
import 'package:astralia/shared/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  late final TextEditingController _name;
  DateTime? _birth;
  TimeOfDay? _time;
  ZodiacSign? _sign;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider);
    _name = TextEditingController(text: profile.name);
    _birth = profile.birthDate;
    if (profile.birthHour != null && profile.birthMinute != null) {
      _time = TimeOfDay(hour: profile.birthHour!, minute: profile.birthMinute!);
    }
    _sign = profile.preferredSign;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.editProfile)),
      body: SectionFrame(
        title: l.editProfile,
        subtitle: l.onboardingBody4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l.optionalName),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.cake_outlined),
                    label: Text(
                      _birth == null
                          ? l.optionalBirthDate
                          : DateFormat.yMMMd(l.localeName).format(_birth!),
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _birth ?? DateTime(2000),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setState(() => _birth = picked);
                    },
                  ),
                ),
                if (_birth != null)
                  IconButton(
                    tooltip: l.delete,
                    onPressed: () => setState(() => _birth = null),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.access_time),
                    label: Text(
                      _time == null
                          ? l.optionalBirthTime
                          : _time!.format(context),
                    ),
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _time ?? TimeOfDay.now(),
                      );
                      if (picked != null) setState(() => _time = picked);
                    },
                  ),
                ),
                if (_time != null)
                  IconButton(
                    tooltip: l.delete,
                    onPressed: () => setState(() => _time = null),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ZodiacSign?>(
              initialValue: _sign,
              decoration: InputDecoration(labelText: l.zodiacSign),
              items: [
                DropdownMenuItem<ZodiacSign?>(
                  value: null,
                  child: Text(l.automatic),
                ),
                ...ZodiacSign.values.map(
                  (sign) => DropdownMenuItem<ZodiacSign?>(
                    value: sign,
                    child: Text('${sign.symbol} ${sign.name(l.localeName)}'),
                  ),
                ),
              ],
              onChanged: (sign) => setState(() => _sign = sign),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                await ref
                    .read(profileProvider.notifier)
                    .save(
                      LocalProfile(
                        name: _name.text.trim(),
                        birthDate: _birth,
                        birthHour: _time?.hour,
                        birthMinute: _time?.minute,
                        preferredSign: _sign,
                        onboarded: true,
                      ),
                    );
                if (context.mounted) context.pop();
              },
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }
}
