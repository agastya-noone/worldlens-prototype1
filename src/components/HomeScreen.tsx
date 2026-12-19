import React, { useMemo, useState } from 'react';
import {
  ArrowUpRight,
  Bookmark,
  MapPin,
  Scan,
  Search,
  X,
} from 'lucide-react';
import type { VenueCategory, WorldLensEvent } from '../types';
import {
  CURRENT_CITY,
  CURRENT_NEIGHBORHOOD,
  VENUE_CATEGORIES,
  formatDistance,
  getVenueById,
} from '../data/worldLensData';
import { MediaImage } from './MediaImage';

interface HomeScreenProps {
  events: WorldLensEvent[];
  savedIds: string[];
  onToggleSave: (eventId: string) => void;
  onSelectEvent: (eventId: string) => void;
  onOpenCamera: () => void;
  onOpenExplore: () => void;
}

export const HomeScreen: React.FC<HomeScreenProps> = ({
  events,
  savedIds,
  onToggleSave,
  onSelectEvent,
  onOpenCamera,
  onOpenExplore,
}) => {
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState<VenueCategory>('All');

  const filteredEvents = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    return events.filter((ev) => {
      const venue = getVenueById(ev.venueId);
      const matchesCat =
        selectedCategory === 'All' || ev.category === selectedCategory;
      const matchesQuery =
        !q ||
        ev.title.toLowerCase().includes(q) ||
        ev.subtitle.toLowerCase().includes(q) ||
        venue.name.toLowerCase().includes(q) ||
        ev.category.toLowerCase().includes(q);
      return matchesCat && matchesQuery;
    });
  }, [events, searchQuery, selectedCategory]);

  const featuredEvents = useMemo(
    () => filteredEvents.filter((e) => e.featured),
    [filteredEvents]
  );
  const happeningNowEvents = useMemo(
    () => filteredEvents.filter((e) => e.status === 'happening_now'),
    [filteredEvents]
  );
  const upcomingEvents = useMemo(
    () => filteredEvents.filter((e) => e.status === 'upcoming'),
    [filteredEvents]
  );

  const isFiltered = selectedCategory !== 'All' || searchQuery.trim().length > 0;

  return (
    <div className="min-h-screen bg-[#0E0F0D] text-[#F5F3EE] pb-28 lg:pb-14 animate-wl-fade">
      <div className="max-w-6xl mx-auto px-5 sm:px-8 lg:px-12 pt-6 lg:pt-10 pt-safe">
        {/* Greeting & Location Header */}
        <header className="flex items-start justify-between gap-4 mb-6">
          <div className="min-w-0">
            <button
              onClick={onOpenExplore}
              className="flex items-center gap-1.5 text-xs text-[#A3A096] hover:text-[#F5F3EE] transition-colors mb-1.5 cursor-pointer"
            >
              <MapPin className="w-3.5 h-3.5 text-[#C6F135] shrink-0" strokeWidth={2} />
              <span className="truncate">
                {CURRENT_NEIGHBORHOOD}, {CURRENT_CITY}
              </span>
            </button>
            <h1 className="font-display text-[28px] sm:text-[34px] font-semibold tracking-[-0.025em] leading-[1.1] text-[#F5F3EE]">
              Good evening, Aria
            </h1>
          </div>

          <button
            onClick={onOpenCamera}
            className="hidden sm:flex items-center gap-2 h-11 px-4 rounded-xl bg-[#181B15] border border-[#F5F3EE]/10 text-sm font-medium text-[#F5F3EE] hover:border-[#C6F135]/50 transition-colors cursor-pointer shrink-0 whitespace-nowrap"
          >
            <Scan className="w-4 h-4 text-[#C6F135]" strokeWidth={2} />
            <span>Open Lens</span>
          </button>
        </header>

        {/* Search Bar */}
        <div className="relative max-w-2xl mb-5">
          <Search
            className="w-[18px] h-[18px] text-[#727067] absolute left-4 top-1/2 -translate-y-1/2 pointer-events-none"
            strokeWidth={1.8}
          />
          <input
            type="search"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Search events, cafes, cinemas, or talks..."
            aria-label="Search nearby events"
            className="w-full h-12 pl-11 pr-10 rounded-2xl bg-[#171915] border border-[#F5F3EE]/[0.08] text-sm text-[#F5F3EE] placeholder:text-[#727067] focus:border-[#C6F135]/60 focus:outline-none transition-colors"
          />
          {searchQuery && (
            <button
              onClick={() => setSearchQuery('')}
              aria-label="Clear search"
              className="w-9 h-9 flex items-center justify-center rounded-full text-[#A3A096] hover:text-[#F5F3EE] absolute right-1.5 top-1/2 -translate-y-1/2 cursor-pointer"
            >
              <X className="w-4 h-4" />
            </button>
          )}
        </div>

        {/* Horizontally Scrollable Category Filters */}
        <div
          className="flex items-center gap-2 overflow-x-auto no-scrollbar pb-2 -mx-5 px-5 sm:mx-0 sm:px-0 mb-8"
          role="tablist"
          aria-label="Event venue categories"
        >
          {VENUE_CATEGORIES.map((category) => {
            const active = selectedCategory === category;
            return (
              <button
                key={category}
                role="tab"
                aria-selected={active}
                onClick={() => setSelectedCategory(category)}
                className={`h-10 px-4 rounded-xl text-[13px] font-medium transition-all duration-150 whitespace-nowrap shrink-0 cursor-pointer ${
                  active
                    ? 'bg-[#C6F135] text-[#0E0F0D] font-semibold'
                    : 'bg-[#171915] text-[#A3A096] border border-[#F5F3EE]/[0.07] hover:text-[#F5F3EE] hover:border-[#F5F3EE]/18'
                }`}
              >
                {category}
              </button>
            );
          })}
        </div>

        {/* Empty State */}
        {filteredEvents.length === 0 ? (
          <div className="rounded-3xl bg-[#151713] border border-[#F5F3EE]/[0.07] p-10 text-center my-8">
            <p className="font-display text-lg font-medium text-[#F5F3EE] mb-2">
              No matching events nearby
            </p>
            <p className="text-sm text-[#A3A096] mb-6">
              Try another category or clear your search to see everything around{' '}
              {CURRENT_NEIGHBORHOOD}.
            </p>
            <button
              onClick={() => {
                setSelectedCategory('All');
                setSearchQuery('');
              }}
              className="h-11 px-5 rounded-xl bg-[#C6F135] text-[#0E0F0D] text-sm font-semibold cursor-pointer hover:bg-[#D3F759] transition-colors"
            >
              Reset Filters
            </button>
          </div>
        ) : (
          <div className="space-y-11">
            {/* Featured Section */}
            {!isFiltered && featuredEvents.length > 0 && (
              <section aria-labelledby="featured-heading">
                <div className="flex items-end justify-between mb-4">
                  <div>
                    <h2
                      id="featured-heading"
                      className="font-display text-xl sm:text-2xl font-semibold tracking-tight text-[#F5F3EE]"
                    >
                      Featured tonight
                    </h2>
                  </div>
                  <button
                    onClick={onOpenCamera}
                    className="flex items-center gap-1 text-xs font-medium text-[#C6F135] hover:text-[#D3F759] cursor-pointer whitespace-nowrap"
                  >
                    <span>See in WorldLens</span>
                    <ArrowUpRight className="w-3.5 h-3.5" />
                  </button>
                </div>

                {/* Mobile horizontal snap carousel, Desktop 3-column bento */}
                <div className="flex gap-4 overflow-x-auto no-scrollbar snap-x snap-mandatory -mx-5 px-5 sm:mx-0 sm:px-0 lg:grid lg:grid-cols-3 lg:overflow-visible">
                  {featuredEvents.map((ev, index) => {
                    const venue = getVenueById(ev.venueId);
                    const isSaved = savedIds.includes(ev.id);
                    const isHero = index === 0;

                    return (
                      <article
                        key={ev.id}
                        className={`group relative snap-start shrink-0 w-[84vw] sm:w-[440px] lg:w-auto rounded-3xl overflow-hidden bg-[#151713] border border-[#F5F3EE]/[0.07] flex flex-col cursor-pointer transition-transform duration-200 hover:-translate-y-0.5 ${
                          isHero ? 'lg:col-span-2 aspect-[4/3] sm:aspect-[16/9] lg:aspect-auto lg:min-h-[340px]' : 'aspect-[4/3] lg:aspect-auto lg:min-h-[340px]'
                        }`}
                        onClick={() => onSelectEvent(ev.id)}
                      >
                        <MediaImage
                          src={ev.image}
                          alt={ev.title}
                          fallbackLabel={venue.name}
                          className="absolute inset-0 w-full h-full object-cover transition-transform duration-500 group-hover:scale-[1.03]"
                        />
                        <div className="absolute inset-0 bg-gradient-to-t from-[#0E0F0D]/95 via-[#0E0F0D]/42 to-[#0E0F0D]/10" />

                        <div className="relative z-10 flex items-center justify-between p-4 sm:p-5">
                          <span
                            className={`text-xs font-medium tracking-wide ${
                              ev.status === 'happening_now'
                                ? 'text-[#C6F135]'
                                : 'text-[#F5F3EE]/85'
                            }`}
                          >
                            {ev.status === 'happening_now'
                              ? `Happening now · ${ev.timeRange}`
                              : `${ev.dateLabel} · ${ev.timeRange}`}
                          </span>
                          <button
                            type="button"
                            onClick={(e) => {
                              e.stopPropagation();
                              onToggleSave(ev.id);
                            }}
                            aria-label={isSaved ? 'Remove bookmark' : 'Save event'}
                            className="w-10 h-10 rounded-full bg-[#0E0F0D]/60 backdrop-blur-md border border-[#F5F3EE]/15 flex items-center justify-center text-[#F5F3EE] hover:bg-[#0E0F0D]/80 transition-colors cursor-pointer"
                          >
                            <Bookmark
                              className={`w-4 h-4 ${
                                isSaved ? 'fill-[#C6F135] text-[#C6F135]' : ''
                              }`}
                              strokeWidth={1.8}
                            />
                          </button>
                        </div>

                        <div className="relative z-10 mt-auto p-5 sm:p-6">
                          <h3
                            className={`font-display font-semibold tracking-tight text-[#F5F3EE] leading-[1.15] ${
                              isHero ? 'text-2xl sm:text-[28px] max-w-lg' : 'text-xl sm:text-2xl'
                            }`}
                          >
                            {ev.title}
                          </h3>
                          <p className="mt-2.5 flex flex-wrap items-center gap-x-2 gap-y-1 text-xs sm:text-[13px] text-[#D7D4CC]">
                            <span>{venue.name}</span>
                            <span aria-hidden="true" className="text-[#727067]">
                              ·
                            </span>
                            <span className="font-mono tabular-nums">
                              {formatDistance(venue.distanceMeters)}
                            </span>
                            <span aria-hidden="true" className="text-[#727067]">
                              ·
                            </span>
                            <span>{ev.priceLabel}</span>
                          </p>
                        </div>
                      </article>
                    );
                  })}
                </div>
              </section>
            )}

            {/* Happening Now Section */}
            {happeningNowEvents.length > 0 && (
              <section aria-labelledby="now-heading">
                <div className="flex items-baseline justify-between mb-4 pb-3 border-b border-[#F5F3EE]/[0.08]">
                  <h2
                    id="now-heading"
                    className="font-display text-xl sm:text-2xl font-semibold tracking-tight text-[#F5F3EE]"
                  >
                    Happening now
                  </h2>
                  <span className="text-xs font-mono tabular-nums text-[#C6F135]">
                    {happeningNowEvents.length} active nearby
                  </span>
                </div>

                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
                  {happeningNowEvents.map((ev) => {
                    const venue = getVenueById(ev.venueId);
                    const isSaved = savedIds.includes(ev.id);

                    return (
                      <article
                        key={ev.id}
                        onClick={() => onSelectEvent(ev.id)}
                        className="group rounded-3xl bg-[#151713] border border-[#F5F3EE]/[0.07] overflow-hidden flex flex-col cursor-pointer hover:border-[#C6F135]/30 transition-colors duration-200"
                      >
                        <div className="relative aspect-[16/10] overflow-hidden bg-[#1D201A]">
                          <MediaImage
                            src={ev.image}
                            alt={ev.title}
                            fallbackLabel={venue.name}
                            className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-[1.03]"
                          />
                          <div className="absolute inset-0 bg-gradient-to-t from-[#151713] via-transparent to-transparent opacity-60" />
                          <button
                            type="button"
                            onClick={(e) => {
                              e.stopPropagation();
                              onToggleSave(ev.id);
                            }}
                            aria-label={isSaved ? 'Remove bookmark' : 'Save event'}
                            className="absolute top-3 right-3 w-10 h-10 rounded-full bg-[#0E0F0D]/65 backdrop-blur-md border border-[#F5F3EE]/12 flex items-center justify-center text-[#F5F3EE] cursor-pointer"
                          >
                            <Bookmark
                              className={`w-4 h-4 ${
                                isSaved ? 'fill-[#C6F135] text-[#C6F135]' : ''
                              }`}
                              strokeWidth={1.8}
                            />
                          </button>
                        </div>

                        <div className="p-5 flex-1 flex flex-col">
                          <div className="flex items-center gap-2 text-xs text-[#C6F135] font-medium mb-2">
                            <span>Now</span>
                            <span aria-hidden="true" className="text-[#727067]">
                              ·
                            </span>
                            <span className="font-mono tabular-nums text-[#A3A096] font-normal">
                              {ev.timeRange}
                            </span>
                          </div>
                          <h3 className="font-display text-lg font-semibold leading-snug text-[#F5F3EE] group-hover:text-[#C6F135] transition-colors">
                            {ev.title}
                          </h3>
                          <p className="mt-1.5 text-[13px] text-[#A3A096] line-clamp-2 leading-relaxed">
                            {ev.subtitle}
                          </p>
                          <div className="mt-auto pt-4 flex items-center justify-between text-xs text-[#A3A096] border-t border-[#F5F3EE]/[0.06] mt-5">
                            <span className="truncate pr-3">
                              {venue.name} ·{' '}
                              <span className="font-mono tabular-nums">
                                {formatDistance(venue.distanceMeters)}
                              </span>
                            </span>
                            <span className="text-[#F5F3EE] font-medium shrink-0 tabular-nums">
                              {ev.priceLabel}
                            </span>
                          </div>
                        </div>
                      </article>
                    );
                  })}
                </div>
              </section>
            )}

            {/* Upcoming Section — visually quieter compact editorial list/grid to distinguish from Happening Now */}
            {upcomingEvents.length > 0 && (
              <section aria-labelledby="upcoming-heading">
                <div className="flex items-baseline justify-between mb-4 pb-3 border-b border-[#F5F3EE]/[0.08]">
                  <h2
                    id="upcoming-heading"
                    className="font-display text-xl sm:text-2xl font-semibold tracking-tight text-[#F5F3EE]"
                  >
                    Upcoming next
                  </h2>
                  <span className="text-xs font-mono tabular-nums text-[#A3A096]">
                    {upcomingEvents.length} scheduled
                  </span>
                </div>

                <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
                  {upcomingEvents.map((ev) => {
                    const venue = getVenueById(ev.venueId);
                    const isSaved = savedIds.includes(ev.id);

                    return (
                      <article
                        key={ev.id}
                        onClick={() => onSelectEvent(ev.id)}
                        className="group rounded-2xl bg-[#151713]/85 border border-[#F5F3EE]/[0.06] p-3.5 sm:p-4 flex gap-4 items-center cursor-pointer hover:bg-[#191C17] hover:border-[#F5F3EE]/15 transition-colors"
                      >
                        <div className="relative w-24 h-24 sm:w-28 sm:h-28 rounded-xl overflow-hidden bg-[#1D201A] shrink-0">
                          <MediaImage
                            src={ev.image}
                            alt={ev.title}
                            fallbackLabel={venue.name}
                            className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-105"
                          />
                        </div>

                        <div className="flex-1 min-w-0">
                          <div className="flex items-center justify-between gap-2 mb-1">
                            <span className="text-xs text-[#A3A096] font-mono tabular-nums truncate">
                              {ev.dateLabel} · {ev.timeRange.split('–')[0].trim()}
                            </span>
                            <button
                              type="button"
                              onClick={(e) => {
                                e.stopPropagation();
                                onToggleSave(ev.id);
                              }}
                              aria-label={isSaved ? 'Remove bookmark' : 'Save event'}
                              className="w-8 h-8 -mr-1.5 flex items-center justify-center rounded-full text-[#8C8A80] hover:text-[#F5F3EE] cursor-pointer shrink-0"
                            >
                              <Bookmark
                                className={`w-4 h-4 ${
                                  isSaved ? 'fill-[#C6F135] text-[#C6F135]' : ''
                                }`}
                                strokeWidth={1.7}
                              />
                            </button>
                          </div>

                          <h3 className="font-display text-[15px] sm:text-base font-semibold leading-snug text-[#F5F3EE] line-clamp-2 group-hover:text-[#C6F135] transition-colors">
                            {ev.title}
                          </h3>

                          <p className="mt-2 flex flex-wrap items-center gap-x-2 text-xs text-[#8C8A80]">
                            <span className="truncate">{venue.name}</span>
                            <span aria-hidden="true">·</span>
                            <span className="font-mono tabular-nums">
                              {formatDistance(venue.distanceMeters)}
                            </span>
                            <span aria-hidden="true">·</span>
                            <span className="text-[#D7D4CC] tabular-nums">
                              {ev.priceLabel}
                            </span>
                          </p>
                        </div>
                      </article>
                    );
                  })}
                </div>
              </section>
            )}
          </div>
        )}
      </div>
    </div>
  );
};
