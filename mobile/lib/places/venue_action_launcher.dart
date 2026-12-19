import 'package:url_launcher/url_launcher.dart';

import '../models/nearby_place.dart';

/// Injectable boundary for external venue actions (navigation, website, phone).
abstract class VenueActionLauncher {
  Future<bool> openNavigation(NearbyPlace place);
  Future<bool> openWebsite(String rawUrl);
  Future<bool> callPhone(String rawPhone);
}

/// Default implementation backed by `url_launcher`.
class UrlLauncherVenueActionLauncher implements VenueActionLauncher {
  const UrlLauncherVenueActionLauncher();

  @override
  Future<bool> openNavigation(NearbyPlace place) async {
    final lat = place.latitude.toStringAsFixed(6);
    final lng = place.longitude.toStringAsFixed(6);
    final encodedName = Uri.encodeComponent(place.name);
    final geoUri = Uri.parse('geo:$lat,$lng?q=$lat,$lng($encodedName)');

    try {
      if (await canLaunchUrl(geoUri)) {
        return await launchUrl(geoUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      // Fall back to OpenStreetMap web URL below.
    }

    final osmUri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=$lat&mlon=$lng#map=18/$lat/$lng',
    );
    try {
      return await launchUrl(osmUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openWebsite(String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return false;
    final normalized =
        trimmed.startsWith('http://') || trimmed.startsWith('https://')
            ? trimmed
            : 'https://$trimmed';
    final uri = Uri.tryParse(normalized);
    if (uri == null) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> callPhone(String rawPhone) async {
    final sanitized = rawPhone.replaceAll(RegExp(r'[^\d+]'), '');
    if (sanitized.isEmpty) return false;
    final uri = Uri.parse('tel:$sanitized');
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
