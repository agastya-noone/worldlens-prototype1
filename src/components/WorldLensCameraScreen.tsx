import React, { useMemo, useState } from 'react';
import {
  ArrowRight,
  Bookmark,
  Grid3X3,
  Layers,
  MapPin,
  Scan,
  X,
} from 'lucide-react';
import type { Venue, WorldLensEvent } from '../types';
import { CAMERA_SCENE_IMAGE, formatDistance } from '../data/worldLensData';
import { MediaImage } from './MediaImage';

interface WorldLensCameraScreenProps {
  venues: Venue[];
  events: WorldLensEvent[];
  savedIds: string[];
  onToggleSave: (eventId: string) => void;
  onSelectEvent: (eventId: string) => void;
  onClose: () => void;
}

export const WorldLensCameraScreen: React.FC<WorldLensCameraScreenProps> = ({
  venues,
  events,
  savedIds,
  onToggleSave,
  onSelectEvent,
  onClose,
}) => {
  const spatialVenues = useMemo(
    () =>
      venues.filter(
        (v) => typeof v.cameraX === 'number' && typeof v.cameraY === 'number'
      ),
    [venues]
  );

  const [onlyHappeningNow, setOnlyHappeningNow] = useState(false);
  const [showGrid, setShowGrid] = useState(false);
  const [zoomLevel, setZoomLevel] = useState<'1x' | '1.2x'>('1x');
  const [selectedVenueId, setSelectedVenueId] = useState<string>(
    spatialVenues[0]?.id ?? venues[0].id
  );
  const [sweepKey, setSweepKey] = useState(0);
  const [isSweeping, setIsSweeping] = useState(false);

  const visibleVenues = useMemo(() => {
    if (!onlyHappeningNow) return spatialVenues;
    return spatialVenues.filter((v) =>
      events.some((e) => e.venueId === v.id && e.status === 'happening_now')
    );
  }, [spatialVenues, events, onlyHappeningNow]);

  const activeVenue =
    visibleVenues.find((v) => v.id === selectedVenueId) ?? visibleVenues[0];

  const activeEvent = activeVenue
    ? events.find((e) => e.venueId === activeVenue.id)
    : undefined;

  const isSaved = activeEvent ? savedIds.includes(activeEvent.id) : false;

  const handleScanCycle = () => {
    setIsSweeping(true);
    setSweepKey((k) => k + 1);
    if (visibleVenues.length > 1 && activeVenue) {
      const idx = visibleVenues.findIndex((v) => v.id === activeVenue.id);
      const next = visibleVenues[(idx + 1) % visibleVenues.length];
      setSelectedVenueId(next.id);
    }
    window.setTimeout(() => setIsSweeping(false), 900);
  };

  return (
    <div
      className="fixed inset-0 z-50 bg-[#080907] text-[#F5F3EE] overflow-hidden select-none"
      role="dialog"
      aria-label="WorldLens spatial camera preview"
    >
      {/* Full-screen Twilight Street Backdrop */}
      <div
        className={`absolute inset-0 transition-transform duration-500 ease-out ${
          zoomLevel === '1.2x' ? 'scale-[1.18]' : 'scale-100'
        }`}
      >
        <img
          src={CAMERA_SCENE_IMAGE}
          alt="Twilight architectural street scene preview with cafe, cinema, and gallery pavilion"
          className="w-full h-full object-cover object-center"
        />
        {/* Measured atmospheric vignette for effortless overlay legibility */}
        <div className="absolute inset-0 bg-gradient-to-b from-[#080907]/72 via-transparent to-[#080907]/88 pointer-events-none" />
        <div
          className="absolute inset-0 pointer-events-none"
          style={{
            background:
              'radial-gradient(ellipse at center, transparent 40%, rgba(8,9,7,0.52) 100%)',
          }}
        />
      </div>

      {/* Subtle Optional Rule-of-Thirds Framing Grid */}
      {showGrid && (
        <div className="absolute inset-0 pointer-events-none z-10" aria-hidden="true">
          <div className="absolute top-1/3 left-0 right-0 h-px bg-[#F5F3EE]/[0.14]" />
          <div className="absolute top-2/3 left-0 right-0 h-px bg-[#F5F3EE]/[0.14]" />
          <div className="absolute left-1/3 top-0 bottom-0 w-px bg-[#F5F3EE]/[0.14]" />
          <div className="absolute left-2/3 top-0 bottom-0 w-px bg-[#F5F3EE]/[0.14]" />
        </div>
      )}

      {/* Minimal Viewfinder Corner Brackets */}
      <div
        className="absolute inset-4 sm:inset-8 pointer-events-none z-10"
        aria-hidden="true"
      >
        <span className="absolute top-0 left-0 w-6 h-6 border-t border-l border-[#F5F3EE]/45 rounded-tl-md" />
        <span className="absolute top-0 right-0 w-6 h-6 border-t border-r border-[#F5F3EE]/45 rounded-tr-md" />
        <span className="absolute bottom-0 left-0 w-6 h-6 border-b border-l border-[#F5F3EE]/35 rounded-bl-md" />
        <span className="absolute bottom-0 right-0 w-6 h-6 border-b border-r border-[#F5F3EE]/35 rounded-br-md" />
      </div>

      {/* Subtle Optical Sweep Overlay (triggered on shutter/scan tap) */}
      {isSweeping && (
        <div
          key={sweepKey}
          className="absolute inset-x-0 top-0 h-1/3 bg-gradient-to-b from-transparent via-[#C6F135]/18 to-[#C6F135]/4 border-b border-[#C6F135]/45 pointer-events-none z-10 animate-wl-scan"
          aria-hidden="true"
        />
      )}

      {/* Quiet Center Crosshair Reticle */}
      <div
        className="absolute left-1/2 top-1/2 -translate-x-1/2 -translate-y-1/2 pointer-events-none z-10 opacity-40"
        aria-hidden="true"
      >
        <svg width="36" height="36" viewBox="0 0 36 36" fill="none">
          <path d="M18 6V12M18 24V30M6 18H12M24 18H30" stroke="#F5F3EE" strokeWidth="1" />
          <circle cx="18" cy="18" r="1.5" fill="#C6F135" />
        </svg>
      </div>

      {/* Top HUD Controls Bar */}
      <header className="relative z-30 flex items-center justify-between px-5 sm:px-8 pt-6 pt-safe">
        <button
          onClick={onClose}
          aria-label="Close WorldLens view"
          className="w-11 h-11 rounded-full bg-[#0E0F0D]/70 backdrop-blur-xl border border-[#F5F3EE]/15 flex items-center justify-center text-[#F5F3EE] hover:bg-[#1B1F18] transition-colors cursor-pointer"
        >
          <X className="w-5 h-5" strokeWidth={1.9} />
        </button>

        {/* Honest, minimal spatial preview label */}
        <div className="flex flex-col items-center">
          <span className="font-display text-sm font-semibold tracking-tight text-[#F5F3EE]">
            WorldLens
          </span>
          <span className="text-[11px] text-[#C6F135]/90 tracking-wide">
            Simulated street preview
          </span>
        </div>

        <button
          onClick={() => setShowGrid((g) => !g)}
          aria-label="Toggle framing grid"
          aria-pressed={showGrid}
          className={`w-11 h-11 rounded-full backdrop-blur-xl border flex items-center justify-center transition-colors cursor-pointer ${
            showGrid
              ? 'bg-[#C6F135] text-[#0E0F0D] border-[#C6F135]'
              : 'bg-[#0E0F0D]/70 text-[#F5F3EE] border-[#F5F3EE]/15 hover:bg-[#1B1F18]'
          }`}
        >
          <Grid3X3 className="w-[18px] h-[18px]" strokeWidth={1.8} />
        </button>
      </header>

      {/* Spatial AR-Style Venue Markers */}
      <div className="absolute inset-0 z-20 pointer-events-none">
        {visibleVenues.map((venue, index) => {
          const isSelected = activeVenue?.id === venue.id;
          const venueEvent = events.find((e) => e.venueId === venue.id);
          const isNow = venueEvent?.status === 'happening_now';
          const depthScale =
            venue.cameraDepth === 'far'
              ? 'scale-[0.88] opacity-85'
              : venue.cameraDepth === 'mid'
              ? 'scale-95'
              : 'scale-100';

          // Smart side alignment for attached desktop preview cards so they never overflow
          const cardSideClass =
            (venue.cameraX ?? 50) > 62 ? 'right-full mr-3.5' : 'left-full ml-3.5';

          // Vertical stagger so markers along the horizon line breathe cleanly
          const stemHeight =
            index === 0 ? 'h-10' : index === 1 ? 'h-16' : index === 2 ? 'h-12' : 'h-20';

          return (
            <div
              key={venue.id}
              className="absolute -translate-x-1/2 -translate-y-full pointer-events-auto transition-all duration-300"
              style={{
                left: `${venue.cameraX}%`,
                top: `${venue.cameraY}%`,
              }}
            >
              <div
                className={`relative flex flex-col items-center ${depthScale} ${
                  isSelected ? 'z-30' : 'z-10'
                }`}
              >
                {/* Floating Spatial Marker Label */}
                <button
                  onClick={() => setSelectedVenueId(venue.id)}
                  className={`group flex items-center gap-2.5 px-3 py-2 rounded-2xl backdrop-blur-xl border transition-all duration-200 cursor-pointer whitespace-nowrap shadow-[0_10px_30px_rgba(0,0,0,0.45)] ${
                    isSelected
                      ? 'bg-[#11140E]/92 border-[#C6F135] scale-105'
                      : 'bg-[#0E0F0D]/72 border-[#F5F3EE]/18 hover:border-[#F5F3EE]/40'
                  }`}
                >
                  <span
                    className={`w-2 h-2 rounded-full shrink-0 ${
                      isNow ? 'bg-[#C6F135]' : 'bg-[#F5F3EE]/60'
                    }`}
                    aria-hidden="true"
                  />
                  <span className="text-left">
                    <span className="block font-display text-[12px] sm:text-[13px] font-semibold text-[#F5F3EE] leading-tight">
                      {venue.name}
                    </span>
                    <span className="block text-[10px] sm:text-[11px] font-mono tabular-nums text-[#C9C6BC] leading-tight mt-0.5">
                      {formatDistance(venue.distanceMeters)} · {venue.category}
                    </span>
                  </span>
                </button>

                {/* Attached Desktop Spatial Event Preview Card */}
                {isSelected && venueEvent && (
                  <div
                    className={`hidden md:block absolute top-0 ${cardSideClass} w-[256px] rounded-2xl bg-[#11140E]/92 backdrop-blur-2xl border border-[#F5F3EE]/15 overflow-hidden shadow-[0_20px_50px_rgba(0,0,0,0.6)] animate-wl-fade`}
                  >
                    <div className="relative h-24 overflow-hidden">
                      <MediaImage
                        src={venueEvent.image}
                        alt={venueEvent.title}
                        className="w-full h-full object-cover"
                      />
                      <div className="absolute inset-0 bg-gradient-to-t from-[#11140E] via-transparent to-transparent" />
                      <button
                        type="button"
                        onClick={() => onToggleSave(venueEvent.id)}
                        aria-label={isSaved ? 'Remove bookmark' : 'Save event'}
                        className="absolute top-2 right-2 w-8 h-8 rounded-full bg-[#0E0F0D]/70 backdrop-blur-md flex items-center justify-center text-[#F5F3EE] cursor-pointer"
                      >
                        <Bookmark
                          className={`w-3.5 h-3.5 ${
                            isSaved ? 'fill-[#C6F135] text-[#C6F135]' : ''
                          }`}
                        />
                      </button>
                    </div>
                    <div className="p-3.5">
                      <p
                        className={`text-[10px] font-medium mb-1 ${
                          venueEvent.status === 'happening_now'
                            ? 'text-[#C6F135]'
                            : 'text-[#A3A096]'
                        }`}
                      >
                        {venueEvent.status === 'happening_now'
                          ? `Happening now · ${venueEvent.timeRange}`
                          : `${venueEvent.dateLabel} · ${venueEvent.timeRange}`}
                      </p>
                      <p className="font-display text-sm font-semibold text-[#F5F3EE] leading-snug line-clamp-2">
                        {venueEvent.title}
                      </p>
                      <button
                        onClick={() => onSelectEvent(venueEvent.id)}
                        className="mt-3 w-full h-9 rounded-xl bg-[#C6F135] text-[#0E0F0D] text-xs font-semibold flex items-center justify-center gap-1.5 hover:bg-[#D3F759] transition-colors cursor-pointer"
                      >
                        <span>View Event</span>
                        <ArrowRight className="w-3.5 h-3.5" strokeWidth={2.2} />
                      </button>
                    </div>
                  </div>
                )}

                {/* Vertical Spatial Leader Hairline */}
                <div
                  className={`w-px ${stemHeight} transition-colors ${
                    isSelected
                      ? 'bg-gradient-to-b from-[#C6F135] to-[#C6F135]/20'
                      : 'bg-gradient-to-b from-[#F5F3EE]/55 to-transparent'
                  }`}
                />

                {/* Grounded Anchor Point */}
                <div
                  className={`w-3 h-3 rounded-full border transition-all ${
                    isSelected
                      ? 'bg-[#C6F135] border-[#0E0F0D] shadow-[0_0_0_6px_rgba(198,241,53,0.22)]'
                      : 'bg-[#F5F3EE]/80 border-[#0E0F0D]'
                  }`}
                />
              </div>
            </div>
          );
        })}
      </div>

      {/* Bottom Interactive Dock & Mobile Attached Event Preview Card */}
      <footer className="absolute bottom-0 inset-x-0 z-30 px-4 sm:px-8 pb-6 pb-safe">
        <div className="max-w-xl mx-auto flex flex-col gap-3.5">
          {/* Mobile Attached Event Preview Card for Active Marker */}
          {activeVenue && activeEvent && (
            <div className="md:hidden rounded-3xl bg-[#121510]/90 backdrop-blur-2xl border border-[#F5F3EE]/14 p-3 flex items-center gap-3.5 shadow-[0_18px_48px_rgba(0,0,0,0.65)] animate-wl-sheet">
              <div
                onClick={() => onSelectEvent(activeEvent.id)}
                className="w-20 h-20 rounded-2xl overflow-hidden shrink-0 cursor-pointer"
              >
                <MediaImage
                  src={activeEvent.image}
                  alt={activeEvent.title}
                  className="w-full h-full object-cover"
                />
              </div>
              <div
                onClick={() => onSelectEvent(activeEvent.id)}
                className="flex-1 min-w-0 cursor-pointer"
              >
                <p
                  className={`text-[11px] font-medium truncate ${
                    activeEvent.status === 'happening_now'
                      ? 'text-[#C6F135]'
                      : 'text-[#A3A096]'
                  }`}
                >
                  {activeEvent.status === 'happening_now'
                    ? 'Happening now'
                    : activeEvent.dateLabel}{' '}
                  ·{' '}
                  <span className="font-mono tabular-nums">
                    {formatDistance(activeVenue.distanceMeters)}
                  </span>
                </p>
                <h2 className="font-display text-[15px] font-semibold text-[#F5F3EE] truncate mt-0.5">
                  {activeEvent.shortTitle}
                </h2>
                <p className="text-xs text-[#A3A096] flex items-center gap-1 truncate mt-0.5">
                  <MapPin className="w-3 h-3 shrink-0" />
                  <span className="truncate">{activeVenue.name}</span>
                </p>
              </div>
              <button
                onClick={() => onSelectEvent(activeEvent.id)}
                aria-label={`Open ${activeEvent.title}`}
                className="w-11 h-11 rounded-2xl bg-[#C6F135] text-[#0E0F0D] flex items-center justify-center shrink-0 cursor-pointer active:scale-95 transition-transform"
              >
                <ArrowRight className="w-5 h-5" strokeWidth={2.2} />
              </button>
            </div>
          )}

          {/* Camera Controls Bar */}
          <div className="flex items-center justify-between px-4 py-2.5 rounded-3xl bg-[#0E0F0D]/72 backdrop-blur-2xl border border-[#F5F3EE]/12">
            {/* Layer Filter (All vs Now) */}
            <button
              onClick={() => {
                const next = !onlyHappeningNow;
                setOnlyHappeningNow(next);
                if (next && visibleVenues[0]) {
                  setSelectedVenueId(visibleVenues[0].id);
                }
              }}
              className={`h-11 px-3.5 rounded-2xl flex items-center gap-2 text-xs font-medium transition-colors cursor-pointer whitespace-nowrap ${
                onlyHappeningNow
                  ? 'bg-[#C6F135]/18 text-[#C6F135] border border-[#C6F135]/40'
                  : 'text-[#D7D4CC] hover:text-[#F5F3EE]'
              }`}
              aria-pressed={onlyHappeningNow}
            >
              <Layers className="w-4 h-4 shrink-0" strokeWidth={1.9} />
              <span>{onlyHappeningNow ? 'Now only' : 'All venues'}</span>
            </button>

            {/* Primary Shutter / Cycle Focus Trigger */}
            <button
              onClick={handleScanCycle}
              aria-label="Scan and focus next nearby venue marker"
              className="relative w-16 h-16 rounded-full border-2 border-[#F5F3EE]/85 p-1.5 flex items-center justify-center cursor-pointer active:scale-95 transition-transform group"
            >
              <span className="w-full h-full rounded-full bg-[#C6F135] flex items-center justify-center text-[#0E0F0D] group-hover:bg-[#D3F759] transition-colors">
                <Scan className="w-6 h-6" strokeWidth={2.1} />
              </span>
            </button>

            {/* Zoom Framing Toggle */}
            <button
              onClick={() => setZoomLevel((z) => (z === '1x' ? '1.2x' : '1x'))}
              className="h-11 min-w-[76px] px-3.5 rounded-2xl flex items-center justify-center font-mono tabular-nums text-xs font-medium text-[#D7D4CC] hover:text-[#F5F3EE] bg-[#1A1D17]/70 border border-[#F5F3EE]/10 cursor-pointer"
              aria-label="Toggle camera framing zoom"
            >
              {zoomLevel}
            </button>
          </div>
        </div>
      </footer>
    </div>
  );
};
