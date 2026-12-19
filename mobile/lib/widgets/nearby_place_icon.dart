import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/nearby_place.dart';

/// Maps each [NearbyPlaceCategory] to a consistent Lucide icon.
IconData iconForPlaceCategory(NearbyPlaceCategory category) {
  switch (category) {
    case NearbyPlaceCategory.all:
      return LucideIcons.compass;
    case NearbyPlaceCategory.cafe:
      return LucideIcons.coffee;
    case NearbyPlaceCategory.restaurant:
      return LucideIcons.utensils;
    case NearbyPlaceCategory.shopping:
      return LucideIcons.shoppingBag;
    case NearbyPlaceCategory.convenience:
      return LucideIcons.store;
    case NearbyPlaceCategory.mall:
      return LucideIcons.building2;
    case NearbyPlaceCategory.cinema:
      return LucideIcons.film;
    case NearbyPlaceCategory.entertainment:
      return LucideIcons.sparkles;
    case NearbyPlaceCategory.park:
      return LucideIcons.trees;
    case NearbyPlaceCategory.attraction:
      return LucideIcons.landmark;
    case NearbyPlaceCategory.education:
      return LucideIcons.graduationCap;
    case NearbyPlaceCategory.other:
      return LucideIcons.mapPin;
  }
}
