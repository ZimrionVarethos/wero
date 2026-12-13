import { NextResponse } from 'next/server';
import { publicMapConfig } from '@/lib/public-map-config';

export async function OPTIONS() {
  return new NextResponse(null, {
    status: 204,
    headers: {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    },
  });
}

export async function GET() {
  const maps = publicMapConfig(process.env);
  return NextResponse.json(
    {
      success: true,
      ...maps,
      notificationProvider: process.env.NOTIFICATION_PROVIDER === 'fcm' ? 'fcm' : 'inbox',
      environment: process.env.NODE_ENV || 'production',
      version: '1.0.0',
    },
    {
      headers: {
        'Access-Control-Allow-Origin': '*',
        'Cache-Control': 'public, max-age=60, s-maxage=300, stale-while-revalidate=60',
      },
    }
  );
}
