"use client";

import { useEffect, useRef, useState } from "react";
import { ExternalLink, RotateCcw, Smartphone } from "lucide-react";
import styles from "./PhoneMockup.module.css";

interface PhoneMockupProps {
  className?: string;
  initialRoute?: string;
}

interface MobileBuild {
  id: string;
  builtAt: string | null;
}

const destinations = [
  { label: "Layar Pembuka", path: "/" },
  { label: "Masuk", path: "/login" },
  { label: "Kabar MAGMA", path: "/magma" },
  { label: "Peta Bantuan", path: "/evacuation" },
  { label: "Video Mitigasi", path: "/video-mitigasi" },
  { label: "Belajar", path: "/belajar/gunung-api" },
  { label: "Kerabat", path: "/family" },
] as const;

export default function PhoneMockup({
  className = "",
  initialRoute,
}: PhoneMockupProps) {
  const requestedRoute = initialRoute === "/volcano-tour" ? "/video-mitigasi" : initialRoute;
  const validInitial =
    requestedRoute && destinations.some((d) => d.path === requestedRoute)
      ? requestedRoute
      : destinations[0].path;

  const [route, setRoute] = useState<string>(validInitial);
  const [build, setBuild] = useState<MobileBuild | null>(null);
  const [revision, setRevision] = useState(0);
  const [status, setStatus] = useState<"loading" | "ready" | "error">(
    "loading",
  );
  const [documentLoaded, setDocumentLoaded] = useState(false);
  const [width, setWidth] = useState(320);
  const screen = useRef<HTMLDivElement>(null);
  const frame = useRef<HTMLIFrameElement>(null);

  useEffect(() => {
    const controller = new AbortController();
    fetch("/app/build-info.json", {
      cache: "no-store",
      signal: controller.signal,
    })
      .then(async (response) => {
        if (!response.ok) throw Error("Build metadata unavailable");
        const value = await response.json();
        if (typeof value.id !== "string" || !/^[a-f0-9]{12}$/.test(value.id)) {
          throw Error("Invalid build metadata");
        }
        setBuild({
          id: value.id,
          builtAt: typeof value.builtAt === "string" ? value.builtAt : null,
        });
      })
      .catch(() => {
        if (!controller.signal.aborted) {
          setBuild({ id: "bundled", builtAt: null });
        }
      });
    return () => controller.abort();
  }, []);

  useEffect(() => {
    const target = screen.current;
    if (!target) return;
    const observer = new ResizeObserver(([entry]) =>
      setWidth(entry.contentRect.width),
    );
    observer.observe(target);
    return () => observer.disconnect();
  }, []);

  useEffect(() => {
    const receive = (event: MessageEvent) => {
      if (
        event.origin !== window.location.origin ||
        event.source !== frame.current?.contentWindow
      ) {
        return;
      }
      if (event.data?.type !== "wero-mobile-state") return;
      if (event.data.state === "ready" || event.data.state === "error") {
        setStatus(event.data.state);
      }
    };
    window.addEventListener("message", receive);
    return () => window.removeEventListener("message", receive);
  }, []);

  useEffect(() => {
    if (!documentLoaded || status !== "loading") return;
    const timer = window.setTimeout(() => setStatus("error"), 45000);
    return () => window.clearTimeout(timer);
  }, [documentLoaded, status, revision, route]);

  function navigate(path: string) {
    setStatus("loading");
    setDocumentLoaded(false);
    setRoute(path);
    setRevision((value) => value + 1);
  }

  const source = `/app/index.html?build=${build?.id ?? "bundled"}&reload=${revision}&demo=1#${route}`;
  const builtAt = build?.builtAt ? new Date(build.builtAt) : null;
  const buildLabel =
    builtAt && Number.isFinite(builtAt.getTime())
      ? new Intl.DateTimeFormat("id-ID", {
          dateStyle: "medium",
          timeStyle: "short",
          timeZone: "Asia/Jakarta",
        }).format(builtAt)
      : null;

  return (
    <div className={`${styles.demo} ${className}`}>
      <span className={styles.badge}>
        <Smartphone size={14} aria-hidden /> Aplikasi Flutter langsung
      </span>
      <nav className={styles.routes} aria-label="Pilih layar demo mobile">
        {destinations.map((destination) => (
          <button
            key={destination.path}
            type="button"
            aria-pressed={route === destination.path}
            onClick={() => navigate(destination.path)}
          >
            {destination.label}
          </button>
        ))}
      </nav>
      <div className={styles.phone}>
        <div ref={screen} className={styles.screen}>
          {build && (
            <iframe
              ref={frame}
              key={`${route}-${revision}`}
              src={source}
              loading="lazy"
              onLoad={() => {
                setDocumentLoaded(true);
                frame.current?.contentWindow?.postMessage(
                  { type: "wero-mobile-ping" },
                  window.location.origin,
                );
              }}
              onError={() => setStatus("error")}
              title="Wero Mobile: aplikasi Flutter interaktif"
              allow="geolocation"
              style={{
                width: 390,
                height: 844,
                transform: `scale(${width / 390})`,
              }}
            />
          )}
          {status !== "ready" && (
            <div className={styles.overlay} role="status" aria-live="polite">
              {status === "loading" ? (
                <>
                  <span className={styles.spinner} aria-hidden />
                  <strong>Menyiapkan Wero Mobile</strong>
                  <span>Pemuatan pertama dapat memerlukan beberapa saat.</span>
                </>
              ) : (
                <>
                  <strong>Demo belum berhasil tampil</strong>
                  <span>
                    Periksa koneksi, lalu coba lagi atau buka di tab penuh.
                  </span>
                  <button type="button" onClick={() => navigate(route)}>
                    Coba lagi
                  </button>
                  <a href={source} target="_blank" rel="noopener noreferrer">
                    Buka tab penuh
                  </a>
                </>
              )}
            </div>
          )}
        </div>
      </div>
      <div className={styles.tools}>
        <button type="button" onClick={() => navigate(route)}>
          <RotateCcw size={14} aria-hidden /> Muat ulang
        </button>
        <a href={source} target="_blank" rel="noopener noreferrer">
          <ExternalLink size={14} aria-hidden /> Tab penuh
        </a>
      </div>
      <p className={styles.note}>
        Tekan <strong>Mulai</strong> untuk membuka login. Akun demo web diisi otomatis jika tersedia;
        tekan Masuk ke Wero untuk melanjutkan, atau gunakan akunmu sendiri.
      </p>
      {buildLabel && (
        <small className={styles.version}>
          Build {build?.id} · {buildLabel} WIB
        </small>
      )}
    </div>
  );
}
