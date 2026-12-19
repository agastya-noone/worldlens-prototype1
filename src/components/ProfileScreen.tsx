import React from 'react';
import { ChevronRight, MapPin, RotateCcw, Scan, Ticket } from 'lucide-react';
import type { RegistrationRecord, WorldLensEvent } from '../types';
import {
  CURRENT_CITY,
  CURRENT_NEIGHBORHOOD,
  getVenueById,
} from '../data/worldLensData';

interface ProfileScreenProps {
  savedCount: number;
  registrations: RegistrationRecord[];
  events: WorldLensEvent[];
  onViewTicket: (eventId: string) => void;
  onReplaySplash: () => void;
  onOpenCamera: () => void;
}

export const ProfileScreen: React.FC<ProfileScreenProps> = ({
  savedCount,
  registrations,
  events,
  onViewTicket,
  onReplaySplash,
  onOpenCamera,
}) => {
  return (
    <div className="min-h-screen bg-[#0E0F0D] text-[#F5F3EE] pb-28 lg:pb-14 animate-wl-fade">
      <div className="max-w-3xl mx-auto px-5 sm:px-8 pt-6 lg:pt-10 pt-safe space-y-8">
        {/* Profile Header */}
        <header className="flex items-center gap-4">
          <div className="w-16 h-16 rounded-3xl bg-[#1C2018] border border-[#C6F135]/35 flex items-center justify-center font-display text-xl font-semibold text-[#C6F135] shrink-0">
            AC
          </div>
          <div>
            <h1 className="font-display text-2xl font-semibold tracking-tight text-[#F5F3EE]">
              Aria Chen
            </h1>
            <p className="text-sm text-[#A3A096] flex items-center gap-1.5 mt-0.5">
              <MapPin className="w-3.5 h-3.5 text-[#C6F135]" />
              <span>
                {CURRENT_NEIGHBORHOOD}, {CURRENT_CITY}
              </span>
            </p>
          </div>
        </header>

        {/* Quiet Inline Summary Strip */}
        <div className="grid grid-cols-3 gap-4 py-5 border-y border-[#F5F3EE]/[0.08]">
          <div>
            <p className="font-display text-2xl font-semibold tabular-nums text-[#F5F3EE]">
              {registrations.length}
            </p>
            <p className="text-xs text-[#A3A096] mt-0.5">Active passes</p>
          </div>
          <div>
            <p className="font-display text-2xl font-semibold tabular-nums text-[#F5F3EE]">
              {savedCount}
            </p>
            <p className="text-xs text-[#A3A096] mt-0.5">Saved events</p>
          </div>
          <div>
            <p className="font-display text-2xl font-semibold tabular-nums text-[#F5F3EE]">
              6
            </p>
            <p className="text-xs text-[#A3A096] mt-0.5">Venues nearby</p>
          </div>
        </div>

        {/* Upcoming Passes List */}
        {registrations.length > 0 && (
          <section>
            <h2 className="font-display text-lg font-semibold text-[#F5F3EE] mb-3">
              Your digital passes
            </h2>
            <div className="rounded-2xl bg-[#151713] border border-[#F5F3EE]/[0.07] divide-y divide-[#F5F3EE]/[0.06]">
              {registrations.map((reg) => {
                const ev = events.find((e) => e.id === reg.eventId);
                if (!ev) return null;
                const venue = getVenueById(ev.venueId);
                return (
                  <button
                    key={reg.confirmationCode}
                    onClick={() => onViewTicket(ev.id)}
                    className="w-full flex items-center gap-3.5 p-4 text-left hover:bg-[#1B1F18] transition-colors cursor-pointer first:rounded-t-2xl last:rounded-b-2xl"
                  >
                    <div className="w-10 h-10 rounded-xl bg-[#22261E] flex items-center justify-center text-[#C6F135] shrink-0">
                      <Ticket className="w-4 h-4" />
                    </div>
                    <div className="flex-1 min-w-0">
                      <p className="text-sm font-medium text-[#F5F3EE] truncate">
                        {ev.shortTitle}
                      </p>
                      <p className="text-xs text-[#A3A096] truncate">
                        {venue.name} ·{' '}
                        <span className="font-mono tabular-nums">
                          {reg.confirmationCode}
                        </span>
                      </p>
                    </div>
                    <ChevronRight className="w-4 h-4 text-[#727067] shrink-0" />
                  </button>
                );
              })}
            </div>
          </section>
        )}

        {/* Prototype Actions */}
        <section>
          <h2 className="font-display text-lg font-semibold text-[#F5F3EE] mb-3">
            Prototype walkthrough
          </h2>
          <div className="rounded-2xl bg-[#151713] border border-[#F5F3EE]/[0.07] divide-y divide-[#F5F3EE]/[0.06]">
            <button
              onClick={onOpenCamera}
              className="w-full flex items-center gap-3.5 p-4 text-left hover:bg-[#1B1F18] transition-colors cursor-pointer rounded-t-2xl"
            >
              <div className="w-10 h-10 rounded-xl bg-[#22261E] flex items-center justify-center text-[#C6F135] shrink-0">
                <Scan className="w-4 h-4" />
              </div>
              <div className="flex-1">
                <p className="text-sm font-medium text-[#F5F3EE]">
                  Launch WorldLens View
                </p>
                <p className="text-xs text-[#A3A096]">
                  Explore simulated street markers and event cards
                </p>
              </div>
              <ChevronRight className="w-4 h-4 text-[#727067]" />
            </button>

            <button
              onClick={onReplaySplash}
              className="w-full flex items-center gap-3.5 p-4 text-left hover:bg-[#1B1F18] transition-colors cursor-pointer rounded-b-2xl"
            >
              <div className="w-10 h-10 rounded-xl bg-[#22261E] flex items-center justify-center text-[#F5F3EE] shrink-0">
                <RotateCcw className="w-4 h-4" />
              </div>
              <div className="flex-1">
                <p className="text-sm font-medium text-[#F5F3EE]">
                  Replay Splash Screen
                </p>
                <p className="text-xs text-[#A3A096]">
                  Return to the opening brand presentation
                </p>
              </div>
              <ChevronRight className="w-4 h-4 text-[#727067]" />
            </button>
          </div>
        </section>

        <p className="text-xs text-[#727067] leading-relaxed">
          WorldLens interactive UI prototype. All venues, events, map positions,
          camera overlays, and QR passes use local sample data with no backend or
          live sensors.
        </p>
      </div>
    </div>
  );
};
