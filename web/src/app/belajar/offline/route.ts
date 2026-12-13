export function GET(request: Request) {
  return Response.redirect(new URL('/about#aplikasi-warga', request.url), 307);
}
