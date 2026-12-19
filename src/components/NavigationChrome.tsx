import React from 'react';
import { Bookmark, Compass, Home, Scan, User } from 'lucide-react';
import type { ScreenId } from '../types';
import { BrandMark } from './BrandMark';

interface NavigationChromeProps {
  activeScreen: ScreenId;
  onNavigate: (screen: ScreenId) => void;
  savedCount: number;
  registeredCount: number;
}

interface NavItem {
  id: ScreenId;
  label: string;
  icon: React.ComponentType<{ className?: string; strokeWidth?: number }>;
  isLens?: boolean;
}

const NAV_ITEMS: NavItem[] = [
  { id: 'home', label: 'Home', icon: Home },
  { id: 'explore', label: 'Explore', icon: Compass },
  { id: 'camera', label: 'WorldLens', icon: Scan, isLens: true },
  { id: 'saved', label: 'Saved', icon: Bookmark },
  { id: 'profile', label: 'Profile', icon: User },
];

export const NavigationChrome: React.FC<NavigationChromeProps> = ({
  activeScreen,
  onNavigate,
  savedCount,
  registeredCount,
}) => {
  const effectiveActive: ScreenId =
    activeScreen === 'event_details' || activeScreen === 'registration'
      ? 'home'
      : activeScreen;

  return (
    <>
      {/* Desktop Left Navigation Rail */}
      <aside
        className="hidden lg:flex lg:flex-col lg:fixed lg:inset-y-0 lg:left-0 lg:w-[236px] bg-[#111310] border-r border-[#F5F3EE]/[0.07] px-5 py-7 z-40"
        aria-label="Primary navigation"
      >
        <button
          onClick={() => onNavigate('splash')}
          className="flex items-center gap-3 text-left px-2 mb-10 group cursor-pointer"
          title="View Splash Screen"
        >
          <BrandMark
            size={28}
            className="transition-transform duration-200 group-hover:scale-105 shrink-0"
          />
          <span className="font-display text-[19px] font-semibold tracking-tight text-[#F5F3EE] whitespace-nowrap">
            WorldLens
          </span>
        </button>

        <nav className="flex flex-col gap-1.5 flex-1">
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            const isActive = effectiveActive === item.id;

            if (item.isLens) {
              return (
                <button
                  key={item.id}
                  onClick={() => onNavigate(item.id)}
                  className="my-3 flex items-center gap-3 px-4 py-3 rounded-2xl bg-[#C6F135] text-[#0E0F0D] font-semibold text-sm hover:bg-[#D3F759] active:scale-[0.98] transition-all duration-150 cursor-pointer whitespace-nowrap"
                >
                  <Icon className="w-[18px] h-[18px] shrink-0" strokeWidth={2.2} />
                  <span>Open WorldLens</span>
                </button>
              );
            }

            return (
              <button
                key={item.id}
                onClick={() => onNavigate(item.id)}
                className={`flex items-center justify-between px-3 py-2.5 rounded-xl text-sm font-medium transition-colors duration-150 cursor-pointer whitespace-nowrap ${
                  isActive
                    ? 'bg-[#1D201A] text-[#F5F3EE]'
                    : 'text-[#A3A096] hover:text-[#F5F3EE] hover:bg-[#171915]'
                }`}
              >
                <span className="flex items-center gap-3">
                  <Icon
                    className={`w-[18px] h-[18px] shrink-0 ${
                      isActive ? 'text-[#C6F135]' : 'text-[#A3A096]'
                    }`}
                    strokeWidth={isActive ? 2.1 : 1.75}
                  />
                  <span>{item.label}</span>
                </span>
                {item.id === 'saved' && savedCount > 0 && (
                  <span className="font-mono tabular-nums text-[11px] text-[#A3A096]">
                    {savedCount}
                  </span>
                )}
                {item.id === 'profile' && registeredCount > 0 && (
                  <span className="font-mono tabular-nums text-[11px] text-[#C6F135]">
                    {registeredCount}
                  </span>
                )}
              </button>
            );
          })}
        </nav>

        <div className="pt-5 border-t border-[#F5F3EE]/[0.07] px-2">
          <p className="text-xs text-[#727067] leading-relaxed">
            Interactive spatial discovery prototype. Sample venue data shown.
          </p>
        </div>
      </aside>

      {/* Mobile Fixed Bottom Navigation Bar */}
      <nav
        className="lg:hidden fixed bottom-0 left-0 right-0 z-40 bg-[#121410]/92 backdrop-blur-xl border-t border-[#F5F3EE]/[0.08] pb-safe"
        aria-label="Mobile navigation"
      >
        <div className="grid grid-cols-5 items-center h-16 px-1 max-w-lg mx-auto">
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            const isActive = effectiveActive === item.id;

            if (item.isLens) {
              return (
                <button
                  key={item.id}
                  onClick={() => onNavigate(item.id)}
                  className="flex flex-col items-center justify-center min-h-[48px] group cursor-pointer"
                  aria-label="Open WorldLens camera preview"
                >
                  <span className="flex items-center justify-center w-11 h-11 rounded-2xl bg-[#C6F135] text-[#0E0F0D] shadow-[0_6px_20px_rgba(198,241,53,0.28)] group-active:scale-95 transition-transform duration-150">
                    <Icon className="w-5 h-5" strokeWidth={2.2} />
                  </span>
                  <span className="text-[10px] font-medium tracking-tight text-[#C6F135] mt-0.5 whitespace-nowrap">
                    {item.label}
                  </span>
                </button>
              );
            }

            return (
              <button
                key={item.id}
                onClick={() => onNavigate(item.id)}
                className="flex flex-col items-center justify-center min-h-[48px] relative cursor-pointer active:scale-95 transition-transform duration-150"
                aria-current={isActive ? 'page' : undefined}
              >
                <Icon
                  className={`w-[20px] h-[20px] transition-colors ${
                    isActive ? 'text-[#C6F135]' : 'text-[#8C8A80]'
                  }`}
                  strokeWidth={isActive ? 2.2 : 1.7}
                />
                <span
                  className={`text-[10px] font-medium tracking-tight mt-1 whitespace-nowrap ${
                    isActive ? 'text-[#F5F3EE]' : 'text-[#8C8A80]'
                  }`}
                >
                  {item.label}
                </span>
              </button>
            );
          })}
        </div>
      </nav>
    </>
  );
};
