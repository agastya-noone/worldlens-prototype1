export type ScreenId =
  | 'splash'
  | 'home'
  | 'explore'
  | 'camera'
  | 'event_details'
  | 'registration'
  | 'saved'
  | 'profile';

export type VenueCategory = 'All' | 'Cafe' | 'Cinema' | 'Mall' | 'Campus' | 'Office';

export type EventStatus = 'happening_now' | 'upcoming';

export interface Organizer {
  name: string;
  role: string;
  initials: string;
  hostedCount: number;
  bio: string;
}

export interface Venue {
  id: string;
  name: string;
  category: Exclude<VenueCategory, 'All'>;
  address: string;
  neighborhood: string;
  distanceMeters: number;
  walkMinutes: number;
  hours: string;
  mapX: number; // Percentage on Explore map (0-100)
  mapY: number; // Percentage on Explore map (0-100)
  cameraX?: number; // Percentage on WorldLens camera view (0-100)
  cameraY?: number; // Percentage on WorldLens camera view (0-100)
  cameraDepth?: 'near' | 'mid' | 'far';
  activeEventsCount: number;
  vibeNote: string;
}

export interface WorldLensEvent {
  id: string;
  title: string;
  shortTitle: string;
  subtitle: string;
  venueId: string;
  category: Exclude<VenueCategory, 'All'>;
  status: EventStatus;
  featured: boolean;
  image: string;
  dateLabel: string;
  timeRange: string;
  doorsNote: string;
  priceLabel: string;
  priceAmount: number;
  seatsLeft: number;
  capacity: number;
  description: string;
  highlights: string[];
  organizer: Organizer;
}

export interface RegistrationRecord {
  eventId: string;
  confirmationCode: string;
  guestName: string;
  guestEmail: string;
  quantity: number;
  registeredAt: string;
}
