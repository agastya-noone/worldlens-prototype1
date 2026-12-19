import React from 'react';
import {
  ArrowLeft,
  Bookmark,
  Calendar,
  Check,
  Clock,
  MapPin,
  Scan,
  Share2,
  Ticket,
  Users,
} from 'lucide-react';
import type { RegistrationRecord, Venue, WorldLensEvent } from '../types';
import { formatDistance } from '../data/worldLensData';
import { MediaImage } from './MediaImage';

interface EventDetailsScreenProps {
  event: WorldLensEvent;
  venue: Venue;
  isSaved: boolean;
  existingRegistration?: RegistrationRecord;
  onToggleSave: () => void;
  onBack: () => void;
  onRegister: () => void;
  onOpenCamera: () => void;
  onOpenExplore: () => void;
}

export const EventDetailsScreen: React.FC<EventDetailsScreenProps> = ({
  event,
  venue,
  isSaved,
  existingRegistration,
  onToggleSave,
  onBack,
  onRegister,
  onOpenCamera,
  onOpenExplore,
}) => {
  const [copiedNotice, setCopiedNotice] = React.useState(false);

  const handleShare = () => {
    if (navigator.clipboard) {
      navigator.clipboard
        .writeText(`${event.title} — ${venue.name} (${event.dateLabel}, ${event.timeRange})`)
        .catch(() => {});
    }
    setCopiedNotice(true);
    window.setTimeout(() => setCopiedNotice(false), 1800);
  };

  return (
    <div className="min-h-screen bg-[#0E0F0D] text-[#F5F3EE] pb-32 lg:pb-16 animate-wl-fade">
      {/* Large Cover Image Header */}
      <div className="relative h-[340px] sm:h-[420px] lg:h-[440px] w-full overflow-hidden bg-[#151713]">
        <MediaImage
          src={event.image}
          alt={event.title}
          fallbackLabel={venue.name}
          className="w-full h-full object-cover"
        />
        <div className="absolute inset-0 bg-gradient-to-t from-[#0E0F0D] via-[#0E0F0D]/35 to-[#0E0F0D]/60" />

        {/* Floating Top Navigation */}
        <div className="absolute top-0 inset-x-0 flex items-center justify-between px-5 sm:px-8 lg:px-12 pt-6 pt-safe">
          <button
            onClick={onBack}
            aria-label="Go back"
            className="w-11 h-11 rounded-full bg-[#0E0F0D]/68 backdrop-blur-xl border border-[#F5F3EE]/15 flex items-center justify-center text-[#F5F3EE] hover:bg-[#1A1D17] transition-colors cursor-pointer"
          >
            <ArrowLeft className="w-5 h-5" strokeWidth={1.9} />
          </button>

          <div className="flex items-center gap-2.5">
            <button
              onClick={handleShare}
              aria-label="Copy event link details"
              className="h-11 min-w-[44px] px-3 rounded-full bg-[#0E0F0D]/68 backdrop-blur-xl border border-[#F5F3EE]/15 flex items-center justify-center gap-1.5 text-[#F5F3EE] hover:bg-[#1A1D17] transition-colors cursor-pointer text-xs font-medium"
            >
              {copiedNotice ? (
                <>
                  <Check className="w-4 h-4 text-[#C6F135]" />
                  <span className="pr-1">Copied</span>
                </>
              ) : (
                <Share2 className="w-[18px] h-[18px]" strokeWidth={1.8} />
              )}
            </button>
            <button
              onClick={onToggleSave}
              aria-label={isSaved ? 'Remove bookmark' : 'Save event'}
              className="w-11 h-11 rounded-full bg-[#0E0F0D]/68 backdrop-blur-xl border border-[#F5F3EE]/15 flex items-center justify-center text-[#F5F3EE] hover:bg-[#1A1D17] transition-colors cursor-pointer"
            >
              <Bookmark
                className={`w-[18px] h-[18px] ${
                  isSaved ? 'fill-[#C6F135] text-[#C6F135]' : ''
                }`}
                strokeWidth={1.8}
              />
            </button>
          </div>
        </div>
      </div>

      {/* Main Content Body */}
      <div className="max-w-5xl mx-auto px-5 sm:px-8 lg:px-12 -mt-20 relative z-10">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 lg:gap-10 items-start">
          {/* Left Narrative Column */}
          <div className="lg:col-span-7 space-y-8">
            <div>
              <p className="text-xs font-medium tracking-wide mb-2.5 flex flex-wrap items-center gap-x-2">
                <span
                  className={
                    event.status === 'happening_now'
                      ? 'text-[#C6F135]'
                      : 'text-[#A3A096]'
                  }
                >
                  {event.status === 'happening_now'
                    ? 'Happening now'
                    : 'Upcoming event'}
                </span>
                <span aria-hidden="true" className="text-[#727067]">
                  ·
                </span>
                <span className="text-[#D7D4CC]">{event.category}</span>
                <span aria-hidden="true" className="text-[#727067]">
                  ·
                </span>
                <span className="text-[#A3A096] font-mono tabular-nums">
                  {event.seatsLeft} spots left
                </span>
              </p>

              <h1 className="font-display text-[30px] sm:text-[38px] font-semibold tracking-[-0.025em] leading-[1.1] text-[#F5F3EE]">
                {event.title}
              </h1>
              <p className="mt-3 text-[15px] text-[#A3A096] leading-relaxed">
                {event.subtitle}
              </p>
            </div>

            {/* Key Schedule & Venue Facts */}
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 py-6 border-y border-[#F5F3EE]/[0.08]">
              <div className="flex items-start gap-3.5">
                <div className="w-10 h-10 rounded-xl bg-[#181B15] border border-[#F5F3EE]/[0.07] flex items-center justify-center text-[#C6F135] shrink-0">
                  <Calendar className="w-[18px] h-[18px]" strokeWidth={1.8} />
                </div>
                <div>
                  <p className="text-sm font-medium text-[#F5F3EE]">
                    {event.dateLabel}
                  </p>
                  <p className="text-xs text-[#A3A096] font-mono tabular-nums mt-0.5 flex items-center gap-1">
                    <Clock className="w-3 h-3" />
                    {event.timeRange}
                  </p>
                </div>
              </div>

              <div className="flex items-start gap-3.5">
                <div className="w-10 h-10 rounded-xl bg-[#181B15] border border-[#F5F3EE]/[0.07] flex items-center justify-center text-[#C6F135] shrink-0">
                  <MapPin className="w-[18px] h-[18px]" strokeWidth={1.8} />
                </div>
                <div>
                  <p className="text-sm font-medium text-[#F5F3EE]">{venue.name}</p>
                  <p className="text-xs text-[#A3A096] font-mono tabular-nums mt-0.5">
                    {formatDistance(venue.distanceMeters)} · {venue.walkMinutes} min walk
                  </p>
                </div>
              </div>
            </div>

            {/* About Section */}
            <section>
              <h2 className="font-display text-lg font-semibold text-[#F5F3EE] mb-3">
                About this event
              </h2>
              <p className="text-[15px] text-[#C9C6BC] leading-[1.7] max-w-[65ch]">
                {event.description}
              </p>

              <ul className="mt-5 space-y-2.5">
                {event.highlights.map((item) => (
                  <li
                    key={item}
                    className="flex items-start gap-3 text-sm text-[#D7D4CC]"
                  >
                    <span className="mt-1.5 w-1.5 h-1.5 rounded-full bg-[#C6F135] shrink-0" />
                    <span>{item}</span>
                  </li>
                ))}
              </ul>
            </section>

            {/* Organizer Section */}
            <section className="pt-6 border-t border-[#F5F3EE]/[0.08]">
              <h2 className="font-display text-lg font-semibold text-[#F5F3EE] mb-4">
                Hosted by
              </h2>
              <div className="flex items-start gap-4 p-4 sm:p-5 rounded-2xl bg-[#151713] border border-[#F5F3EE]/[0.07]">
                <div className="w-12 h-12 rounded-2xl bg-[#242820] border border-[#F5F3EE]/10 flex items-center justify-center font-display text-sm font-semibold text-[#C6F135] shrink-0">
                  {event.organizer.initials}
                </div>
                <div className="min-w-0">
                  <p className="font-display text-base font-semibold text-[#F5F3EE]">
                    {event.organizer.name}
                  </p>
                  <p className="text-xs text-[#A3A096] mt-0.5">
                    {event.organizer.role} ·{' '}
                    <span className="font-mono tabular-nums">
                      {event.organizer.hostedCount}
                    </span>{' '}
                    events hosted
                  </p>
                  <p className="text-[13px] text-[#C9C6BC] leading-relaxed mt-2.5">
                    {event.organizer.bio}
                  </p>
                </div>
              </div>
            </section>
          </div>

          {/* Right Location & Registration Column (Desktop sticky card) */}
          <aside className="lg:col-span-5 space-y-4 lg:sticky lg:top-8">
            {/* Desktop Registration Box */}
            <div className="hidden lg:block rounded-3xl bg-[#151713] border border-[#F5F3EE]/[0.08] p-6">
              <div className="flex items-baseline justify-between mb-2">
                <span className="font-display text-2xl font-semibold text-[#F5F3EE] tabular-nums">
                  {event.priceLabel}
                </span>
                <span className="text-xs text-[#A3A096] flex items-center gap-1.5 font-mono tabular-nums">
                  <Users className="w-3.5 h-3.5" />
                  {event.seatsLeft}/{event.capacity} open
                </span>
              </div>
              <p className="text-xs text-[#A3A096] mb-5">{event.doorsNote}</p>

              <button
                onClick={onRegister}
                className="w-full h-12 rounded-2xl bg-[#C6F135] text-[#0E0F0D] font-semibold text-sm flex items-center justify-center gap-2 hover:bg-[#D3F759] active:scale-[0.98] transition-all cursor-pointer"
              >
                {existingRegistration ? (
                  <>
                    <Ticket className="w-4 h-4" strokeWidth={2.2} />
                    <span>View Digital Ticket</span>
                  </>
                ) : (
                  <span>
                    {event.priceAmount === 0
                      ? 'Reserve Free Spot'
                      : 'Reserve Ticket'}
                  </span>
                )}
              </button>

              {existingRegistration && (
                <p className="mt-3 text-center text-xs text-[#C6F135] font-mono tabular-nums">
                  Confirmed · {existingRegistration.confirmationCode}
                </p>
              )}
            </div>

            {/* Location Preview Card */}
            <div className="rounded-3xl bg-[#151713] border border-[#F5F3EE]/[0.08] p-5">
              <div className="flex items-center justify-between mb-3">
                <h2 className="font-display text-base font-semibold text-[#F5F3EE]">
                  Location
                </h2>
                <span className="text-xs text-[#A3A096] font-mono tabular-nums">
                  {venue.hours}
                </span>
              </div>

              {/* Stylized mini-map preview */}
              <div
                onClick={onOpenExplore}
                className="relative h-36 rounded-2xl bg-[#10120E] border border-[#F5F3EE]/[0.07] overflow-hidden mb-4 cursor-pointer group"
              >
                <svg
                  viewBox="0 0 360 150"
                  className="w-full h-full"
                  preserveAspectRatio="xMidYMid slice"
                  aria-hidden="true"
                >
                  <rect width="360" height="150" fill="#10120E" />
                  <path d="M0 95 L360 55" stroke="#242720" strokeWidth="6" />
                  <path d="M120 0 L150 150" stroke="#242720" strokeWidth="5" />
                  <path d="M250 0 L225 150" stroke="#1C1F19" strokeWidth="3" />
                  <rect x="40" y="25" width="60" height="45" rx="4" fill="#171A14" />
                  <rect x="165" y="15" width="55" height="42" rx="4" fill="#171A14" />
                  <rect x="165" y="90" width="75" height="45" rx="4" fill="#171A14" />
                  <circle
                    cx="188"
                    cy="74"
                    r="24"
                    fill="rgba(198,241,53,0.12)"
                    stroke="#C6F135"
                    strokeOpacity="0.45"
                    strokeDasharray="3 4"
                  />
                  <circle cx="188" cy="74" r="6" fill="#C6F135" />
                </svg>
                <span className="absolute bottom-2.5 right-2.5 px-2.5 py-1 rounded-lg bg-[#0E0F0D]/85 backdrop-blur-sm text-[11px] font-medium text-[#F5F3EE] group-hover:text-[#C6F135] transition-colors">
                  Open map
                </span>
              </div>

              <p className="text-sm font-medium text-[#F5F3EE]">{venue.name}</p>
              <p className="text-xs text-[#A3A096] mt-0.5">{venue.address}</p>
              <p className="text-xs text-[#727067] mt-1">{venue.vibeNote}</p>

              <button
                onClick={onOpenCamera}
                className="mt-4 w-full h-11 rounded-xl bg-[#1D211A] border border-[#F5F3EE]/10 text-xs font-medium text-[#F5F3EE] flex items-center justify-center gap-2 hover:border-[#C6F135]/45 transition-colors cursor-pointer"
              >
                <Scan className="w-4 h-4 text-[#C6F135]" strokeWidth={1.9} />
                <span>Preview Venue in WorldLens</span>
              </button>
            </div>
          </aside>
        </div>
      </div>

      {/* Mobile Sticky Bottom Registration Bar */}
      <div className="lg:hidden fixed bottom-0 left-0 right-0 z-30 px-5 pt-3 pb-5 pb-safe bg-gradient-to-t from-[#0E0F0D] via-[#0E0F0D]/95 to-transparent">
        <div className="flex items-center gap-4 max-w-lg mx-auto">
          <div className="shrink-0">
            <p className="font-display text-lg font-semibold text-[#F5F3EE] leading-none tabular-nums">
              {event.priceLabel}
            </p>
            <p className="text-[11px] text-[#A3A096] mt-1 font-mono tabular-nums">
              {event.seatsLeft} left
            </p>
          </div>
          <button
            onClick={onRegister}
            className="flex-1 h-12 rounded-2xl bg-[#C6F135] text-[#0E0F0D] font-semibold text-sm flex items-center justify-center gap-2 active:scale-[0.98] transition-transform cursor-pointer"
          >
            {existingRegistration ? (
              <>
                <Ticket className="w-4 h-4" strokeWidth={2.2} />
                <span>View Ticket</span>
              </>
            ) : (
              <span>
                {event.priceAmount === 0
                  ? 'Reserve Free Spot'
                  : 'Reserve Ticket'}
              </span>
            )}
          </button>
        </div>
      </div>
    </div>
  );
};
