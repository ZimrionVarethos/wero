import { NextResponse } from 'next/server';
import { mobileVideoConfig } from '@/lib/youtube';

const headers = {
  'Access-Control-Allow-Origin': '*',
  'Cache-Control': 'public, max-age=60, s-maxage=300',
};

export async function GET() {
  return NextResponse.json(
    { success: true, video: mobileVideoConfig(process.env.YT_MOBILE_URL) },
    { headers },
  );
}
