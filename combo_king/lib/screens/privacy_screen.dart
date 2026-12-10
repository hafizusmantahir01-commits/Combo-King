import 'package:flutter/material.dart';

import '../config.dart';
import '../services/contact.dart';
import '../theme.dart';
import '../widgets/ui.dart';

/// The privacy policy, readable inside the app (same text as the store's privacy page).
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const String updated = 'December 10, 2026';

  static const List<List<String>> sections = [
    [
      'Overview',
      'Combo King is a block puzzle game made by $kCompany. This policy explains what information the game and its '
          'advertising partner use. We do not ask for or collect your name, email address or other personal details.'
    ],
    [
      'No accounts',
      'Combo King has no accounts, no login and no sign up.'
    ],
    [
      'Information saved on your device',
      'Your scores, coins, power-ups, themes, daily streak, missions, achievements, settings, the name you type in '
          'Settings and an unfinished game are saved only on your own device. They are never sent to us. '
          'Uninstalling the game or clearing its data deletes them.'
    ],
    [
      'Ads (Google AdMob)',
      'The game offers optional rewarded ads, for example to get a free chance, double your coins or save your streak. '
          'Ads are shown by Google AdMob. To show and measure ads and to prevent fraud, Google may collect your device\'s '
          'advertising ID, approximate location from your IP address, and information about how you interact with ads and '
          'the app, such as diagnostics. Google\'s use of this data is described at policies.google.com/technologies/ads. '
          'In regions where the law requires it (such as the EEA and UK) the game asks for your consent first, and you can '
          'change your choice any time in Settings > Ad privacy options. You can also reset or delete your advertising ID '
          'in your phone\'s settings.'
    ],
    [
      'Fonts',
      'The game downloads its fonts from Google Fonts. When this happens, Google receives the technical information '
          'any website receives, such as your IP address. See policies.google.com/privacy.'
    ],
    [
      'Purchases',
      'Combo King has no real-money purchases. Coins and themes are earned and spent only inside the game.'
    ],
    [
      'Children',
      'Combo King is not directed at children under 13. We do not knowingly collect information from children.'
    ],
    [
      'Deleting your data',
      'We keep nothing on our own servers, so there is no account to delete. To remove everything the game saved on '
          'your phone, uninstall it or clear its storage in your phone\'s settings. To limit ad data, use '
          'Settings > Ad privacy options in the game or reset your advertising ID in your phone\'s settings.'
    ],
    [
      'Changes',
      'If this policy changes, we will update the date at the top and publish the new version with the game.'
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: P.bg3,
      body: GameBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
              child: Row(children: [
                IconButton(
                  tooltip: 'Back',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                ),
                Expanded(child: Text('Privacy policy', style: lil(26, shadows: P.titleShadow))),
              ]),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    children: [
                      Text('Last updated: $updated', style: nun(14, color: P.soft, weight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      for (final s in sections) ...[
                        Text(s[0], style: lil(20)),
                        const SizedBox(height: 4),
                        Text(s[1], style: nun(15, weight: FontWeight.w600).copyWith(height: 1.45, color: const Color(0xE6FFFFFF))),
                        const SizedBox(height: 16),
                      ],
                      Text('Contact us', style: lil(20)),
                      const SizedBox(height: 4),
                      Text('Questions about this policy or the game? Email us:',
                          style: nun(15, weight: FontWeight.w600).copyWith(height: 1.45, color: const Color(0xE6FFFFFF))),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: () => emailSupport(context),
                        child: Text(kSupportEmail,
                            style: nun(16).copyWith(color: P.gold, decoration: TextDecoration.underline, decorationColor: P.gold)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
