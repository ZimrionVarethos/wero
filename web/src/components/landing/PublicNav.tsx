import Image from "next/image";
import Link from "next/link";
import ThemeToggle from "@/components/ThemeToggle";

export type PublicNavKey = "beranda" | "kabar" | "peta" | "belajar";

export function WeroCompassSvg({
  size = 24,
  className = "",
}: {
  size?: number;
  className?: string;
}) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      aria-hidden="true"
      className={className}
    >
      <circle
        cx="12"
        cy="12"
        r="9.25"
        stroke="currentColor"
        strokeWidth="1.9"
      />
      <g transform="rotate(45 12 12)">
        <path
          d="M12 6.3L14.2 12H9.8L12 6.3Z"
          fill="currentColor"
          stroke="currentColor"
          strokeWidth="1.3"
          strokeLinejoin="round"
        />
        <path
          d="M12 17.7L9.8 12H14.2L12 17.7Z"
          stroke="currentColor"
          strokeWidth="1.3"
          strokeLinejoin="round"
        />
      </g>
    </svg>
  );
}

export function WeroAndroidSvg({
  size = 24,
  className = "",
}: {
  size?: number;
  className?: string;
}) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      aria-hidden="true"
      className={className}
    >
      <path
        d="M7.6 8.2L6.1 5.7M16.4 8.2L17.9 5.7"
        stroke="currentColor"
        strokeWidth="1.8"
        strokeLinecap="round"
      />
      <path
        d="M5.5 14.2C5.5 10.61 8.41 7.7 12 7.7C15.59 7.7 18.5 10.61 18.5 14.2V15.4C18.5 16.06 17.96 16.6 17.3 16.6H6.7C6.04 16.6 5.5 16.06 5.5 15.4V14.2Z"
        stroke="currentColor"
        strokeWidth="1.8"
        strokeLinejoin="round"
      />
      <circle cx="9.5" cy="12.2" r="1.05" fill="currentColor" />
      <circle cx="14.5" cy="12.2" r="1.05" fill="currentColor" />
      <path
        d="M8.5 16.8V19.2M15.5 16.8V19.2"
        stroke="currentColor"
        strokeWidth="1.8"
        strokeLinecap="round"
      />
    </svg>
  );
}

export function DownloadAndroidCapsuleLink({
  href,
  label = "Download",
}: {
  href: string;
  label?: string;
}) {
  return (
    <a
      href={href}
      download
      aria-label={`${label} Android APK`}
      className="wero-mulai-btn group"
    >
      <span className="wero-mulai-pill">{label}</span>
      <span className="wero-mulai-compass" aria-hidden="true">
        <WeroAndroidSvg size={24} />
      </span>
    </a>
  );
}

const NAV_ITEMS: { key: PublicNavKey; label: string; href: string }[] = [
  { key: "beranda", label: "Beranda", href: "/" },
  { key: "kabar", label: "Kabar Merapi", href: "/pantauan" },
  { key: "peta", label: "Peta Bantuan", href: "/#peta-bantuan" },
  { key: "belajar", label: "Belajar", href: "/belajar" },
];

export default function PublicNav({
  active,
  variant = "light",
}: {
  active?: PublicNavKey;
  variant?: "hero" | "light";
}) {
  const isHero = variant === "hero";

  return (
    <header
      className={`public-header ${isHero ? "public-header-hero" : "public-header-light"} mx-auto flex w-full max-w-[1280px] flex-col gap-3 px-4 sm:px-8 md:flex-row md:items-center md:justify-between ${
        isHero ? "pt-4 sm:pt-7" : "py-4 sm:py-6"
      }`}
    >
      <div className="public-header-brand flex items-center justify-between gap-3">
        <Link
          href="/"
          aria-label="Beranda Wero"
          className={`inline-flex items-center rounded-lg focus-visible:outline-2 focus-visible:outline-offset-4 ${
            isHero
              ? "focus-visible:outline-white"
              : "focus-visible:outline-focus"
          }`}
        >
          {isHero ? (
            <Image
              src="/logo-wero-white.png"
              width={132}
              height={41}
              priority
              alt="Wero"
              className="h-8 w-auto sm:h-10 md:h-11"
            />
          ) : (<span className="theme-brand-logo">
            <Image
              src="/logo-wero.png"
              width={118}
              height={48}
              priority
              alt="Wero"
              className="theme-logo-day h-8 w-auto sm:h-10"
            />
            <Image src="/logo-wero-white.png" width={132} height={41} alt="Wero" className="theme-logo-night h-8 w-auto sm:h-10" />
          </span>)}
        </Link>

        <Link
          href="/admin/login"
          className={`inline-flex min-h-[36px] items-center rounded-full border px-3.5 text-xs font-semibold transition-colors md:hidden ${
            isHero
              ? "border-white/35 bg-[#071B2B]/55 text-white hover:bg-[#071B2B]/80"
              : "border-navy bg-surface text-navy hover:bg-canvas"
          }`}
        >
          Portal Petugas
        </Link>
      </div>

      <div className="public-nav-actions">
      <nav
        aria-label="Navigasi utama"
        className="grid w-full grid-cols-4 items-center gap-1 rounded-full border-[1.5px] border-navy bg-surface p-1 shadow-[0_3px_0_#10263D] md:inline-flex md:w-auto md:p-1.5"
      >
        {NAV_ITEMS.map((item) => {
          const isCurrent = active === item.key;
          return (
            <Link
              key={item.key}
              href={item.href}
              aria-current={isCurrent ? "page" : undefined}
              className={`inline-flex min-h-[40px] items-center justify-center whitespace-nowrap rounded-full px-2 text-center text-[12.5px] font-semibold transition-colors focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus sm:min-h-[42px] sm:px-4 sm:text-[14.5px] md:px-5 ${
                isCurrent
                  ? "bg-primary text-on-primary"
                  : "text-ink hover:bg-canvas"
              }`}
            >
              {item.label}
            </Link>
          );
        })}
      </nav>
      <ThemeToggle onHero={isHero} />
      </div>
    </header>
  );
}
