import React from 'react';
import { ArrowRight, Scan } from 'lucide-react';
import { BrandMark } from './BrandMark';
import { CAMERA_SCENE_IMAGE } from '../data/worldLensData';

interface SplashScreenProps {
  onEnter: () => void;
  onOpenCamera: () => void;
}

export const SplashScreen: React.FC<SplashScreenProps> = ({
  onEnter,
  onOpenCamera,
}) => {
  return (
    <main className="relative min-h-screen w-full bg-[#0E0F0D] text-[#F5F3EE] overflow-hidden flex flex-col justify-between">
      {/* Subtle architectural photography atmosphere behind dark scrim */}
      <div className="absolute inset-0 pointer-events-none">
        <img
          src={CAMERA_SCENE_IMAGE}
          alt=""
          aria-hidden="true"
          className="w-full h-full object-cover opacity-[0.18] scale-105"
        />
        <div className="absolute inset-0 bg-gradient-to-b from-[#0E0F0D]/90 via-[#0E0F0D]/75 to-[#0E0F0D]" />
        <div
          className="absolute inset-0"
          style={{
            background:
              'radial-gradient(circle at 50% 42%, rgba(198, 241, 53, 0.11) 0%, rgba(14, 15, 13, 0) 58%)',
          }}
        />
      </div>

      {/* Top quiet brand lockup */}
      <header className="relative z-10 flex items-center justify-between px-6 sm:px-10 lg:px-16 pt-8 pt-safe">
        <div className="flex items-center gap-3">
          <BrandMark size={28} />
          <span className="font-display text-lg font-semibold tracking-tight text-[#F5F3EE]">
            WorldLens
          </span>
        </div>
        <span className="text-xs text-[#A3A096] tracking-wide whitespace-nowrap">
          Daikanyama · Prototype
        </span>
      </header>

      {/* Center Minimal Visual: Physical & Digital Worlds Connecting */}
      <section className="relative z-10 flex-1 flex flex-col items-center justify-center px-6 sm:px-10 py-10 max-w-4xl mx-auto text-center">
        <div className="relative w-56 h-56 sm:w-64 sm:h-64 mb-10 flex items-center justify-center">
          <svg
            viewBox="0 0 280 280"
            className="w-full h-full"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
            aria-hidden="true"
          >
            {/* Outer subtle spatial horizon ring */}
            <circle
              cx="140"
              cy="140"
              r="124"
              stroke="#F5F3EE"
              strokeOpacity="0.09"
              strokeWidth="1"
              strokeDasharray="3 7"
            />
            {/* Physical architectural isometric diamond */}
            <polygon
              points="140,56 224,140 140,224 56,140"
              stroke="#F5F3EE"
              strokeOpacity="0.22"
              strokeWidth="1"
            />
            {/* Tilted digital orbit plane */}
            <ellipse
              cx="140"
              cy="140"
              rx="108"
              ry="48"
              transform="rotate(-18 140 140)"
              stroke="#C6F135"
              strokeOpacity="0.48"
              strokeWidth="1.25"
              className="animate-wl-ring origin-center"
            />
            {/* Second intersecting orbital plane */}
            <ellipse
              cx="140"
              cy="140"
              rx="108"
              ry="48"
              transform="rotate(34 140 140)"
              stroke="#F5F3EE"
              strokeOpacity="0.24"
              strokeWidth="1"
            />
            {/* Corner reticle anchors */}
            <path
              d="M96 108V98H106M174 98H184V108M184 172V182H174M106 182H96V172"
              stroke="#F5F3EE"
              strokeOpacity="0.65"
              strokeWidth="1.5"
              strokeLinecap="round"
            />
            {/* Physical node coordinates along orbits */}
            <circle cx="59" cy="166" r="3" fill="#F5F3EE" fillOpacity="0.85" />
            <circle cx="215" cy="112" r="3.5" fill="#C6F135" />
            <circle cx="177" cy="197" r="2.5" fill="#F5F3EE" fillOpacity="0.65" />
            {/* Central luminous WorldLens core */}
            <circle
              cx="140"
              cy="140"
              r="24"
              fill="#171A14"
              stroke="#F5F3EE"
              strokeOpacity="0.25"
              strokeWidth="1"
            />
            <circle cx="140" cy="140" r="8" fill="#C6F135" />
          </svg>
        </div>

        <h1 className="font-display text-[clamp(2.4rem,6vw,4.5rem)] font-semibold tracking-[-0.03em] leading-[1.03] text-[#F5F3EE] max-w-2xl">
          Point your camera.
          <span className="block text-[#C6F135] mt-1">Discover what&apos;s next.</span>
        </h1>

        <p className="mt-6 text-[15px] sm:text-base text-[#A3A096] max-w-lg leading-relaxed">
          See the gatherings, screenings, exhibitions, and late-hour sessions
          unfolding right now inside the cafes, cinemas, studios, and campuses
          around you.
        </p>

        <div className="mt-10 flex flex-col sm:flex-row items-stretch sm:items-center justify-center gap-3 w-full max-w-md sm:max-w-none">
          <button
            onClick={onEnter}
            className="h-12 sm:h-13 px-7 rounded-2xl bg-[#C6F135] text-[#0E0F0D] font-semibold text-sm flex items-center justify-center gap-2 hover:bg-[#D3F759] active:scale-[0.98] transition-all duration-150 cursor-pointer whitespace-nowrap"
          >
            <span>Explore Nearby</span>
            <ArrowRight className="w-4 h-4" strokeWidth={2.2} />
          </button>
          <button
            onClick={onOpenCamera}
            className="h-12 sm:h-13 px-7 rounded-2xl bg-[#1A1D17] text-[#F5F3EE] border border-[#F5F3EE]/12 font-medium text-sm flex items-center justify-center gap-2 hover:bg-[#23271F] active:scale-[0.98] transition-all duration-150 cursor-pointer whitespace-nowrap"
          >
            <Scan className="w-4 h-4 text-[#C6F135]" strokeWidth={2} />
            <span>Open WorldLens View</span>
          </button>
        </div>
      </section>

      {/* Quiet bottom editorial footer */}
      <footer className="relative z-10 flex flex-wrap items-center justify-center gap-x-6 gap-y-2 px-6 pb-8 pb-safe text-xs text-[#727067]">
        <span>Cafes &amp; Roasteries</span>
        <span aria-hidden="true">·</span>
        <span>Independent Cinemas</span>
        <span aria-hidden="true">·</span>
        <span>Design Campuses</span>
        <span aria-hidden="true">·</span>
        <span>Creative Offices</span>
      </footer>
    </main>
  );
};
