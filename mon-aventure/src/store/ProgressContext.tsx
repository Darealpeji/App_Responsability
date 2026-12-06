import React, { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { AVATARS, DEFAULT_PROFILE, DemoReward, REWARDS, WORLDS, levelKey } from '../data/demo';

export type LevelState = 'locked' | 'available' | 'completed';

export interface ProfileState {
  name: string;
  avatarId: string;
}

export interface PreferencesState {
  music: boolean;
  sfx: boolean;
}

export interface ProgressState {
  starsByLevel: Record<string, number>;
  profile: ProfileState;
  prefs: PreferencesState;
  unlockedRewardIds: string[];
}

/**
 * Couche de persistance abstraite.
 * L'implémentation de démonstration est en mémoire : remplacer
 * DemoProgressRepository par un stockage local (AsyncStorage)
 * ou un backend sans toucher aux écrans.
 */
export interface ProgressRepository {
  load(): Promise<ProgressState>;
  save(state: ProgressState): Promise<void>;
}

const initialState: ProgressState = {
  starsByLevel: {},
  profile: { name: DEFAULT_PROFILE.name, avatarId: DEFAULT_PROFILE.avatarId },
  prefs: { music: true, sfx: true },
  unlockedRewardIds: [],
};

export class DemoProgressRepository implements ProgressRepository {
  private state: ProgressState = initialState;

  async load(): Promise<ProgressState> {
    return this.state;
  }

  async save(state: ProgressState): Promise<void> {
    this.state = state;
  }
}

interface ProgressContextValue {
  state: ProgressState;
  loading: boolean;
  totalStars: number;
  completedLevels: number;
  levelState: (worldId: string, levelId: string, index: number) => LevelState;
  starsFor: (worldId: string, levelId: string) => number;
  worldStars: (worldId: string) => { earned: number; max: number };
  completeLevel: (worldId: string, levelId: string, stars: number) => string[];
  unlockedRewards: (DemoReward & { obtained: boolean })[];
  newRewardIds: string[];
  clearNewRewards: () => void;
  setProfileName: (name: string) => void;
  setAvatar: (avatarId: string) => void;
  toggleMusic: () => void;
  toggleSfx: () => void;
  resetProgress: () => void;
}

const ProgressContext = createContext<ProgressContextValue | null>(null);

export function ProgressProvider({
  repository,
  children,
}: {
  repository?: ProgressRepository;
  children: React.ReactNode;
}) {
  const repo = useMemo(() => repository ?? new DemoProgressRepository(), [repository]);
  const [state, setState] = useState<ProgressState>(initialState);
  const [loading, setLoading] = useState(true);
  const [newRewardIds, setNewRewardIds] = useState<string[]>([]);

  useEffect(() => {
    let mounted = true;
    repo.load().then((loaded) => {
      if (mounted) {
        setState(loaded);
        setLoading(false);
      }
    });
    return () => {
      mounted = false;
    };
  }, [repo]);

  const persist = useCallback(
    (next: ProgressState) => {
      setState(next);
      void repo.save(next);
    },
    [repo]
  );

  const totalStars = useMemo(
    () => Object.values(state.starsByLevel).reduce((sum, n) => sum + n, 0),
    [state.starsByLevel]
  );

  const completedLevels = useMemo(
    () => Object.values(state.starsByLevel).filter((n) => n > 0).length,
    [state.starsByLevel]
  );

  const starsFor = useCallback(
    (worldId: string, levelId: string) => state.starsByLevel[levelKey(worldId, levelId)] ?? 0,
    [state.starsByLevel]
  );

  const levelState = useCallback(
    (worldId: string, levelId: string, index: number): LevelState => {
      if (starsFor(worldId, levelId) > 0) return 'completed';
      if (index === 0) return 'available';
      const world = WORLDS.find((w) => w.id === worldId);
      const previous = world?.levels[index - 1];
      if (previous && starsFor(worldId, previous.id) > 0) return 'available';
      return 'locked';
    },
    [starsFor]
  );

  const worldStars = useCallback(
    (worldId: string) => {
      const world = WORLDS.find((w) => w.id === worldId);
      const max = (world?.levels.length ?? 0) * 3;
      const earned = (world?.levels ?? []).reduce(
        (sum, level) => sum + starsFor(worldId, level.id),
        0
      );
      return { earned, max };
    },
    [starsFor]
  );

  const computeUnlocked = useCallback((next: ProgressState) => {
    const stars = Object.values(next.starsByLevel).reduce((sum, n) => sum + n, 0);
    const done = Object.values(next.starsByLevel).filter((n) => n > 0).length;
    const perWorld = WORLDS.map((w) => ({
      world: w,
      done: w.levels.filter((l) => (next.starsByLevel[levelKey(w.id, l.id)] ?? 0) > 0).length,
    }));
    const ids: string[] = [];
    if (done >= 1) ids.push('premier-pas');
    if (done >= 3) ids.push('explorateur');
    if (stars >= 10) ids.push('ami-des-etoiles');
    const prairie = perWorld.find((p) => p.world.id === 'prairie-des-nuages');
    if (prairie && prairie.done === prairie.world.levels.length) ids.push('champion-prairie');
    if (done >= 8) ids.push('chercheur-de-tresor');
    if (stars >= 20) ids.push('eclair-de-genie');
    if (perWorld.every((p) => p.done >= 1)) ids.push('coeur-vaillant');
    if (perWorld.every((p) => p.done === p.world.levels.length)) ids.push('roi-de-l-aventure');
    return ids;
  }, []);

  const completeLevel = useCallback(
    (worldId: string, levelId: string, stars: number): string[] => {
      const clamped = Math.max(1, Math.min(3, Math.round(stars)));
      const next: ProgressState = {
        ...state,
        starsByLevel: { ...state.starsByLevel, [levelKey(worldId, levelId)]: clamped },
      };
      const unlocked = computeUnlocked(next);
      const fresh = unlocked.filter((id) => !state.unlockedRewardIds.includes(id));
      next.unlockedRewardIds = unlocked;
      persist(next);
      setNewRewardIds(fresh);
      return fresh;
    },
    [state, computeUnlocked, persist]
  );

  const unlockedRewards = useMemo(
    () => REWARDS.map((r) => ({ ...r, obtained: state.unlockedRewardIds.includes(r.id) })),
    [state.unlockedRewardIds]
  );

  const setProfileName = useCallback(
    (name: string) => {
      const trimmed = name.trim().slice(0, 16);
      persist({ ...state, profile: { ...state.profile, name: trimmed || DEFAULT_PROFILE.name } });
    },
    [state, persist]
  );

  const setAvatar = useCallback(
    (avatarId: string) => {
      if (!AVATARS.some((a) => a.id === avatarId)) return;
      persist({ ...state, profile: { ...state.profile, avatarId } });
    },
    [state, persist]
  );

  const toggleMusic = useCallback(() => {
    persist({ ...state, prefs: { ...state.prefs, music: !state.prefs.music } });
  }, [state, persist]);

  const toggleSfx = useCallback(() => {
    persist({ ...state, prefs: { ...state.prefs, sfx: !state.prefs.sfx } });
  }, [state, persist]);

  const resetProgress = useCallback(() => {
    persist({ ...initialState, prefs: state.prefs });
    setNewRewardIds([]);
  }, [state.prefs, persist]);

  const clearNewRewards = useCallback(() => setNewRewardIds([]), []);

  const value: ProgressContextValue = {
    state,
    loading,
    totalStars,
    completedLevels,
    levelState,
    starsFor,
    worldStars,
    completeLevel,
    unlockedRewards,
    newRewardIds,
    clearNewRewards,
    setProfileName,
    setAvatar,
    toggleMusic,
    toggleSfx,
    resetProgress,
  };

  return <ProgressContext.Provider value={value}>{children}</ProgressContext.Provider>;
}

export function useProgress(): ProgressContextValue {
  const ctx = useContext(ProgressContext);
  if (!ctx) throw new Error('useProgress doit être utilisé dans un ProgressProvider');
  return ctx;
}
