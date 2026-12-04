import 'package:url_launcher/url_launcher.dart';

/// Opens the phone dialler with the care team number. Returns false if the
/// device cannot do it (the screen then shows the number to copy).
Future<bool> callCareTeam(String phone) async {
  final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.isEmpty) return false;
  try {
    return await launchUrl(Uri(scheme: 'tel', path: digits));
  } catch (_) {
    return false;
  }
}
