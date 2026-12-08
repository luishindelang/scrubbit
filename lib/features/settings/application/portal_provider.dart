import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/env.dart';

/// Seiten im Auth-Portal, die die App öffnet, statt sie selbst zu bauen.
enum PortalPage {
  household('household'),
  account('settings');

  const PortalPage(this.path);

  final String path;
}

Uri portalUri(PortalPage page, {String baseUrl = Env.portalUrl}) {
  final base = baseUrl.endsWith('/')
      ? baseUrl.substring(0, baseUrl.length - 1)
      : baseUrl;
  return Uri.parse('$base/${page.path}');
}

typedef PortalOpener = Future<bool> Function(Uri uri);

// Falle: Der In-App-Browser hat die Sitzung der App nicht. Beim ersten Öffnen
// meldet man sich im Portal an. Danach merkt er sie sich: Android (Custom
// Tabs) teilt Cookies mit Chrome, iOS (SFSafariViewController) hält sie nur
// pro App, nicht mit Safari.
final portalOpenerProvider = Provider<PortalOpener>((ref) {
  return (uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    } on PlatformException {
      return false;
    }
  };
});
