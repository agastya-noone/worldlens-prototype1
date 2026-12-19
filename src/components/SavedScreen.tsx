import React, { useState } from 'react';
import { Bookmark, Ticket } from 'lucide-react';
import type { RegistrationRecord, WorldLensEvent } from '../types';
import { formatDistance, getVenueById } from '../data/worldLensData';
import { MediaImage } from './MediaImage';

interface SavedScreenProps {
  events: WorldLensEvent[];
  savedIds: string[];
  registrations: RegistrationRecord[];
  onToggleSave: (eventId: string) => void;
  onSelectEvent: (eventId: string) => void;
  onViewTicket: (eventId: string) => void;
  onExploreHome: () => void;
}

export const SavedScreen: React.FC<SavedScreenProps> = ({
  events,
  savedIds,
  registrations,
  onToggleSave,
  onSelectEvent,
  onViewTicket,
  onExploreHome,
}) => {
  const [tab, setTab] = useState<'saved' | 'passes'>('saved');

  const savedEvents = events.filter((e) => savedIds.includes(e.id));

  return (
    <div className="min-h-screen bg-[#0E0F0D] text-[#F5F3EE] pb-28 lg:pb-14 animate-wl-fade">
      <div className="max-w-5xl mx-auto px-5 sm:px-8 lg:px-12 pt-6 lg:pt-10 pt-safe">
        <header className="mb-6">
          <h1 className="font-display text-[28px] sm:text-[34px] font-semibold tracking-tight">
            Saved
          </h1>
          <p className="text-sm text-[#A3A096] mt-1">
            Events you bookmarked and confirmed digital passes.
          </p>
        </header>

        {/* Segmented Control */}
        <div
          className="inline-flex items-center gap-1 p-1 rounded-xl bg-[#161814] border border-[#F5F3EE]/[0.07] mb-7"
          role="tablist"
        >
          <button
            role="tab"
            aria-selected={tab === 'saved'}
            onClick={() => setTab('saved')}
            className={`h-9 px-4 rounded-lg text-xs font-medium transition-colors cursor-pointer ${
              tab === 'saved'
                ? 'bg-[#C6F135] text-[#0E0F0D] font-semibold'
                : 'text-[#A3A096] hover:text-[#F5F3EE]'
            }`}
          >
            Bookmarks ({savedEvents.length})
          </button>
          <button
            role="tab"
            aria-selected={tab === 'passes'}
            onClick={() => setTab('passes')}
            className={`h-9 px-4 rounded-lg text-xs font-medium transition-colors cursor-pointer ${
              tab === 'passes'
                ? 'bg-[#C6F135] text-[#0E0F0D] font-semibold'
                : 'text-[#A3A096] hover:text-[#F5F3EE]'
            }`}
          >
            My Passes ({registrations.length})
          </button>
        </div>

        {tab === 'saved' ? (
          savedEvents.length === 0 ? (
            <div className="rounded-3xl bg-[#151713] border border-[#F5F3EE]/[0.07] p-10 text-center">
              <Bookmark
                className="w-7 h-7 text-[#727067] mx-auto mb-3"
                strokeWidth={1.6}
              />
              <h2 className="font-display text-lg font-medium text-[#F5F3EE]">
                No saved events yet
              </h2>
              <p className="text-sm text-[#A3A096] mt-1.5 mb-6 max-w-sm mx-auto">
                Bookmark cafes, screenings, or studio talks to keep them handy
                for tonight.
              </p>
              <button
                onClick={onExploreHome}
                className="h-11 px-5 rounded-xl bg-[#C6F135] text-[#0E0F0D] text-sm font-semibold cursor-pointer hover:bg-[#D3F759] transition-colors"
              >
                Browse Events
              </button>
            </div>
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              {savedEvents.map((ev) => {
                const venue = getVenueById(ev.venueId);
                return (
                  <article
                    key={ev.id}
                    onClick={() => onSelectEvent(ev.id)}
                    className="group rounded-2xl bg-[#151713] border border-[#F5F3EE]/[0.07] p-3.5 flex gap-4 items-center cursor-pointer hover:border-[#F5F3EE]/18 transition-colors"
                  >
                    <div className="w-24 h-24 rounded-xl overflow-hidden shrink-0">
                      <MediaImage
                        src={ev.image}
                        alt={ev.title}
                        className="w-full h-full object-cover"
                      />
                    </div>
                    <div className="flex-1 min-w-0">
                      <p
                        className={`text-xs font-medium ${
                          ev.status === 'happening_now'
                            ? 'text-[#C6F135]'
                            : 'text-[#A3A096]'
                        }`}
                      >
                        {ev.status === 'happening_now'
                          ? 'Happening now'
                          : ev.dateLabel}{' '}
                        ·{' '}
                        <span className="font-mono tabular-nums text-[#A3A096] font-normal">
                          {ev.timeRange}
                        </span>
                      </p>
                      <h3 className="font-display text-[15px] font-semibold text-[#F5F3EE] leading-snug line-clamp-2 mt-1">
                        {ev.title}
                      </h3>
                      <p className="text-xs text-[#8C8A80] mt-1.5 truncate">
                        {venue.name} ·{' '}
                        <span className="font-mono tabular-nums">
                          {formatDistance(venue.distanceMeters)}
                        </span>
                      </p>
                    </div>
                    <button
                      type="button"
                      onClick={(e) => {
                        e.stopPropagation();
                        onToggleSave(ev.id);
                      }}
                      aria-label="Remove bookmark"
                      className="w-10 h-10 flex items-center justify-center rounded-full hover:bg-[#1F231C] cursor-pointer shrink-0"
                    >
                      <Bookmark className="w-4 h-4 fill-[#C6F135] text-[#C6F135]" />
                    </button>
                  </article>
                );
              })}
            </div>
          )
        ) : registrations.length === 0 ? (
          <div className="rounded-3xl bg-[#151713] border border-[#F5F3EE]/[0.07] p-10 text-center">
            <Ticket
              className="w-7 h-7 text-[#727067] mx-auto mb-3"
              strokeWidth={1.6}
            />
            <h2 className="font-display text-lg font-medium text-[#F5F3EE]">
              No passes yet
            </h2>
            <p className="text-sm text-[#A3A096] mt-1.5 mb-6 max-w-sm mx-auto">
              Reserve any nearby event to generate a digital ticket preview with
              a QR code placeholder.
            </p>
            <button
              onClick={onExploreHome}
              className="h-11 px-5 rounded-xl bg-[#C6F135] text-[#0E0F0D] text-sm font-semibold cursor-pointer hover:bg-[#D3F759] transition-colors"
            >
              Find an Event
            </button>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {registrations.map((reg) => {
              const ev = events.find((e) => e.id === reg.eventId);
              if (!ev) return null;
              const venue = getVenueById(ev.venueId);
              return (
                <article
                  key={reg.confirmationCode}
                  onClick={() => onViewTicket(ev.id)}
                  className="rounded-2xl bg-[#151713] border border-[#C6F135]/25 p-4 flex items-center justify-between gap-4 cursor-pointer hover:bg-[#1A1E17] transition-colors"
                >
                  <div className="min-w-0">
                    <p className="text-xs font-mono tabular-nums text-[#C6F135]">
                      {reg.confirmationCode} · {reg.quantity}{' '}
                      {reg.quantity === 1 ? 'pass' : 'passes'}
                    </p>
                    <h3 className="font-display text-base font-semibold text-[#F5F3EE] truncate mt-1">
                      {ev.shortTitle}
                    </h3>
                    <p className="text-xs text-[#A3A096] mt-1 truncate">
                      {venue.name} · {ev.dateLabel}
                    </p>
                  </div>
                  <span className="h-10 px-3.5 rounded-xl bg-[#242820] text-xs font-medium text-[#F5F3EE] flex items-center shrink-0">
                    Open QR
                  </span>
                </article>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
};
