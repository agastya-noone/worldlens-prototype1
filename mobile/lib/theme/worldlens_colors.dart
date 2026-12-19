import 'package:material_ui/material_ui.dart';

/// Exact color tokens extracted from the approved WorldLens React prototype.
abstract final class WorldLensColors {
  // Core surfaces
  static const Color obsidian = Color(0xFF0E0F0D);
  static const Color charcoal = Color(0xFF151713);
  static const Color graphite = Color(0xFF1D201A);
  static const Color elevated = Color(0xFF242720);
  static const Color cameraBlack = Color(0xFF080907);

  // Extended dark surfaces used by specific components
  static const Color navSurface = Color(0xEB121410); // #121410 @ 92%
  static const Color surfaceInput = Color(0xFF171915);
  static const Color surfaceSecondaryButton = Color(0xFF1A1D17);
  static const Color surfaceSelectedCard = Color(0xFF1B1F18);
  static const Color mapBackground = Color(0xFF121410);
  static const Color miniMapBackground = Color(0xFF10120E);
  static const Color mapPark = Color(0xFF182016);
  static const Color mapCanal = Color(0xFF1E282A);
  static const Color mapCanalStroke = Color(0xFF293638);
  static const Color mapRoadPrimary = Color(0xFF2B2E27);
  static const Color mapRoadSecondary = Color(0xFF23261F);
  static const Color ticketSurface = Color(0xFF161914);

  // Foreground / text
  static const Color warmWhite = Color(0xFFF5F3EE);
  static const Color stone = Color(0xFFA3A096);
  static const Color muted = Color(0xFF727067);
  static const Color softText = Color(0xFFD7D4CC);
  static const Color bodyText = Color(0xFFC9C6BC);
  static const Color subtleIcon = Color(0xFF8C8A80);

  // Brand accents
  static const Color limePulse = Color(0xFFC6F135);
  static const Color limeHover = Color(0xFFD3F759);
  static const Color limeDim = Color(0x24C6F135); // rgba(198, 241, 53, 0.14)
  static const Color limeGlow = Color(0x1CC6F135); // rgba(198, 241, 53, 0.11)

  // Semantic feedback
  static const Color error = Color(0xFFF87171);

  // Hairline border helpers matching Tailwind opacity utilities on #F5F3EE
  static const Color borderSubtle = Color(0x0FF5F3EE); // 6%
  static const Color borderDefault = Color(0x12F5F3EE); // 7%
  static const Color borderStrong = Color(0x14F5F3EE); // 8%
  static const Color borderControl = Color(0x1AF5F3EE); // 10%
  static const Color borderGlass = Color(0x1FF5F3EE); // 12%
  static const Color borderElevated = Color(0x26F5F3EE); // 15%
}
