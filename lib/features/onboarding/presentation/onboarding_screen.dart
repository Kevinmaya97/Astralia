import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/core/widgets/cosmic_background.dart';
import 'package:astralia/l10n/app_localizations.dart';
import 'package:astralia/shared/models/zodiac_sign.dart';
import 'package:astralia/shared/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _nameController = TextEditingController();
  int _page = 0;
  DateTime? _birth;
  TimeOfDay? _time;
  ZodiacSign? _sign;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref
        .read(profileProvider.notifier)
        .save(
          LocalProfile(
            name: _nameController.text.trim(),
            birthDate: _birth,
            birthHour: _time?.hour,
            birthMinute: _time?.minute,
            preferredSign: _sign,
            onboarded: true,
          ),
        );
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pages = [
      (Icons.auto_awesome, l.onboardingTitle1, l.onboardingBody1),
      (Icons.stars, l.onboardingTitle2, l.onboardingBody2),
      (Icons.style, l.onboardingTitle3, l.onboardingBody3),
      (Icons.tune, l.onboardingTitle4, l.onboardingBody4),
    ];
    return Scaffold(
      body: CosmicBackground(
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: _finish, child: Text(l.skip)),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: pages.length,
                  onPageChanged: (value) => setState(() => _page = value),
                  itemBuilder: (context, index) {
                    final page = pages[index];
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(28, 16, 28, 16),
                      child: Column(
                        children: [
                          const SizedBox(height: 36),
                          CircleAvatar(
                            radius: 72,
                            backgroundColor: AppColors.violetDeep,
                            child: Icon(
                              page.$1,
                              size: 72,
                              color: AppColors.goldLight,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            page.$2,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            page.$3,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: AppColors.muted, height: 1.5),
                          ),
                          if (index == 3) ...[
                            const SizedBox(height: 28),
                            TextField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              maxLength: 40,
                              decoration: InputDecoration(
                                labelText: l.optionalName,
                              ),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime(2000),
                                  firstDate: DateTime(1900),
                                  lastDate: DateTime.now(),
                                );
                                if (picked != null) {
                                  setState(() {
                                    _birth = picked;
                                    _sign = ZodiacSign.fromBirth(picked);
                                  });
                                }
                              },
                              icon: const Icon(Icons.cake_outlined),
                              label: Text(
                                _birth == null
                                    ? l.optionalBirthDate
                                    : DateFormat.yMMMd(l.localeName)
                                          .format(_birth!),
                              ),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now(),
                                );
                                if (picked != null) {
                                  setState(() => _time = picked);
                                }
                              },
                              icon: const Icon(Icons.access_time),
                              label: Text(
                                _time == null
                                    ? l.optionalBirthTime
                                    : _time!.format(context),
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<ZodiacSign?>(
                              initialValue: _sign,
                              decoration: InputDecoration(
                                labelText: l.zodiacSign,
                              ),
                              items: [
                                DropdownMenuItem<ZodiacSign?>(
                                  value: null,
                                  child: Text(l.automatic),
                                ),
                                ...ZodiacSign.values.map(
                                  (sign) => DropdownMenuItem<ZodiacSign?>(
                                    value: sign,
                                    child: Text(
                                      '${sign.symbol} ${sign.name(l.localeName)}',
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _sign = value),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  4,
                  (index) => Container(
                    width: index == _page ? 25 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: index == _page ? AppColors.gold : AppColors.muted,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _page == 3
                        ? _finish
                        : () => _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          ),
                    child: Text(_page == 3 ? l.begin : l.next),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
