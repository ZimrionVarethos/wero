import { NextResponse } from 'next/server';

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
  const configuredToken = process.env.NEXT_PUBLIC_MAPBOX_TOKEN || '';
  const mapboxToken = process.env.MAP_PROVIDER === 'mapbox' && configuredToken.startsWith('pk.') ? configuredToken : '';
  return NextResponse.json(
    {
      success: true,
      mapboxToken,
      notificationProvider: process.env.NOTIFICATION_PROVIDER === 'fcm' ? 'fcm' : 'inbox',
      environment: process.env.NODE_ENV || 'production',
      version: '1.0.0',
    },
    {
      headers: {
        'Access-Control-Allow-Origin': '*',
        'Cache-Control': 'public, s-maxage=3600, stale-while-revalidate=86400',
      },
    }
  );
}
