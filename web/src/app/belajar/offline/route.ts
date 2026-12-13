import { learningCatalog } from "@/lib/learning/content";
import { renderOfflineLearning } from "@/lib/learning/offline";

export const dynamic = "force-static";

export function GET() {
  return new Response(renderOfflineLearning(), {
    headers: {
      "Content-Type": "text/html; charset=utf-8",
      "Content-Disposition": `attachment; filename="wero-belajar-${learningCatalog.version}.html"`,
      "Cache-Control": "public, max-age=0, must-revalidate",
      "Content-Security-Policy": "default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'",
      "X-Content-Type-Options": "nosniff",
    },
  });
}
