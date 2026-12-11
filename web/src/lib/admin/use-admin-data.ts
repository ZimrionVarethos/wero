'use client';

import { useCallback, useEffect, useState } from 'react';
import { adminFetch, errorMessage } from './client';

interface State<T> {
  url: string;
  data: T | null;
  error: string | null;
  updatedAt: Date | null;
}

export function useAdminData<T>(url: string, refreshMs?: number) {
  const [state, setState] = useState<State<T>>({ url, data: null, error: null, updatedAt: null });
  const [tick, setTick] = useState(0);
  const [refreshing, setRefreshing] = useState(false);

  useEffect(() => {
    let cancelled = false;
    let running = false;
    const controller = new AbortController();
    const run = () => {
      if (running || cancelled) return;
      running = true;
      return adminFetch<T>(url, { signal: controller.signal }).then(
        (data) => {
          if (cancelled) return;
          setState({ url, data, error: null, updatedAt: new Date() });
          setRefreshing(false);
        },
        (e: unknown) => {
          if (cancelled) return;
          setState((s) => ({ url, data: s.url === url ? s.data : null, error: errorMessage(e), updatedAt: s.updatedAt }));
          setRefreshing(false);
        },
      ).finally(() => { running = false; });
    };
    void run();
    const timer = refreshMs ? setInterval(() => void run(), Math.max(3000, refreshMs)) : undefined;
    return () => {
      cancelled = true;
      controller.abort();
      if (timer) clearInterval(timer);
    };
  }, [url, tick, refreshMs]);

  const reload = useCallback(() => {
    setRefreshing(true);
    setTick((n) => n + 1);
  }, []);

  const mutate = useCallback((fn: (data: T) => T) => {
    setState((s) => (s.data === null ? s : { ...s, data: fn(s.data) }));
  }, []);

  const current = state.url === url;
  return {
    data: current ? state.data : null,
    error: current ? state.error : null,
    loading: !current || (state.data === null && state.error === null),
    updatedAt: state.updatedAt,
    refreshing,
    reload,
    mutate,
  };
}
