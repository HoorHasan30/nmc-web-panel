import 'package:url_launcher/url_launcher.dart';

// Opens the phone's dialer with this number. Returns false if it can't
Future<bool> callPhone(String phone) {
  final number = phone.replaceAll(RegExp(r'[^\d+]'), ''); // keep digits and +
  if (number.isEmpty) return Future.value(false);
  return _open(Uri(scheme: 'tel', path: number));
}

// Opens this location in the Maps app (or the browser).
Future<bool> openMaps(double lat, double lng) => _open(
  Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '$lat,$lng',
  }),
);

Future<bool> _open(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}