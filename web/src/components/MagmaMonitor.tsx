"use client";

import { useEffect, useMemo, useState } from "react";
import Link from "next/link";
import {
  AlertTriangle,
  CheckCircle2,
  Clock,
  ExternalLink,
  Info,
  Megaphone,
  Mountain,
  OctagonAlert,
  RefreshCw,
  ShieldCheck,
} from "lucide-react";
import type {
  MagmaEnvelope,
  Volcano,
  VolcanoReport,
} from "@/lib/magma/types";
import { MAGMA_DISCLAIMER, MAGMA_SOURCE } from "@/lib/magma/types";

function LevelBadge({
  level,
  label,
}: {
  level: number;
  label: string;
}) {
  const meta =
    level >= 4
      ? {
          cls: "bg-[#FFEBEE] text-[#C62828] border-[#C62828]/35",
          Icon: OctagonAlert,
        }
      : level === 3
        ? {
            cls: "bg-[#FFF3E0] text-[#D84315] border-[#D84315]/35",
            Icon: AlertTriangle,
          }
        : level === 2
          ? {
              cls: "bg-[#FFF8E1] text-[#8D5300] border-[#B26A00]/35",
              Icon: Info,
            }
          : {
              cls: "bg-[#E8F5E9] text-[#2E7D32] border-[#2E7D32]/35",
              Icon: ShieldCheck,
            };

  const Icon = meta.Icon;
  return (
    <span
      className={`inline-flex items-center gap-1.5 rounded-full border px-3 py-1 text-xs font-bold ${meta.cls}`}
    >
      <Icon className="size-3.5 shrink-0" aria-hidden="true" />
      <span>{label}</span>
    </span>
  );
}

function formatWib(iso: string) {
  const parsed = new Date(iso);
  if (!Number.isFinite(parsed.getTime())) return iso;
  return `${parsed.toLocaleString("id-ID", {
    dateStyle: "medium",
    timeStyle: "short",
    timeZone: "Asia/Jakarta",
  })} WIB`;
}

