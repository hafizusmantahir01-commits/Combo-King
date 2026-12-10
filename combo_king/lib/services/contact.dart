import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';

/// Opens the phone's email app with our support address filled in.
/// If no email app is available, the address is copied instead.
Future<void> emailSupport(BuildContext context) async {
  final uri = Uri(
    scheme: 'mailto',
    path: kSupportEmail,
    query: 'subject=${Uri.encodeComponent('Combo King support (v$kAppVersion)')}',
  );
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened) {
    await Clipboard.setData(const ClipboardData(text: kSupportEmail));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No email app found. Address copied: $kSupportEmail')),
      );
    }
  }
}
