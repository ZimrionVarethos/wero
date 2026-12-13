"use client";

import Image from "next/image";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useState, type FormEvent } from "react";
import {
  ArrowLeft,
  Eye,
  EyeOff,
  LoaderCircle,
  LockKeyhole,
  ShieldCheck,
} from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { Alert, Button, TextField } from "@/components/admin/ui";
import ThemeToggle from "@/components/ThemeToggle";
import "@/components/admin/admin.css";

export default function AdminLoginPage() {
  const router = useRouter();
  const [checking, setChecking] = useState(true);
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const [expired] = useState(
    () =>
      typeof window !== "undefined" &&
      new URLSearchParams(window.location.search).get("sesi") === "berakhir",
  );

  useEffect(() => {
    createClient()
      .auth.getSession()
      .then(({ data: { session } }) => {
        if (session?.user) router.replace("/admin");
        else setChecking(false);
      })
      .catch(() => setChecking(false));
  }, [router]);

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    setSubmitting(true);
    setError(null);
    const { error: authError } = await createClient().auth.signInWithPassword({
      email: email.trim(),
      password,
    });
    if (authError) {
      setError("Email atau kata sandi tidak sesuai.");
      setSubmitting(false);
      return;
    }
    router.replace("/admin");
  };

  return (
    <div className="admin-panel grid min-h-screen bg-canvas lg:grid-cols-[minmax(0,5.5fr)_minmax(0,5fr)]">
      {/* Panel visual kiri — lanskap Merapi Saat Fajar */}
      <section className="relative hidden flex-col justify-between overflow-hidden bg-navy-deep p-10 xl:p-14 lg:flex border-r-[1.5px] border-navy">
        <div className="absolute inset-0 z-0">
          <Image
            src="/merapi-fajar-web.jpg"
            alt="Ilustrasi pixel art Gunung Merapi saat fajar"
            fill
            priority
            sizes="55vw"
            className="object-cover object-center"
          />
          <div
            className="absolute inset-0 bg-gradient-to-b from-[#071B2B]/65 via-[#071B2B]/35 to-[#071B2B]/88"
            aria-hidden="true"
          />
        </div>

        <div className="relative z-10 flex items-center justify-between">
          <Link href="/" aria-label="Beranda Wero">
            <Image
              src="/logo-wero-white.png"
              alt="Wero"
              width={126}
              height={40}
              className="h-10 w-auto"
            />
          </Link>
          <span className="rounded-full border border-navy bg-peach px-3.5 py-1 text-xs font-bold uppercase tracking-wider text-navy">
            Portal Petugas &amp; Relawan
          </span>
        </div>

        <div className="relative z-10 max-w-md rounded-[20px] border-[1.5px] border-navy bg-surface p-6 shadow-[0_3px_0_#10263D]">
          <span className="inline-block rounded-full border border-navy bg-peach px-3 py-1 text-xs font-bold uppercase tracking-wider text-navy">
            Dasbor Operasi Posko
          </span>
          <h1 className="mt-3 text-2xl font-bold leading-snug tracking-tight text-navy">
            Pantau SOS dan kelola evakuasi di wilayah Anda.
          </h1>
          <ul className="mt-4 space-y-3 text-sm text-muted">
            <li className="flex items-start gap-2.5">
              <span className="mt-0.5 grid size-6 shrink-0 place-items-center rounded-full border border-navy bg-peach text-orange">
                <ShieldCheck className="size-3.5" aria-hidden />
              </span>
              <span>
                Data yang tampil dibatasi sesuai wilayah tugas akun Anda.
              </span>
            </li>
            <li className="flex items-start gap-2.5">
              <span className="mt-0.5 grid size-6 shrink-0 place-items-center rounded-full border border-navy bg-peach text-orange">
                <LockKeyhole className="size-3.5" aria-hidden />
              </span>
              <span>
                Setiap pembukaan lokasi tepat dan perubahan data tercatat di log
                audit.
              </span>
            </li>
          </ul>
        </div>

        <p className="relative z-10 text-xs font-semibold text-[#D6EEF2]">
          Hanya untuk petugas dan relawan berwenang · Wero
        </p>
      </section>

      {/* Panel kanan — formulir masuk petugas */}
      <section className="flex min-h-screen flex-col justify-between bg-canvas px-4 py-6 sm:px-10 sm:py-8">
        <div className="flex items-center justify-between gap-3">
          <Link
            href="/"
            className="inline-flex min-h-[42px] items-center gap-2 rounded-full border border-outline bg-surface px-4 text-sm font-semibold text-ink transition-colors hover:bg-canvas"
          >
            <ArrowLeft className="size-4" aria-hidden /> Kembali ke Beranda
          </Link>
          <div className="admin-theme-control"><ThemeToggle /></div>
        </div>

        {/* Banner mobile Merapi Saat Fajar */}
        <div className="relative mt-4 overflow-hidden rounded-[20px] border border-outline bg-surface p-5 text-ink shadow-[0_2px_0_var(--shadow)] lg:hidden">
          <div className="relative flex items-center justify-between gap-3">
            <Image
              src="/logo-wero.png"
              alt="Wero"
              width={104}
              height={32}
              className="theme-logo-day h-8 w-auto"
            />
            <Image src="/logo-wero-white.png" alt="Wero" width={104} height={32} className="theme-logo-night h-8 w-auto" />
            <span className="rounded-full border border-line bg-surface px-3 py-1 text-[11px] font-bold text-orange">
              Portal Petugas
            </span>
          </div>
        </div>

        <div className="mx-auto my-8 w-full max-w-md rounded-[20px] border-[1.5px] border-navy bg-surface p-6 shadow-[0_3px_0_#10263D] sm:p-8">
          <h2 className="text-2xl font-bold tracking-tight text-navy">
            Masuk sebagai petugas
          </h2>
          <p className="mt-1.5 text-sm text-muted">
            Gunakan akun yang sudah diberi peran wilayah oleh super admin.
          </p>

          {checking ? (
            <p
              role="status"
              className="mt-8 flex items-center gap-2 text-sm font-medium text-muted"
            >
              <LoaderCircle className="size-4 animate-spin" aria-hidden />{" "}
              Memeriksa sesi petugas…
            </p>
          ) : (
            <form onSubmit={submit} className="mt-6 space-y-4" noValidate>
              {expired && !error ? (
                <Alert tone="info">
                  Sesi Anda berakhir. Silakan masuk kembali.
                </Alert>
              ) : null}
              {error ? <Alert tone="error">{error}</Alert> : null}
              <TextField
                label="Email"
                type="email"
                autoComplete="username"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
              />
              <div className="relative">
                <TextField
                  label="Kata sandi"
                  type={showPassword ? "text" : "password"}
                  autoComplete="current-password"
                  required
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  className="pr-12"
                />
                <button
                  type="button"
                  onClick={() => setShowPassword((v) => !v)}
                  aria-label={
                    showPassword
                      ? "Sembunyikan kata sandi"
                      : "Tampilkan kata sandi"
                  }
                  className="absolute bottom-0 right-0 grid size-12 place-items-center text-muted hover:text-navy"
                >
                  {showPassword ? (
                    <EyeOff className="size-4" aria-hidden />
                  ) : (
                    <Eye className="size-4" aria-hidden />
                  )}
                </button>
              </div>
              <Button
                type="submit"
                variant="primary"
                className="w-full"
                loading={submitting}
                disabled={!email || !password}
              >
                Masuk ke Dasbor
              </Button>
            </form>
          )}
        </div>

        <div className="hidden lg:block" />
      </section>
    </div>
  );
}
