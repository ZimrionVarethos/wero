"use client";

import { useEffect, useState } from "react";
import { createPortal } from "react-dom";
import {
  Apple,
  Download,
  ExternalLink,
  HelpCircle,
  Smartphone,
  X,
} from "lucide-react";

interface IosDownloadModalProps {
  className?: string;
}

export default function IosDownloadModal({
  className = "",
}: IosDownloadModalProps) {
  const [isOpen, setIsOpen] = useState(false);
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    const timer = setTimeout(() => setMounted(true), 0);
    return () => clearTimeout(timer);
  }, []);

  useEffect(() => {
    if (isOpen) {
      document.body.style.overflow = "hidden";
    } else {
      document.body.style.overflow = "";
    }
    return () => {
      document.body.style.overflow = "";
    };
  }, [isOpen]);

  const modalContent =
    isOpen && mounted ? (
      <div
        role="dialog"
        aria-modal="true"
        className="fixed inset-0 z-[99999] flex items-center justify-center bg-[#071B2B]/75 p-4 backdrop-blur-sm"
        onClick={() => setIsOpen(false)}
      >
        <div
          className="relative my-auto flex max-h-[90vh] w-full max-w-lg flex-col rounded-[20px] border-[1.5px] border-navy bg-surface p-5 text-left shadow-[0_4px_0_#10263D] sm:p-7"
          onClick={(e) => e.stopPropagation()}
        >
          <button
            type="button"
            onClick={() => setIsOpen(false)}
            aria-label="Tutup jendela"
            className="absolute right-4 top-4 grid size-10 place-items-center rounded-full border border-line bg-canvas text-navy transition-colors hover:border-navy hover:bg-peach"
          >
            <X className="size-4" />
          </button>

          <div className="flex shrink-0 items-center gap-3.5 pr-10">
            <div className="grid size-11 shrink-0 place-items-center rounded-full border-[1.5px] border-navy bg-peach text-orange">
              <Apple className="size-5 fill-current" />
            </div>
            <div>
              <h3 className="text-lg font-bold tracking-tight text-navy sm:text-xl">
                Pasang Wero di iOS
              </h3>
              <p className="text-xs font-medium text-muted">
                Kompatibel dengan iPhone &amp; iPad (iOS 15+)
              </p>
            </div>
          </div>

          <div className="mt-5 space-y-3 overflow-y-auto pr-1">
            <div className="rounded-[20px] border border-line bg-surface p-4">
              <div className="flex items-start gap-3">
                <div className="mt-0.5 grid size-8 shrink-0 place-items-center rounded-full border border-navy bg-peach text-orange">
                  <Download className="size-4" />
                </div>
                <div className="flex-1">
                  <h4 className="text-sm font-bold text-navy">
                    1. Unduh Paket Aplikasi (.ipa)
                  </h4>
                  <p className="mt-1 text-xs leading-relaxed text-muted">
                    Unduh berkas{" "}
                    <code className="rounded bg-surface px-1.5 py-0.5 text-[11px] font-semibold text-navy border border-line">
                      Wero-iOS-unsigned.ipa
                    </code>{" "}
                    dari rilis build GitHub Actions.
                  </p>
                  <a
                    href="https://github.com/ZimrionVarethos/wero/actions"
                    target="_blank"
                    rel="noopener noreferrer"
                    className="mt-2 inline-flex items-center gap-1.5 text-xs font-bold text-orange hover:underline"
                  >
                    Buka Rilis GitHub Actions{" "}
                    <ExternalLink className="size-3" />
                  </a>
                </div>
              </div>
            </div>

            <div className="rounded-[20px] border border-line bg-surface p-4">
              <div className="flex items-start gap-3">
                <div className="mt-0.5 grid size-8 shrink-0 place-items-center rounded-full border border-navy bg-surface text-navy">
                  <Smartphone className="size-4" />
                </div>
                <div className="flex-1">
                  <h4 className="text-sm font-bold text-navy">
                    2. Pasang via Sideloadly / AltStore
                  </h4>
                  <p className="mt-1 text-xs leading-relaxed text-muted">
                    Buka <strong>Sideloadly</strong> di PC/Mac, gunakan Apple ID
                    Anda, lalu pasang berkas IPA ke iPhone tanpa jailbreak.
                  </p>
                </div>
              </div>
            </div>

            <div className="rounded-[20px] border border-line bg-surface p-4">
              <div className="flex items-start gap-3">
                <div className="mt-0.5 grid size-8 shrink-0 place-items-center rounded-full border border-navy bg-peach text-orange">
                  <HelpCircle className="size-4" />
                </div>
                <div className="flex-1">
                  <h4 className="text-sm font-bold text-navy">
                    3. Jalankan Instan via Safari (PWA)
                  </h4>
                  <p className="mt-1 text-xs leading-relaxed text-muted">
                    Di Safari iPhone: tekan tombol <strong>Bagikan</strong> lalu
                    pilih <strong>&quot;Tambahkan ke Layar Utama&quot;</strong>.
                  </p>
                </div>
              </div>
            </div>
          </div>

          <div className="mt-5 flex shrink-0 flex-col-reverse items-center justify-end gap-2.5 border-t border-line pt-4 sm:flex-row">
            <button
              type="button"
              onClick={() => setIsOpen(false)}
              className="min-h-[46px] w-full rounded-full border border-navy bg-surface px-5 text-sm font-semibold text-navy transition-colors hover:bg-canvas sm:w-auto"
            >
              Tutup
            </button>
            <a
              href="https://github.com/ZimrionVarethos/wero/actions"
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex min-h-[46px] w-full items-center justify-center gap-2 rounded-full bg-primary px-5 text-sm font-semibold text-on-primary shadow-[0_2px_0_#071B2B] transition-colors hover:bg-[var(--primary-hover)] sm:w-auto"
            >
              <Apple className="size-4 fill-current" />
              <span>Unduh File IPA</span>
            </a>
          </div>
        </div>
      </div>
    ) : null;

  return (
    <>
      <button
        type="button"
        onClick={() => setIsOpen(true)}
        className={`inline-flex min-h-[48px] items-center justify-center gap-2 rounded-full border border-navy bg-surface px-5 text-[15px] font-semibold text-navy transition-colors hover:bg-peach focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus ${className}`}
        aria-label="Unduh Wero untuk perangkat Apple iOS"
      >
        <Apple className="size-4 fill-current" aria-hidden />
        <span>Pasang di iOS</span>
      </button>

      {modalContent ? createPortal(modalContent, document.body) : null}
    </>
  );
}
