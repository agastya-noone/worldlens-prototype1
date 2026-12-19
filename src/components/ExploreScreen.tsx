import React, { useMemo, useState } from 'react';
import {
  ArrowRight,
  Building2,
  Coffee,
  Film,
  GraduationCap,
  MapPin,
  Scan,
  ShoppingBag,
} from 'lucide-react';
import type { Venue, VenueCategory, WorldLensEvent } from '../types';
import {
  CURRENT_NEIGHBORHOOD,
  VENUE_CATEGORIES,
  formatDistance,
} from '../data/worldLensData';
import { MediaImage } from './MediaImage';

interface ExploreScreenProps {
  venues: Venue[];
  events: WorldLensEvent[];
  onSelectEvent: (eventId: string) => void;
  onOpenCamera: () => void;
}

const CategoryIcon: React.FC<{
  category: Exclude<VenueCategory, 'All'>;
  className?: string;
}> = ({ category, className = 'w-4 h-4' }) => {
  switch (category) {
    case 'Cafe':
      return <Coffee className={className} strokeWidth={1.9} />;
    case 'Cinema':
      return <Film className={className} strokeWidth={1.9} />;
    case 'Mall':
      return <ShoppingBag className={className} strokeWidth={1.9} />;
    case 'Campus':
      return <GraduationCap className={className} strokeWidth={1.9} />;
    case 'Office':
      return <Building2 className={className} strokeWidth={1.9} />;
  }
};

