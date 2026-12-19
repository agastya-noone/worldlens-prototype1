import React, { useMemo, useState } from 'react';
import {
  ArrowLeft,
  Calendar,
  Check,
  MapPin,
  Minus,
  Plus,
} from 'lucide-react';
import type { RegistrationRecord, Venue, WorldLensEvent } from '../types';
import { MediaImage } from './MediaImage';

interface RegistrationScreenProps {
  event: WorldLensEvent;
  venue: Venue;
  existingRegistration?: RegistrationRecord;
  onBack: () => void;
  onConfirm: (record: RegistrationRecord) => void;
  onDone: () => void;
}

/**
 * Generates a crisp, realistic deterministic SVG QR matrix placeholder
 * seeded from the ticket confirmation code. No external API required.
 */
const TicketQRCode: React.FC<{ seed: string }> = ({ seed }) => {
  const size = 21;

  const matrix = useMemo(() => {
    let hash = 2166136261;
    for (let i = 0; i < seed.length; i++) {
      hash ^= seed.charCodeAt(i);
      hash = Math.imul(hash, 16777619);
    }

    const grid: boolean[][] = Array.from({ length: size }, () =>
      Array(size).fill(false)
    );

    const drawFinder = (r0: number, c0: number) => {
      for (let r = 0; r < 7; r++) {
        for (let c = 0; c < 7; c++) {
          const isBorder = r === 0 || r === 6 || c === 0 || c === 6;
          const isCore = r >= 2 && r <= 4 && c >= 2 && c <= 4;
          grid[r0 + r][c0 + c] = isBorder || isCore;
        }
      }
    };

    drawFinder(0, 0);
    drawFinder(0, size - 7);
    drawFinder(size - 7, 0);

    for (let r = 0; r < size; r++) {
      for (let c = 0; c < size; c++) {
        const inTopLeft = r < 8 && c < 8;
        const inTopRight = r < 8 && c >= size - 8;
        const inBottomLeft = r >= size - 8 && c < 8;
        if (inTopLeft || inTopRight || inBottomLeft) continue;

        if (r === 6 || c === 6) {
          grid[r][c] = (r + c) % 2 === 0;
          continue;
        }

        hash ^= (r * 31 + c * 17 + 7) & 0xff;
        hash = Math.imul(hash, 16777619);
        grid[r][c] = (Math.abs(hash) % 100) < 48;
      }
    }

    return grid;
  }, [seed]);

  return (
    <svg
      viewBox={`0 0 ${size} ${size}`}
      className="w-40 h-40 sm:w-44 sm:h-44"
      shapeRendering="crispEdges"
      role="img"
      aria-label={`Digital ticket QR placeholder for confirmation ${seed}`}
    >
      <rect width={size} height={size} fill="#F5F3EE" />
      {matrix.map((row, r) =>
        row.map((filled, c) =>
          filled ? (
            <rect key={`${r}-${c}`} x={c} y={r} width={1} height={1} fill="#0E0F0D" />
          ) : null
        )
      )}
    </svg>
  );
};

