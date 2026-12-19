import '../models/event.dart';
import '../models/venue.dart';

/// Exact mock dataset mirrored from `src/data/worldLensData.ts`.
abstract final class WorldLensMockData {
  static const String cameraSceneImage =
      'assets/images/worldlens_camera_street_1797680459229.jpg';
  static const String vinylCafeImage =
      'assets/images/event_vinyl_cafe_1797680459282.jpg';
  static const String rooftopCinemaImage =
      'assets/images/event_rooftop_cinema_1797680458996.jpg';
  static const String designCampusImage =
      'assets/images/event_design_campus_1797680461667.jpg';
  static const String galleryMallImage =
      'assets/images/event_gallery_mall_1797680458620.jpg';
  static const String studioTalkImage =
      'assets/images/event_studio_talk_1797680461789.jpg';

  static const List<String> defaultSavedIds = [
    'late-hours-vinyl',
    'nocturne-makers-market',
  ];

  static const List<VenueCategory> venueCategories = VenueCategory.values;

  static const List<Venue> venues = [
    Venue(
      id: 'koto-roastery',
      name: 'Koto Roastery',
      category: VenueCategory.cafe,
      address: '14-8 Sarugakucho, Shibuya-ku',
      neighborhood: 'Daikanyama',
      distanceMeters: 120,
      walkMinutes: 2,
      hours: 'Open until 23:00',
      mapX: 28,
      mapY: 56,
      cameraX: 19,
      cameraY: 54,
      cameraDepth: CameraDepth.near,
      activeEventsCount: 1,
      vibeNote: 'Warm corner espresso bar with analog sound system',
    ),
    Venue(
      id: 'monolith-cinema',
      name: 'Monolith Courtyard',
      category: VenueCategory.cinema,
      address: '21-3 Hachiyama, Shibuya-ku',
      neighborhood: 'Daikanyama',
      distanceMeters: 280,
      walkMinutes: 4,
      hours: 'Open until 00:00',
      mapX: 52,
      mapY: 36,
      cameraX: 46,
      cameraY: 48,
      cameraDepth: CameraDepth.mid,
      activeEventsCount: 2,
      vibeNote: 'Open-air brutalist courtyard and 35mm screening hall',
    ),
    Venue(
      id: 'atelier-north',
      name: 'Atelier North Pavilion',
      category: VenueCategory.campus,
      address: '7-12 Uguisudanicho, Shibuya-ku',
      neighborhood: 'Daikanyama',
      distanceMeters: 210,
      walkMinutes: 3,
      hours: 'Open until 22:00',
      mapX: 74,
      mapY: 49,
      cameraX: 83,
      cameraY: 46,
      cameraDepth: CameraDepth.near,
      activeEventsCount: 1,
      vibeNote: 'Concrete studio gallery hosting design showcases',
    ),
    Venue(
      id: 'glasshouse-atrium',
      name: 'Glasshouse Atrium',
      category: VenueCategory.mall,
      address: '3-18 Daikanyama-cho, Shibuya-ku',
      neighborhood: 'Daikanyama',
      distanceMeters: 440,
      walkMinutes: 6,
      hours: 'Open until 21:30',
      mapX: 64,
      mapY: 73,
      cameraX: 64,
      cameraY: 44,
      cameraDepth: CameraDepth.far,
      activeEventsCount: 1,
      vibeNote: 'Vaulted skylight hall for independent retail pop-ups',
    ),
    Venue(
      id: 'kuro-timber-loft',
      name: 'Kuro Timber Loft',
      category: VenueCategory.office,
      address: '11-2 Aobadai, Meguro-ku',
      neighborhood: 'Nakameguro',
      distanceMeters: 510,
      walkMinutes: 7,
      hours: 'Event access from 18:30',
      mapX: 23,
      mapY: 28,
      activeEventsCount: 1,
      vibeNote: 'Architects workspace opened evenings for founder salons',
    ),
    Venue(
      id: 'sora-roastery-annex',
      name: 'Sora Listening Room',
      category: VenueCategory.cafe,
      address: '9-15 Higashiyama, Meguro-ku',
      neighborhood: 'Nakameguro',
      distanceMeters: 690,
      walkMinutes: 9,
      hours: 'Open until 22:30',
      mapX: 81,
      mapY: 24,
      activeEventsCount: 1,
      vibeNote: 'Quiet canal-side tasting bar and small-batch roaster',
    ),
  ];

