import React, { useEffect, useState } from 'react';
import type { RegistrationRecord, ScreenId } from './types';
import { EVENTS, VENUES, getEventById, getVenueById } from './data/worldLensData';
import { NavigationChrome } from './components/NavigationChrome';
import { SplashScreen } from './components/SplashScreen';
import { HomeScreen } from './components/HomeScreen';
import { ExploreScreen } from './components/ExploreScreen';
import { WorldLensCameraScreen } from './components/WorldLensCameraScreen';
import { EventDetailsScreen } from './components/EventDetailsScreen';
import { RegistrationScreen } from './components/RegistrationScreen';
import { SavedScreen } from './components/SavedScreen';
import { ProfileScreen } from './components/ProfileScreen';

const SAVED_KEY = 'worldlens_saved_ids_v1';
const REGS_KEY = 'worldlens_registrations_v1';

export const App: React.FC = () => {
  const [screen, setScreen] = useState<ScreenId>('splash');
  const [previousScreen, setPreviousScreen] = useState<ScreenId>('home');
  const [selectedEventId, setSelectedEventId] = useState<string>(EVENTS[0].id);

  const [savedIds, setSavedIds] = useState<string[]>(() => {
    try {
      const raw = window.localStorage.getItem(SAVED_KEY);
      if (raw) return JSON.parse(raw) as string[];
    } catch {
      // ignore storage errors
    }
    return ['late-hours-vinyl', 'nocturne-makers-market'];
  });

  const [registrations, setRegistrations] = useState<RegistrationRecord[]>(() => {
    try {
      const raw = window.localStorage.getItem(REGS_KEY);
      if (raw) return JSON.parse(raw) as RegistrationRecord[];
    } catch {
      // ignore storage errors
    }
    return [];
  });

  useEffect(() => {
    try {
      window.localStorage.setItem(SAVED_KEY, JSON.stringify(savedIds));
    } catch {
      // ignore storage errors
    }
  }, [savedIds]);

  useEffect(() => {
    try {
      window.localStorage.setItem(REGS_KEY, JSON.stringify(registrations));
    } catch {
      // ignore storage errors
    }
  }, [registrations]);

  const navigate = (next: ScreenId) => {
    if (next !== screen && screen !== 'splash') {
      setPreviousScreen(screen);
    }
    setScreen(next);
    window.scrollTo({ top: 0, behavior: 'instant' as ScrollBehavior });
  };

  const handleToggleSave = (eventId: string) => {
    setSavedIds((prev) =>
      prev.includes(eventId)
        ? prev.filter((id) => id !== eventId)
        : [...prev, eventId]
    );
  };

  const handleSelectEvent = (eventId: string) => {
    setSelectedEventId(eventId);
    if (screen !== 'event_details' && screen !== 'registration') {
      setPreviousScreen(screen === 'camera' ? 'home' : screen);
    }
    setScreen('event_details');
    window.scrollTo({ top: 0, behavior: 'instant' as ScrollBehavior });
  };

  const handleViewTicket = (eventId: string) => {
    setSelectedEventId(eventId);
    setPreviousScreen(screen === 'registration' ? 'home' : screen);
    setScreen('registration');
    window.scrollTo({ top: 0, behavior: 'instant' as ScrollBehavior });
  };

  const handleConfirmRegistration = (record: RegistrationRecord) => {
    setRegistrations((prev) => {
      const filtered = prev.filter((r) => r.eventId !== record.eventId);
      return [record, ...filtered];
    });
  };

  const activeEvent = getEventById(selectedEventId);
  const activeVenue = getVenueById(activeEvent.venueId);
  const activeRegistration = registrations.find(
    (r) => r.eventId === activeEvent.id
  );

  if (screen === 'splash') {
    return (
      <SplashScreen
        onEnter={() => navigate('home')}
        onOpenCamera={() => navigate('camera')}
      />
    );
  }

  const showChrome =
    screen !== 'camera' &&
    screen !== 'event_details' &&
    screen !== 'registration';

  return (
    <div className="min-h-screen bg-[#0E0F0D] text-[#F5F3EE]">
      {showChrome && (
        <NavigationChrome
          activeScreen={screen}
          onNavigate={navigate}
          savedCount={savedIds.length}
          registeredCount={registrations.length}
        />
      )}

      {/* Main Content Area offset on desktop when left navigation rail is visible */}
      <main className={showChrome ? 'lg:pl-[236px]' : ''}>
        {screen === 'home' && (
          <HomeScreen
            events={EVENTS}
            savedIds={savedIds}
            onToggleSave={handleToggleSave}
            onSelectEvent={handleSelectEvent}
            onOpenCamera={() => navigate('camera')}
            onOpenExplore={() => navigate('explore')}
          />
        )}

        {screen === 'explore' && (
          <ExploreScreen
            venues={VENUES}
            events={EVENTS}
            onSelectEvent={handleSelectEvent}
            onOpenCamera={() => navigate('camera')}
          />
        )}

        {screen === 'saved' && (
          <SavedScreen
            events={EVENTS}
            savedIds={savedIds}
            registrations={registrations}
            onToggleSave={handleToggleSave}
            onSelectEvent={handleSelectEvent}
            onViewTicket={handleViewTicket}
            onExploreHome={() => navigate('home')}
          />
        )}

        {screen === 'profile' && (
          <ProfileScreen
            savedCount={savedIds.length}
            registrations={registrations}
            events={EVENTS}
            onViewTicket={handleViewTicket}
            onReplaySplash={() => setScreen('splash')}
            onOpenCamera={() => navigate('camera')}
          />
        )}

        {screen === 'event_details' && (
          <EventDetailsScreen
            event={activeEvent}
            venue={activeVenue}
            isSaved={savedIds.includes(activeEvent.id)}
            existingRegistration={activeRegistration}
            onToggleSave={() => handleToggleSave(activeEvent.id)}
            onBack={() =>
              setScreen(
                previousScreen === 'splash' || previousScreen === 'camera'
                  ? 'home'
                  : previousScreen
              )
            }
            onRegister={() => setScreen('registration')}
            onOpenCamera={() => navigate('camera')}
            onOpenExplore={() => navigate('explore')}
          />
        )}

        {screen === 'registration' && (
          <RegistrationScreen
            event={activeEvent}
            venue={activeVenue}
            existingRegistration={activeRegistration}
            onBack={() => setScreen('event_details')}
            onConfirm={handleConfirmRegistration}
            onDone={() => navigate('home')}
          />
        )}
      </main>

      {/* Full-Screen Signature WorldLens Camera View */}
      {screen === 'camera' && (
        <WorldLensCameraScreen
          venues={VENUES}
          events={EVENTS}
          savedIds={savedIds}
          onToggleSave={handleToggleSave}
          onSelectEvent={handleSelectEvent}
          onClose={() =>
            setScreen(
              previousScreen === 'camera' || previousScreen === 'splash'
                ? 'home'
                : previousScreen
            )
          }
        />
      )}
    </div>
  );
};

export default App;