export const ExploreScreen: React.FC<ExploreScreenProps> = ({
  venues,
  events,
  onSelectEvent,
  onOpenCamera,
}) => {
  const [selectedCategory, setSelectedCategory] = useState<VenueCategory>('All');
  const [selectedVenueId, setSelectedVenueId] = useState<string>(venues[0].id);

  const filteredVenues = useMemo(() => {
    if (selectedCategory === 'All') return venues;
    return venues.filter((v) => v.category === selectedCategory);
  }, [venues, selectedCategory]);

  const activeVenue =
    filteredVenues.find((v) => v.id === selectedVenueId) ?? filteredVenues[0];

  const getVenueEvents = (venueId: string) =>
    events.filter((e) => e.venueId === venueId);

  return (
    <div className="min-h-screen bg-[#0E0F0D] text-[#F5F3EE] pb-28 lg:pb-10 animate-wl-fade">
      <div className="max-w-7xl mx-auto px-5 sm:px-8 lg:px-10 pt-6 lg:pt-9 pt-safe">
        {/* Header */}
        <header className="flex items-end justify-between gap-4 mb-5">
          <div>
            <p className="text-xs text-[#A3A096] mb-1">
              {CURRENT_NEIGHBORHOOD} · Sample neighborhood map
            </p>
            <h1 className="font-display text-[28px] sm:text-[32px] font-semibold tracking-tight leading-tight">
              Explore nearby venues
            </h1>
          </div>
          <button
            onClick={onOpenCamera}
            className="hidden sm:flex items-center gap-2 h-11 px-4 rounded-xl bg-[#C6F135] text-[#0E0F0D] text-sm font-semibold hover:bg-[#D3F759] transition-colors cursor-pointer shrink-0 whitespace-nowrap"
          >
            <Scan className="w-4 h-4" strokeWidth={2.2} />
            <span>WorldLens View</span>
          </button>
        </header>

        {/* Category Filters */}
        <div
          className="flex items-center gap-2 overflow-x-auto no-scrollbar -mx-5 px-5 sm:mx-0 sm:px-0 mb-6 pb-1"
          role="tablist"
          aria-label="Filter venues by category"
        >
          {VENUE_CATEGORIES.map((category) => {
            const active = selectedCategory === category;
            return (
              <button
                key={category}
                role="tab"
                aria-selected={active}
                onClick={() => {
                  setSelectedCategory(category);
                  const nextMatch =
                    category === 'All'
                      ? venues[0]
                      : venues.find((v) => v.category === category);
                  if (nextMatch) setSelectedVenueId(nextMatch.id);
                }}
                className={`h-10 px-4 rounded-xl text-[13px] font-medium transition-all duration-150 whitespace-nowrap shrink-0 cursor-pointer ${
                  active
                    ? 'bg-[#C6F135] text-[#0E0F0D] font-semibold'
                    : 'bg-[#171915] text-[#A3A096] border border-[#F5F3EE]/[0.07] hover:text-[#F5F3EE]'
                }`}
              >
                {category}
              </button>
            );
          })}
        </div>

        {/* Map + Venue Cards Split Layout */}
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
          {/* Stylized Architectural Dark Map Canvas */}
          <div className="lg:col-span-7 relative rounded-3xl overflow-hidden bg-[#121410] border border-[#F5F3EE]/[0.08] aspect-[4/3.6] sm:aspect-[16/11] lg:aspect-auto lg:h-[600px]">
            {/* Vector street grid & river/park contours */}
            <svg
              viewBox="0 0 800 600"
              className="absolute inset-0 w-full h-full object-cover"
              preserveAspectRatio="xMidYMid slice"
              aria-hidden="true"
            >
              <rect width="800" height="600" fill="#121410" />

              {/* Subtle green-charcoal park zones */}
              <path
                d="M520 40 L760 40 L760 210 L620 230 L510 170 Z"
                fill="#182016"
                fillOpacity="0.8"
              />
              <path
                d="M60 390 L220 350 L250 510 L70 550 Z"
                fill="#182016"
                fillOpacity="0.6"
              />

              {/* Subtle architectural block footprints */}
              <g fill="#191C17" stroke="#F5F3EE" strokeOpacity="0.035" strokeWidth="1">
                <rect x="90" y="90" width="90" height="60" rx="6" />
                <rect x="210" y="75" width="110" height="80" rx="6" />
                <rect x="355" y="100" width="105" height="75" rx="6" />
                <rect x="110" y="200" width="120" height="90" rx="6" />
                <rect x="280" y="210" width="95" height="85" rx="6" />
                <rect x="420" y="220" width="130" height="80" rx="6" />
                <rect x="590" y="265" width="115" height="75" rx="6" />
                <rect x="290" y="340" width="130" height="95" rx="6" />
                <rect x="460" y="355" width="125" height="100" rx="6" />
                <rect x="625" y="390" width="105" height="95" rx="6" />
                <rect x="290" y="475" width="150" height="75" rx="6" />
              </g>

              {/* Soft canal water contour */}
              <path
                d="M-20 140 Q180 180 280 290 T590 520 L660 620"
                fill="none"
                stroke="#1E282A"
                strokeWidth="22"
                strokeLinecap="round"
              />
              <path
                d="M-20 140 Q180 180 280 290 T590 520 L660 620"
                fill="none"
                stroke="#293638"
                strokeWidth="1.5"
                strokeOpacity="0.6"
              />

              {/* Primary road arteries */}
              <g stroke="#2B2E27" strokeWidth="8" strokeLinecap="round" fill="none">
                <path d="M0 320 L800 250" />
                <path d="M390 0 L430 600" />
                <path d="M180 0 L260 600" />
              </g>
              {/* Secondary street lines */}
              <g stroke="#23261F" strokeWidth="3.5" fill="none">
                <path d="M0 190 L800 130" />
                <path d="M0 470 L800 420" />
                <path d="M580 0 L540 600" />
              </g>

              {/* Walking radius contour around user origin */}
              <circle
                cx="352"
                cy="332"
                r="145"
                stroke="#C6F135"
                strokeOpacity="0.16"
                strokeWidth="1"
                strokeDasharray="4 6"
                fill="rgba(198,241,53,0.025)"
              />
              <circle
                cx="352"
                cy="332"
                r="260"
                stroke="#F5F3EE"
                strokeOpacity="0.06"
                strokeWidth="1"
                fill="none"
              />

              {/* Quiet neighborhood street labels */}
              <g
                fill="#727067"
                fontFamily="Plus Jakarta Sans, sans-serif"
                fontSize="11"
                letterSpacing="1.6"
              >
                <text x="120" y="302">
                  SARUGAKUCHO
                </text>
                <text x="455" y="198">
                  HACHIYAMA
                </text>
                <text x="515" y="458">
                  DAIKANYAMA AVE
                </text>
                <text x="72" y="128">
                  AOBADAI
                </text>
              </g>
            </svg>

            {/* Map Top Overlay Label */}
            <div className="absolute top-4 left-4 right-4 flex items-center justify-between pointer-events-none">
              <div className="px-3.5 py-2 rounded-xl bg-[#0E0F0D]/80 backdrop-blur-md border border-[#F5F3EE]/10 text-xs text-[#D7D4CC]">
                <span className="font-mono tabular-nums text-[#C6F135] mr-1.5">
                  {filteredVenues.length}
                </span>
                venues within 700 m
              </div>
              <button
                onClick={onOpenCamera}
                className="sm:hidden pointer-events-auto flex items-center gap-1.5 h-9 px-3.5 rounded-xl bg-[#C6F135] text-[#0E0F0D] text-xs font-semibold cursor-pointer shadow-lg"
              >
                <Scan className="w-3.5 h-3.5" strokeWidth={2.2} />
                <span>Lens</span>
              </button>
            </div>

            {/* Simulated reference pin (labeled honestly as sample center, not live GPS) */}
            <div
              className="absolute -translate-x-1/2 -translate-y-1/2 pointer-events-none"
              style={{ left: '44%', top: '55.3%' }}
              aria-hidden="true"
            >
              <div className="w-4 h-4 rounded-full bg-[#F5F3EE] border-[3px] border-[#0E0F0D] shadow-[0_0_0_6px_rgba(245,243,238,0.14)]" />
            </div>

            {/* Interactive Venue Markers */}
            {filteredVenues.map((venue) => {
              const isSelected = activeVenue?.id === venue.id;
              const venueEvents = getVenueEvents(venue.id);
              const hasLive = venueEvents.some((e) => e.status === 'happening_now');

              return (
                <button
                  key={venue.id}
                  onClick={() => setSelectedVenueId(venue.id)}
                  style={{ left: `${venue.mapX}%`, top: `${venue.mapY}%` }}
                  aria-label={`Select ${venue.name}, ${formatDistance(
                    venue.distanceMeters
                  )} away`}
                  className={`absolute -translate-x-1/2 -translate-y-1/2 group cursor-pointer transition-all duration-200 focus:z-30 ${
                    isSelected ? 'z-20 scale-110' : 'z-10 hover:scale-105'
                  }`}
                >
                  <div
                    className={`flex items-center gap-1.5 px-2.5 h-10 rounded-2xl border shadow-xl transition-colors ${
                      isSelected
                        ? 'bg-[#C6F135] text-[#0E0F0D] border-[#C6F135]'
                        : hasLive
                        ? 'bg-[#191D16]/95 text-[#F5F3EE] border-[#C6F135]/45'
                        : 'bg-[#191C17]/95 text-[#D7D4CC] border-[#F5F3EE]/15'
                    }`}
                  >
                    <CategoryIcon category={venue.category} className="w-3.5 h-3.5 shrink-0" />
                    <span className="font-mono tabular-nums text-[11px] font-medium whitespace-nowrap">
                      {formatDistance(venue.distanceMeters)}
                    </span>
                  </div>
                  <span
                    className={`mt-1 block text-center text-[10px] font-medium px-1.5 py-0.5 rounded bg-[#0E0F0D]/80 backdrop-blur-sm whitespace-nowrap transition-opacity ${
                      isSelected
                        ? 'opacity-100 text-[#F5F3EE]'
                        : 'opacity-0 group-hover:opacity-100 text-[#D7D4CC]'
                    }`}
                  >
                    {venue.name}
                  </span>
                </button>
              );
            })}

            {/* Mobile Selected Venue Preview inside map bottom */}
            {activeVenue && (
              <div className="lg:hidden absolute bottom-3 left-3 right-3">
                {(() => {
                  const primaryEvent = getVenueEvents(activeVenue.id)[0];
                  return (
                    <button
                      onClick={() =>
                        primaryEvent && onSelectEvent(primaryEvent.id)
                      }
                      className="w-full text-left flex items-center gap-3 p-3 rounded-2xl bg-[#141612]/94 backdrop-blur-xl border border-[#F5F3EE]/12 cursor-pointer"
                    >
                      {primaryEvent && (
                        <div className="w-16 h-16 rounded-xl overflow-hidden shrink-0">
                          <MediaImage
                            src={primaryEvent.image}
                            alt={primaryEvent.title}
                            className="w-full h-full object-cover"
                          />
                        </div>
                      )}
                      <div className="flex-1 min-w-0">
                        <p className="text-[11px] text-[#C6F135] font-medium truncate">
                          {activeVenue.category} ·{' '}
                          <span className="font-mono tabular-nums">
                            {formatDistance(activeVenue.distanceMeters)}
                          </span>{' '}
                          · {activeVenue.walkMinutes} min walk
                        </p>
                        <p className="font-display text-sm font-semibold text-[#F5F3EE] truncate mt-0.5">
                          {activeVenue.name}
                        </p>
                        {primaryEvent && (
                          <p className="text-xs text-[#A3A096] truncate">
                            {primaryEvent.shortTitle}
                          </p>
                        )}
                      </div>
                      <ArrowRight className="w-4 h-4 text-[#C6F135] shrink-0 mr-1" />
                    </button>
                  );
                })()}
              </div>
            )}
          </div>

          {/* Nearby Venue Cards Column */}
          <div className="lg:col-span-5 flex flex-col gap-3.5 lg:max-h-[600px] lg:overflow-y-auto lg:pr-1 no-scrollbar">
            <div className="flex items-center justify-between px-1 mb-0.5">
              <h2 className="font-display text-lg font-semibold text-[#F5F3EE]">
                Nearby venues
              </h2>
              <span className="text-xs text-[#727067]">Sorted by distance</span>
            </div>

            {filteredVenues.map((venue) => {
              const venueEvents = getVenueEvents(venue.id);
              const primaryEvent = venueEvents[0];
              const isSelected = activeVenue?.id === venue.id;
              const isNow = venueEvents.some((e) => e.status === 'happening_now');

              return (
                <article
                  key={venue.id}
                  onClick={() => setSelectedVenueId(venue.id)}
                  className={`rounded-2xl border p-4 transition-colors duration-150 cursor-pointer ${
                    isSelected
                      ? 'bg-[#1B1F18] border-[#C6F135]/45'
                      : 'bg-[#151713] border-[#F5F3EE]/[0.07] hover:border-[#F5F3EE]/16'
                  }`}
                >
                  <div className="flex items-start justify-between gap-3">
                    <div className="min-w-0">
                      <div className="flex items-center gap-2 text-xs text-[#A3A096] mb-1">
                        <span className={isNow ? 'text-[#C6F135] font-medium' : ''}>
                          {isNow ? 'Event happening now' : 'Upcoming event'}
                        </span>
                        <span aria-hidden="true" className="text-[#727067]">
                          ·
                        </span>
                        <span>{venue.category}</span>
                      </div>
                      <h3 className="font-display text-base font-semibold text-[#F5F3EE]">
                        {venue.name}
                      </h3>
                      <p className="text-xs text-[#8C8A80] mt-1 flex items-center gap-1.5">
                        <MapPin className="w-3 h-3 shrink-0" />
                        <span className="truncate">{venue.address}</span>
                      </p>
                    </div>
                    <div className="text-right shrink-0">
                      <p className="font-mono tabular-nums text-sm font-medium text-[#F5F3EE]">
                        {formatDistance(venue.distanceMeters)}
                      </p>
                      <p className="text-[11px] text-[#8C8A80] mt-0.5 tabular-nums">
                        {venue.walkMinutes} min walk
                      </p>
                    </div>
                  </div>

                  {primaryEvent && (
                    <div className="mt-3.5 pt-3.5 border-t border-[#F5F3EE]/[0.06] flex items-center justify-between gap-3">
                      <div className="min-w-0">
                        <p className="text-[13px] font-medium text-[#F5F3EE] truncate">
                          {primaryEvent.shortTitle}
                        </p>
                        <p className="text-xs text-[#8C8A80] font-mono tabular-nums mt-0.5">
                          {primaryEvent.dateLabel} · {primaryEvent.timeRange}
                        </p>
                      </div>
                      <button
                        type="button"
                        onClick={(e) => {
                          e.stopPropagation();
                          onSelectEvent(primaryEvent.id);
                        }}
                        className="h-9 px-3.5 rounded-xl bg-[#242820] hover:bg-[#C6F135] hover:text-[#0E0F0D] text-xs font-medium text-[#F5F3EE] transition-colors cursor-pointer whitespace-nowrap shrink-0"
                      >
                        Details
                      </button>
                    </div>
                  )}
                </article>
              );
            })}
          </div>
        </div>
      </div>
    </div>
  );
};