  static const List<WorldLensEvent> events = [
    WorldLensEvent(
      id: 'late-hours-vinyl',
      title: 'Late Hours Vinyl & Single-Origin Pour-Over',
      shortTitle: 'Late Hours Vinyl',
      subtitle:
          'Curated jazz records, tube amplification, and seasonal Ethiopian filter service.',
      venueId: 'koto-roastery',
      category: VenueCategory.cafe,
      status: EventStatus.happeningNow,
      featured: true,
      imageAsset: vinylCafeImage,
      dateLabel: 'Tonight',
      timeRange: '18:30 – 21:30',
      doorsNote: 'Walk-ins welcome · Last pour at 21:00',
      priceLabel: 'Free RSVP',
      priceAmount: 0,
      seatsLeft: 6,
      capacity: 28,
      description:
          'Every Thursday evening Koto Roastery dims the bar lights and opens its walnut listening wall to neighborhood collectors. Tonight features three full-album pressings from 1970s Tokyo jazz labels paired with hand-poured single-origin decaf and bright washed Guji lots.',
      highlights: [
        'Full analog playback on vintage horn speakers',
        'Complimentary tasting flight with RSVP',
        'Bring one record to suggest for the closing set',
      ],
      organizer: Organizer(
        name: 'Kenji Takahashi',
        role: 'Founder, Koto Roastery',
        initials: 'KT',
        hostedCount: 42,
        bio:
            'Roaster and vinyl archivist hosting intimate evening listening sessions across independent cafes since 2021.',
      ),
    ),
    WorldLensEvent(
      id: 'dusk-courtyard-35mm',
      title: '35mm Courtyard Screening: Midnight Silhouettes',
      shortTitle: '35mm Courtyard Film',
      subtitle:
          'Open-air restoration screening beneath concrete arches and olive trees.',
      venueId: 'monolith-cinema',
      category: VenueCategory.cinema,
      status: EventStatus.happeningNow,
      featured: true,
      imageAsset: rooftopCinemaImage,
      dateLabel: 'Tonight',
      timeRange: '19:15 – 21:40',
      doorsNote: 'Started 20 min ago · Intermission at 20:20',
      priceLabel: r'$16',
      priceAmount: 16,
      seatsLeft: 11,
      capacity: 64,
      description:
          'An intimate open-air projection of a freshly restored mid-century noir classic inside Monolith’s sheltered stone courtyard. Heated linen deckchairs, wool blankets, and low lantern lighting frame the screen against the blue-hour sky.',
      highlights: [
        'Archival 35mm print with restored stereo score',
        'Reserved low lounge chair with wool blanket',
        'Warm herbal tea and spiced cider bar open',
      ],
      organizer: Organizer(
        name: 'Maya Lindqvist',
        role: 'Head Programmer, Monolith',
        initials: 'ML',
        hostedCount: 118,
        bio:
            'Independent film curator specializing in architectural open-air screenings and archival celluloid retrospectives.',
      ),
    ),
    WorldLensEvent(
      id: 'form-and-light-show',
      title: 'Form & Light: Graduate Object Showcase',
      shortTitle: 'Form & Light Show',
      subtitle:
          'Tactile timber, cast aluminum, and ceramic prototypes from twelve emerging designers.',
      venueId: 'atelier-north',
      category: VenueCategory.campus,
      status: EventStatus.happeningNow,
      featured: false,
      imageAsset: designCampusImage,
      dateLabel: 'Tonight',
      timeRange: '17:30 – 21:00',
      doorsNote: 'Open gallery · Designer walkthroughs every hour',
      priceLabel: 'Free RSVP',
      priceAmount: 0,
      seatsLeft: 18,
      capacity: 90,
      description:
          'Atelier North’s industrial design cohort opens its concrete pavilion for one night of hands-on critique and conversation. Explore sculptural lighting studies, flat-pack stools, and bio-ceramic tableware under warm directional spots.',
      highlights: [
        'Meet twelve graduate designers at their plinths',
        'Process sketchbooks and material tests on view',
        'Small courtyard refreshments included',
      ],
      organizer: Organizer(
        name: 'Hana Sato',
        role: 'Curator, Atelier North Campus',
        initials: 'HS',
        hostedCount: 29,
        bio:
            'Industrial design faculty advisor connecting student prototypes with neighborhood makers and studios.',
      ),
    ),
    WorldLensEvent(
      id: 'nocturne-makers-market',
      title: 'Nocturne Makers Market',
      shortTitle: 'Nocturne Market',
      subtitle:
          'After-hours curation of independent ceramics, fragrance, linen, and print editions.',
      venueId: 'glasshouse-atrium',
      category: VenueCategory.mall,
      status: EventStatus.upcoming,
      featured: true,
      imageAsset: galleryMallImage,
      dateLabel: 'Tomorrow',
      timeRange: '18:00 – 22:00',
      doorsNote: 'Early entry at 17:30 for WorldLens guests',
      priceLabel: 'Free RSVP',
      priceAmount: 0,
      seatsLeft: 34,
      capacity: 150,
      description:
          'Once the daytime retail crowd clears, the vaulted Glasshouse Atrium transforms into a calm twilight market. Twenty-two independent craftspeople present small-batch goods arranged across brushed-aluminum and white oak display tables.',
      highlights: [
        '22 vetted local craft and editorial print studios',
        'Live botanical fragrance blending demonstration',
        'Complimentary gift wrapping at the center desk',
      ],
      organizer: Organizer(
        name: 'Daniel Okafor',
        role: 'Events Director, Glasshouse',
        initials: 'DO',
        hostedCount: 54,
        bio:
            'Retail space programmer turning architectural malls into welcoming evening cultural gathering places.',
      ),
    ),
    WorldLensEvent(
      id: 'designing-third-places',
      title: 'Designing Places People Actually Gather',
      shortTitle: 'Third Places Salon',
      subtitle:
          'Intimate evening conversation with spatial designers and independent cafe founders.',
      venueId: 'kuro-timber-loft',
      category: VenueCategory.office,
      status: EventStatus.upcoming,
      featured: false,
      imageAsset: studioTalkImage,
      dateLabel: 'Sat, Dec 20',
      timeRange: '19:00 – 21:00',
      doorsNote: 'Doors open at 18:30 · 40 seated spots',
      priceLabel: r'$12',
      priceAmount: 12,
      seatsLeft: 9,
      capacity: 40,
      description:
          'Set in a sunlit-turned-twilight timber loft above the Nakameguro canopy, this fireside conversation unpacks lighting warmth, acoustics, and spatial flow that make neighborhoods feel alive after dark.',
      highlights: [
        'Unrecorded candid Q&A with three spatial leads',
        'Printed field notes zine included with ticket',
        'Open mixer overlooking the skyline after 20:15',
      ],
      organizer: Organizer(
        name: 'Claire Moreau',
        role: 'Partner, Kuro Studio',
        initials: 'CM',
        hostedCount: 19,
        bio:
            'Architect and writer exploring how small physical rooms cultivate stronger urban communities.',
      ),
    ),
    WorldLensEvent(
      id: 'canal-espresso-flight',
      title: 'Morning Light & Acoustic Espresso Tasting',
      shortTitle: 'Espresso Tasting',
      subtitle:
          'Guided cupping of three experimental micro-lots beside the quiet winter canal.',
      venueId: 'sora-roastery-annex',
      category: VenueCategory.cafe,
      status: EventStatus.upcoming,
      featured: false,
      imageAsset: vinylCafeImage,
      dateLabel: 'Sun, Dec 21',
      timeRange: '10:30 – 12:00',
      doorsNote: 'Small group limited to 14 guests',
      priceLabel: r'$18',
      priceAmount: 18,
      seatsLeft: 4,
      capacity: 14,
      description:
          'Slow down on Sunday morning with our head roaster to compare washed, honey, and anaerobic lots roasted specifically for filter clarity and soft sweetness. Includes a 150g bag of your preferred roast to brew at home.',
      highlights: [
        'Three guided single-origin tastings',
        'Includes a 150g takeaway bag of roasted beans',
        'Q&A on home water chemistry and grind size',
      ],
      organizer: Organizer(
        name: 'Ren Kobayashi',
        role: 'Head Roaster, Sora Annex',
        initials: 'RK',
        hostedCount: 31,
        bio:
            'Sensory judge and coffee educator making specialty tasting approachable and relaxed.',
      ),
    ),
    WorldLensEvent(
      id: 'independent-shorts-qa',
      title: 'New Urban Voices: Short Films & Director Q&A',
      shortTitle: 'Urban Shorts & Q&A',
      subtitle:
          'Five short documentaries exploring hidden rooftops, night bakeries, and city sound.',
      venueId: 'monolith-cinema',
      category: VenueCategory.cinema,
      status: EventStatus.upcoming,
      featured: false,
      imageAsset: rooftopCinemaImage,
      dateLabel: 'Sun, Dec 21',
      timeRange: '18:30 – 20:45',
      doorsNote: 'Screening Room B · Check in 15 min prior',
      priceLabel: r'$14',
      priceAmount: 14,
      seatsLeft: 21,
      capacity: 52,
      description:
          'A curated 75-minute anthology capturing the quiet rhythms of neighborhoods after sunset, followed by an onstage discussion with two participating directors.',
      highlights: [
        'Five premiere short documentaries (75 min total)',
        'Live moderated Q&A with filmmakers',
        'Lobby coffee bar remains open post-screening',
      ],
      organizer: Organizer(
        name: 'Maya Lindqvist',
        role: 'Head Programmer, Monolith',
        initials: 'ML',
        hostedCount: 118,
        bio:
            'Independent film curator specializing in architectural open-air screenings and archival celluloid retrospectives.',
      ),
    ),
  ];

  static Venue getVenueById(String venueId) {
    return venues.firstWhere(
      (v) => v.id == venueId,
      orElse: () => venues.first,
    );
  }

  static WorldLensEvent getEventById(String eventId) {
    return events.firstWhere(
      (e) => e.id == eventId,
      orElse: () => events.first,
    );
  }

  static String formatDistance(int meters) {
    if (meters < 1000) return '$meters m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }
}
