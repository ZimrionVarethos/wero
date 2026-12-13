import Image from "next/image";
import Link from "next/link";

export type PublicNavKey = "beranda" | "kabar" | "peta";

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
        stroke="#BF4305"
        strokeWidth="1.9"
      />
      <g transform="rotate(45 12 12)">
        <path
          d="M12 6.3L14.2 12H9.8L12 6.3Z"
          fill="#BF4305"
          stroke="#BF4305"
          strokeWidth="1.3"
          strokeLinejoin="round"
        />
        <path
          d="M12 17.7L9.8 12H14.2L12 17.7Z"
          stroke="#BF4305"
          strokeWidth="1.3"
          strokeLinejoin="round"
        />
      </g>
    </svg>
  );
}

export function MulaiCapsuleLink({
  href = "#demo",
  label = "Mulai",
}: {
  href?: string;
  label?: string;
}) {
  return (
    <a
      href={href}
      aria-label={label}
      className="wero-mulai-btn group"
    >
      <span className="wero-mulai-pill">{label}</span>
      <span className="wero-mulai-compass" aria-hidden="true">
        <WeroCompassSvg size={24} />
      </span>
    </a>
  );
}

const NAV_ITEMS: { key: PublicNavKey; label: string; href: string }[] = [
  { key: "beranda", label: "Beranda", href: "/" },
  { key: "kabar", label: "Kabar Merapi", href: "/pantauan" },
  { key: "peta", label: "Peta Bantuan", href: "/#peta-bantuan" },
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
      className={`mx-auto flex w-full max-w-[1280px] flex-wrap items-center justify-between gap-4 px-5 sm:px-10 ${
        isHero ? "pt-6 sm:pt-8" : "py-5"
      }`}
    >
      <Link
        href="/"
        aria-label="Beranda Wero"
        className={`inline-flex items-center rounded-lg focus-visible:outline-2 focus-visible:outline-offset-4 ${
          isHero ? "focus-visible:outline-white" : "focus-visible:outline-focus"
        }`}
      >
        {isHero ? (
          <Image
            src="/logo-wero-white.png"
            width={132}
            height={41}
            priority
            alt="Wero"
            className="h-9 w-auto sm:h-11"
          />
        ) : (
          <Image
            src="/logo-wero.png"
            width={118}
            height={48}
            priority
            alt="Wero"
            className="h-9 w-auto sm:h-10"
          />
        )}
      </Link>

      <nav
        aria-label="Navigasi utama"
        className="inline-flex flex-wrap items-center gap-1 rounded-full border-[1.5px] border-navy bg-surface p-1.5 shadow-[0_3px_0_#10263D]"
      >
        {NAV_ITEMS.map((item) => {
          const isCurrent = active === item.key;
          return (
            <Link
              key={item.key}
              href={item.href}
              aria-current={isCurrent ? "page" : undefined}
              className={`inline-flex min-h-[42px] items-center justify-center rounded-full px-4 sm:px-5 text-[14px] sm:text-[15px] font-semibold transition-colors focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus ${
                isCurrent
                  ? "bg-navy text-white"
                  : "text-navy hover:bg-canvas"
              }`}
            >
              {item.label}
            </Link>
          );
        })}
      </nav>
    </header>
  );
}