export default function MagmaMonitor({
  showBroadcast = false,
  headingLevel = 'h1',
}: {
  showBroadcast?: boolean;
  headingLevel?: 'h1' | 'h2';
}) {
  const Heading = headingLevel;
  const [catalog, setCatalog] = useState<MagmaEnvelope<Volcano[]> | null>(null);
  const [reports, setReports] = useState<MagmaEnvelope<VolcanoReport[]> | null>(
    null,
  );
  const [code, setCode] = useState("");
  const [catalogError, setCatalogError] = useState("");
  const [reportError, setReportError] = useState("");
  const [loadingCatalog, setLoadingCatalog] = useState(true);
  const [loadingReports, setLoadingReports] = useState(false);
  const [revision, setRevision] = useState(0);

  function selectVolcano(nextCode: string) {
    setCode(nextCode);
    setReports(null);
    setReportError("");
    setLoadingReports(Boolean(nextCode));
  }

  function refreshAll() {
    setCatalogError("");
    setReportError("");
    setLoadingCatalog(true);
    if (code) setLoadingReports(true);
    setRevision((value) => value + 1);
  }

  useEffect(() => {
    const controller = new AbortController();
    fetch("/api/magma/volcanoes", { signal: controller.signal })
      .then(async (response) => {
        const json = await response.json();
        if (!response.ok) throw Error(json.error || "Unavailable");
        return json as MagmaEnvelope<Volcano[]>;
      })
      .then((envelope) => {
        setCatalog(envelope);
        setCode((prev) => {
          if (prev) return prev;
          const requested = new URLSearchParams(window.location.search).get("gunung")?.toUpperCase();
          const preferred = envelope.data.find((item) => item.code === (requested || "MER"));
          if (preferred) {
            setLoadingReports(true);
            return preferred.code;
          }
          return prev;
        });
      })
      .catch((err) => {
        if (err.name !== "AbortError") {
          setCatalogError(
            "Pantauan belum tersedia. Periksa koneksi atau konfigurasi sinkronisasi server.",
          );
        }
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoadingCatalog(false);
      });
    return () => controller.abort();
  }, [revision]);

  useEffect(() => {
    if (!code) return;
    const controller = new AbortController();
    fetch(`/api/magma/reports/${encodeURIComponent(code)}`, {
      signal: controller.signal,
    })
      .then(async (response) => {
        const json = await response.json();
        if (!response.ok) throw Error(json.error || "Unavailable");
        return json as MagmaEnvelope<VolcanoReport[]>;
      })
      .then((envelope) => {
        setReports(envelope);
      })
      .catch((err) => {
        if (err.name !== "AbortError") {
          setReportError("Laporan aktivitas untuk gunung ini belum tersedia.");
        }
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoadingReports(false);
      });
    return () => controller.abort();
  }, [code, revision]);

  const selectedVolcano = useMemo(
    () => catalog?.data.find((item) => item.code === code) ?? null,
    [catalog, code],
  );

  const quickPicks = useMemo(() => {
    if (!catalog) return [];
    const merapi = catalog.data.filter((item) => item.code === "MER");
    const elevated = catalog.data
      .filter((item) => item.code !== "MER")
      .slice(0, 5);
    return [...merapi, ...elevated];
  }, [catalog]);

  return (
    <div className="space-y-5">
      {/* Header & kontrol muat ulang */}
      <section className="rounded-[20px] border-[1.5px] border-navy bg-surface p-5 sm:p-6 shadow-[0_3px_0_#10263D]">
        <div className="flex flex-wrap items-start justify-between gap-4">
          <div className="flex items-start gap-3.5">
            <span className="grid size-11 shrink-0 place-items-center rounded-full border border-navy bg-peach text-orange">
              <Mountain className="size-5" aria-hidden="true" />
            </span>
            <div>
              <span className="text-xs font-bold tracking-wider text-muted uppercase">
                Sumber Resmi · PVMBG
              </span>
              <Heading className="mt-0.5 text-2xl font-bold tracking-tight text-navy">
                Pantauan Gunung Api MAGMA
              </Heading>
              <p className="mt-1 text-sm leading-relaxed text-muted">
                {MAGMA_SOURCE}. {MAGMA_DISCLAIMER}
              </p>
            </div>
          </div>

          <button
            type="button"
            onClick={refreshAll}
            className="inline-flex min-h-[44px] w-full sm:w-auto items-center justify-center gap-2 rounded-full border border-navy bg-surface px-4 py-2 text-sm font-semibold text-navy transition-colors hover:bg-peach focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus"
          >
            <RefreshCw
              className={`size-4 ${loadingCatalog || loadingReports ? "animate-spin" : ""}`}
              aria-hidden="true"
            />
            Muat ulang salinan server
          </button>
        </div>

        {catalogError && (
          <div
            role="alert"
            className="mt-4 flex items-start gap-2.5 rounded-2xl border border-orange/40 bg-surface p-4 text-sm font-medium text-navy"
          >
            <AlertTriangle
              className="mt-0.5 size-4 shrink-0 text-orange"
              aria-hidden="true"
            />
            <div className="flex-1">
              <p>{catalogError}</p>
            </div>
          </div>
        )}

        {loadingCatalog && !catalog && !catalogError && (
          <p role="status" className="mt-4 text-sm font-medium text-muted">
            Memuat katalog gunung pantauan…
          </p>
        )}

        {catalog && (
          <div className="mt-5 space-y-4 border-t border-line pt-4">
            <div className="flex flex-wrap items-center gap-2 text-xs font-semibold text-muted">
              <Clock className="size-3.5 text-navy" aria-hidden="true" />
              <span>
                {catalog.stale
                  ? "Data tersimpan · pembaruan terbaru belum terkonfirmasi."
                  : "Sinkronisasi katalog tersedia."}{" "}
                Terakhir disinkronkan: {formatWib(catalog.fetchedAt)}
              </span>
            </div>

            {quickPicks.length > 0 && (
              <div className="flex flex-wrap items-center gap-2">
                {quickPicks.map((item) => {
                  const active = item.code === code;
                  return (
                    <button
                      key={item.code}
                      type="button"
                      aria-pressed={active}
                      onClick={() => selectVolcano(item.code)}
                      className={`inline-flex min-h-[40px] items-center gap-1.5 rounded-full border px-3.5 py-1.5 text-xs font-bold transition-colors focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus ${
                        active
                          ? "border-primary bg-primary text-on-primary"
                          : "border-line bg-surface text-ink hover:border-outline"
                      }`}
                    >
                      {active && (
                        <CheckCircle2
                          className="size-3.5 text-peach"
                          aria-hidden="true"
                        />
                      )}
                      <span>{item.name}</span>
                    </button>
                  );
                })}
              </div>
            )}

            <div className="grid gap-4 sm:grid-cols-[1fr_auto] sm:items-end">
              <div>
                <label
                  htmlFor="magma-volcano-select"
                  className="mb-1.5 block text-sm font-semibold text-navy"
                >
                  Pilih gunung dari katalog ({catalog.data.length} gunung)
                </label>
                <select
                  id="magma-volcano-select"
                  value={code}
                  onChange={(event) => selectVolcano(event.target.value)}
                  className="min-h-[48px] w-full rounded-2xl border border-line bg-surface px-4 text-sm font-medium text-navy outline-none focus:border-focus focus:ring-2 focus:ring-focus/20"
                >
                  <option value="">Pilih gunung pantauan</option>
                  {catalog.data.map((item) => (
                    <option key={item.code} value={item.code}>
                      {item.name} · {item.activityLabel}
                    </option>
                  ))}
                </select>
              </div>

              {selectedVolcano && (
                <div className="flex flex-col items-start gap-1 sm:items-end">
                  <LevelBadge
                    level={selectedVolcano.activityLevel}
                    label={selectedVolcano.activityLabel}
                  />
                  <span className="text-xs text-muted">
                    Berlaku sejak:{" "}
                    {selectedVolcano.statusSince || "waktu sumber belum tersedia"}
                  </span>
                </div>
              )}
            </div>

            <p className="text-xs text-muted">
              Status resmi hanya dibaca dari MAGMA. Pesan petugas posko disimpan
              sebagai informasi pendamping yang terpisah.
            </p>
          </div>
        )}
      </section>

      {/* Daftar Laporan Aktivitas */}
      {loadingReports && (
        <div
          role="status"
          className="rounded-[20px] border border-line bg-surface p-5 text-sm font-medium text-muted"
        >
          Memuat laporan aktivitas gunung api…
        </div>
      )}

      {reportError && (
        <div
          role="alert"
          className="rounded-[20px] border border-orange/40 bg-surface p-5 text-sm font-medium text-navy"
        >
          {reportError}
        </div>
      )}

      {reports && !loadingReports && (
        <section className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2 px-1 text-xs font-semibold text-muted">
            <span>
              {reports.stale
                ? "Salinan laporan tersimpan · pembaruan belum terkonfirmasi."
                : "Salinan laporan MAGMA terbaru."}
            </span>
            <span>Sinkronisasi: {formatWib(reports.fetchedAt)}</span>
          </div>

          {reports.data.length === 0 ? (
            <div className="rounded-[20px] border border-line bg-surface p-6 text-sm text-muted">
              Belum ada laporan aktivitas yang tersimpan untuk gunung ini.
            </div>
          ) : (
            reports.data.map((report) => (
              <article
                key={report.id}
                className="space-y-4 rounded-[20px] border border-line bg-surface p-5 sm:p-6"
              >
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div>
                    <h2 className="text-lg font-bold text-navy sm:text-xl">
                      {report.title}
                    </h2>
                    <p className="mt-1 text-xs font-semibold text-muted">
                      Tanggal publikasi laporan: {report.publishedAt}
                    </p>
                  </div>
                  <LevelBadge
                    level={report.activityLevel}
                    label={report.activityLabel}
                  />
                </div>

                {report.visual && (
                  <div className="rounded-2xl border border-line bg-surface p-4">
                    <h3 className="text-xs font-bold tracking-wider text-navy uppercase">
                      Pengamatan Visual &amp; Aktivitas
                    </h3>
                    <p className="mt-1.5 whitespace-pre-wrap text-sm leading-relaxed text-navy">
                      {report.visual}
                    </p>
                  </div>
                )}

                {report.recommendation && (
                  <div className="rounded-2xl border border-line border-l-4 border-l-orange bg-surface p-4">
                    <h3 className="text-xs font-bold tracking-wider text-navy uppercase">
                      Rekomendasi Resmi Sumber
                    </h3>
                    <p className="mt-1.5 whitespace-pre-wrap text-sm leading-relaxed text-navy">
                      {report.recommendation}
                    </p>
                  </div>
                )}

                <div className="flex flex-wrap items-center justify-between gap-3 border-t border-line pt-3 text-xs text-muted">
                  <span>
                    {MAGMA_SOURCE}. {MAGMA_DISCLAIMER}
                  </span>
                  <div className="flex flex-wrap items-center gap-3">
                    {report.sourceUrl && (
                      <a
                        href={report.sourceUrl}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex min-h-[40px] items-center gap-1.5 rounded-full border border-navy bg-surface px-4 py-1.5 text-xs font-bold text-navy hover:bg-canvas"
                      >
                        Baca laporan asli
                        <ExternalLink className="size-3.5" aria-hidden="true" />
                      </a>
                    )}
                    <Link
                      href="/demo?route=/belajar/gunung-api"
                      className="inline-flex min-h-[40px] items-center rounded-full border border-navy bg-peach px-4 py-1.5 text-xs font-bold text-navy"
                    >
                      Belajar mitigasi di aplikasi
                    </Link>
                    {showBroadcast && (
                      <Link
                        href={`/admin/siaran?magma=${encodeURIComponent(report.id)}`}
                        className="inline-flex min-h-[40px] items-center gap-1.5 rounded-full bg-navy px-4 py-1.5 text-xs font-bold text-white hover:bg-[#173554]"
                      >
                        <Megaphone className="size-3.5" aria-hidden="true" />
                        Buat pesan pendamping petugas
                      </Link>
                    )}
                  </div>
                </div>
              </article>
            ))
          )}
        </section>
      )}
    </div>
  );
}
