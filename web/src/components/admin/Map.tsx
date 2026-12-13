'use client';

import dynamic from 'next/dynamic';

export type { MapPoint } from './MapView';

export const AdminMap = dynamic(() => import('./MapView'), {
  ssr: false,
  loading: () => (
    <div className="grid h-full w-full place-items-center bg-surface text-sm text-muted" role="status">
      Memuat peta
    </div>
  ),
});

export const INDONESIA_CENTER: [number, number] = [117.5, -2.5];