export const RegistrationScreen: React.FC<RegistrationScreenProps> = ({
  event,
  venue,
  existingRegistration,
  onBack,
  onConfirm,
  onDone,
}) => {
  const [guestName, setGuestName] = useState(
    existingRegistration?.guestName ?? 'Aria Chen'
  );
  const [guestEmail, setGuestEmail] = useState(
    existingRegistration?.guestEmail ?? 'aria.chen@example.com'
  );
  const [quantity, setQuantity] = useState(existingRegistration?.quantity ?? 1);
  const [error, setError] = useState('');
  const [confirmed, setConfirmed] = useState<RegistrationRecord | undefined>(
    existingRegistration
  );

  const totalAmount = event.priceAmount * quantity;
  const totalLabel = totalAmount === 0 ? 'Free RSVP' : `$${totalAmount.toFixed(2)}`;

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!guestName.trim()) {
      setError('Please enter your name for the guest list.');
      return;
    }
    if (!guestEmail.trim() || !guestEmail.includes('@')) {
      setError('Please enter a valid email address.');
      return;
    }
    setError('');
    const randomSuffix = Math.random().toString(36).substring(2, 6).toUpperCase();
    const code = `WL-${event.id.slice(0, 3).toUpperCase()}-${randomSuffix}`;
    const record: RegistrationRecord = {
      eventId: event.id,
      confirmationCode: code,
      guestName: guestName.trim(),
      guestEmail: guestEmail.trim(),
      quantity,
      registeredAt: new Date().toLocaleDateString('en-US', {
        month: 'short',
        day: 'numeric',
      }),
    };
    setConfirmed(record);
    onConfirm(record);
  };

  return (
    <div className="min-h-screen bg-[#0E0F0D] text-[#F5F3EE] pb-24 lg:pb-16 animate-wl-fade">
      <div className="max-w-2xl mx-auto px-5 sm:px-8 pt-6 lg:pt-10 pt-safe">
        {/* Compact Top App Bar */}
        <header className="flex items-center justify-between mb-7">
          <button
            onClick={onBack}
            aria-label="Back to event details"
            className="w-11 h-11 rounded-full bg-[#171915] border border-[#F5F3EE]/10 flex items-center justify-center text-[#F5F3EE] hover:bg-[#22251F] transition-colors cursor-pointer"
          >
            <ArrowLeft className="w-5 h-5" strokeWidth={1.9} />
          </button>
          <span className="font-display text-base font-semibold text-[#F5F3EE]">
            {confirmed ? 'Digital Ticket' : 'Reserve Spot'}
          </span>
          <div className="w-11" aria-hidden="true" />
        </header>

        {!confirmed ? (
          /* Registration Form State */
          <form onSubmit={handleSubmit} className="space-y-6">
            {/* Compact Event Summary */}
            <div className="flex gap-4 p-4 rounded-3xl bg-[#151713] border border-[#F5F3EE]/[0.08]">
              <div className="w-20 h-20 rounded-2xl overflow-hidden shrink-0">
                <MediaImage
                  src={event.image}
                  alt={event.title}
                  className="w-full h-full object-cover"
                />
              </div>
              <div className="min-w-0 flex-1">
                <p className="text-xs text-[#C6F135] font-medium">
                  {event.dateLabel} · {event.timeRange}
                </p>
                <h1 className="font-display text-base font-semibold text-[#F5F3EE] leading-snug mt-0.5 line-clamp-2">
                  {event.title}
                </h1>
                <p className="text-xs text-[#A3A096] mt-1 truncate">{venue.name}</p>
              </div>
            </div>

            {/* Ticket Quantity Stepper */}
            <div className="flex items-center justify-between p-5 rounded-3xl bg-[#151713] border border-[#F5F3EE]/[0.08]">
              <div>
                <p className="font-display text-base font-semibold text-[#F5F3EE]">
                  Passes
                </p>
                <p className="text-xs text-[#A3A096] mt-0.5 tabular-nums">
                  {event.priceLabel} per guest
                </p>
              </div>

              <div className="flex items-center gap-3">
                <button
                  type="button"
                  onClick={() => setQuantity((q) => Math.max(1, q - 1))}
                  disabled={quantity <= 1}
                  aria-label="Decrease guest count"
                  className="w-10 h-10 rounded-xl bg-[#1F231C] border border-[#F5F3EE]/10 flex items-center justify-center text-[#F5F3EE] disabled:opacity-35 cursor-pointer"
                >
                  <Minus className="w-4 h-4" />
                </button>
                <span className="w-6 text-center font-mono tabular-nums text-base font-semibold text-[#F5F3EE]">
                  {quantity}
                </span>
                <button
                  type="button"
                  onClick={() => setQuantity((q) => Math.min(4, q + 1))}
                  disabled={quantity >= 4}
                  aria-label="Increase guest count"
                  className="w-10 h-10 rounded-xl bg-[#1F231C] border border-[#F5F3EE]/10 flex items-center justify-center text-[#F5F3EE] disabled:opacity-35 cursor-pointer"
                >
                  <Plus className="w-4 h-4" />
                </button>
              </div>
            </div>

            {/* Guest Information */}
            <div className="p-5 sm:p-6 rounded-3xl bg-[#151713] border border-[#F5F3EE]/[0.08] space-y-4">
              <h2 className="font-display text-base font-semibold text-[#F5F3EE]">
                Guest details
              </h2>

              <div>
                <label
                  htmlFor="guest-name"
                  className="block text-xs text-[#A3A096] mb-1.5"
                >
                  Full name
                </label>
                <input
                  id="guest-name"
                  type="text"
                  value={guestName}
                  onChange={(e) => setGuestName(e.target.value)}
                  className="w-full h-12 px-4 rounded-xl bg-[#0E0F0D] border border-[#F5F3EE]/10 text-sm text-[#F5F3EE] focus:border-[#C6F135]/60 focus:outline-none"
                />
              </div>

              <div>
                <label
                  htmlFor="guest-email"
                  className="block text-xs text-[#A3A096] mb-1.5"
                >
                  Email for pass preview
                </label>
                <input
                  id="guest-email"
                  type="email"
                  value={guestEmail}
                  onChange={(e) => setGuestEmail(e.target.value)}
                  className="w-full h-12 px-4 rounded-xl bg-[#0E0F0D] border border-[#F5F3EE]/10 text-sm text-[#F5F3EE] focus:border-[#C6F135]/60 focus:outline-none"
                />
              </div>

              {error && <p className="text-xs text-[#F87171]">{error}</p>}
            </div>

            {/* Summary & Confirm CTA */}
            <div className="pt-2 space-y-4">
              <div className="flex items-center justify-between px-1">
                <span className="text-sm text-[#A3A096]">
                  Total ({quantity} {quantity === 1 ? 'pass' : 'passes'})
                </span>
                <span className="font-display text-xl font-semibold text-[#F5F3EE] tabular-nums">
                  {totalLabel}
                </span>
              </div>

              <button
                type="submit"
                className="w-full h-13 rounded-2xl bg-[#C6F135] text-[#0E0F0D] font-semibold text-sm hover:bg-[#D3F759] active:scale-[0.98] transition-all cursor-pointer"
              >
                Confirm Registration
              </button>

              <p className="text-center text-xs text-[#727067]">
                UI prototype only — no payment or account is charged.
              </p>
            </div>
          </form>
        ) : (
          /* Confirmed State with Perforated Digital Ticket */
          <div className="space-y-6 animate-wl-sheet">
            <div className="text-center py-2">
              <div className="w-14 h-14 rounded-full bg-[#C6F135]/15 border border-[#C6F135]/40 text-[#C6F135] flex items-center justify-center mx-auto mb-4">
                <Check className="w-7 h-7" strokeWidth={2.2} />
              </div>
              <h1 className="font-display text-2xl sm:text-3xl font-semibold tracking-tight text-[#F5F3EE]">
                You&apos;re on the list
              </h1>
              <p className="text-sm text-[#A3A096] mt-1.5">
                Your digital pass is saved locally for {venue.name}.
              </p>
            </div>

            {/* Perforated Digital Ticket Card */}
            <article className="relative rounded-3xl bg-[#161914] border border-[#F5F3EE]/12 overflow-hidden shadow-[0_24px_60px_rgba(0,0,0,0.5)]">
              {/* Ticket Top Cover */}
              <div className="relative h-36 overflow-hidden">
                <MediaImage
                  src={event.image}
                  alt={event.title}
                  className="w-full h-full object-cover"
                />
                <div className="absolute inset-0 bg-gradient-to-t from-[#161914] via-[#161914]/40 to-transparent" />
                <div className="absolute bottom-4 left-6 right-6">
                  <p className="text-[11px] font-medium text-[#C6F135] mb-1">
                    {event.category} · {confirmed.quantity}{' '}
                    {confirmed.quantity === 1 ? 'Guest' : 'Guests'}
                  </p>
                  <h2 className="font-display text-xl font-semibold text-[#F5F3EE] leading-tight">
                    {event.shortTitle}
                  </h2>
                </div>
              </div>

              {/* Event Metadata Details */}
              <div className="px-6 pt-4 pb-6 grid grid-cols-2 gap-y-4 gap-x-4 text-sm">
                <div>
                  <p className="text-[11px] text-[#727067] mb-1 flex items-center gap-1">
                    <Calendar className="w-3 h-3" />
                    Date &amp; time
                  </p>
                  <p className="font-medium text-[#F5F3EE] text-[13px]">
                    {event.dateLabel}
                  </p>
                  <p className="font-mono tabular-nums text-xs text-[#A3A096]">
                    {event.timeRange}
                  </p>
                </div>

                <div>
                  <p className="text-[11px] text-[#727067] mb-1 flex items-center gap-1">
                    <MapPin className="w-3 h-3" />
                    Venue
                  </p>
                  <p className="font-medium text-[#F5F3EE] text-[13px]">
                    {venue.name}
                  </p>
                  <p className="text-xs text-[#A3A096] truncate">{venue.neighborhood}</p>
                </div>

                <div>
                  <p className="text-[11px] text-[#727067] mb-0.5">Guest</p>
                  <p className="font-medium text-[#F5F3EE] text-[13px] truncate">
                    {confirmed.guestName}
                  </p>
                </div>

                <div>
                  <p className="text-[11px] text-[#727067] mb-0.5">Pass ID</p>
                  <p className="font-mono tabular-nums font-medium text-[#C6F135] text-[13px]">
                    {confirmed.confirmationCode}
                  </p>
                </div>
              </div>

              {/* Perforation Divider with side cutouts */}
              <div className="relative flex items-center px-4">
                <div className="w-6 h-6 rounded-full bg-[#0E0F0D] border-r border-[#F5F3EE]/12 -ml-7 shrink-0" />
                <div className="flex-1 border-t border-dashed border-[#F5F3EE]/18 mx-2" />
                <div className="w-6 h-6 rounded-full bg-[#0E0F0D] border-l border-[#F5F3EE]/12 -mr-7 shrink-0" />
              </div>

              {/* QR Code Placeholder Section */}
              <div className="px-6 py-7 flex flex-col items-center justify-center bg-[#161914]">
                <div className="p-3 rounded-2xl bg-[#F5F3EE] shadow-md">
                  <TicketQRCode seed={confirmed.confirmationCode} />
                </div>
                <p className="mt-4 text-xs font-mono tabular-nums text-[#A3A096] tracking-wider">
                  {confirmed.confirmationCode}
                </p>
                <p className="mt-1 text-[11px] text-[#727067] text-center">
                  Sample QR placeholder for prototype demonstration
                </p>
              </div>
            </article>

            <div className="flex flex-col sm:flex-row gap-3">
              <button
                onClick={onDone}
                className="flex-1 h-12 rounded-2xl bg-[#C6F135] text-[#0E0F0D] font-semibold text-sm hover:bg-[#D3F759] transition-colors cursor-pointer"
              >
                Back to Home
              </button>
              <button
                onClick={onBack}
                className="flex-1 h-12 rounded-2xl bg-[#171915] border border-[#F5F3EE]/12 text-[#F5F3EE] font-medium text-sm hover:bg-[#22251F] transition-colors cursor-pointer"
              >
                Event Details
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};
