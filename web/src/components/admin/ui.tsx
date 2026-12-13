"use client";

import {
  CheckCircle2,
  CircleAlert,
  CircleDashed,
  Info,
  LoaderCircle,
  OctagonAlert,
  ShieldCheck,
  Siren,
  TriangleAlert,
  UserRoundCheck,
  X,
  type LucideIcon,
} from "lucide-react";
import {
  useEffect,
  useId,
  useRef,
  useState,
  type ButtonHTMLAttributes,
  type InputHTMLAttributes,
  type ReactNode,
  type SelectHTMLAttributes,
  type TextareaHTMLAttributes,
} from "react";
import { SOS_STATUS_LABEL } from "@/lib/admin/format";
import type { Severity, SosStatus } from "@/lib/admin/types";

export const SEVERITY_STYLE: Record<
  Severity,
  { className: string; Icon: LucideIcon }
> = {
  AWAS: { className: "bg-awas text-white", Icon: OctagonAlert },
  SIAGA: { className: "bg-siaga text-white", Icon: TriangleAlert },
  WASPADA: {
    className: "bg-[#FFF8E1] text-[#8D5300] border border-[#B26A00]/40",
    Icon: CircleAlert,
  },
  AMAN: { className: "bg-aman text-white", Icon: ShieldCheck },
  INFO: { className: "bg-info text-white", Icon: Info },
};

export function SeverityBadge({ level }: { level: Severity }) {
  const s = SEVERITY_STYLE[level] ?? SEVERITY_STYLE.INFO;
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-bold tracking-wide ${s.className}`}
    >
      <s.Icon className="size-3.5" aria-hidden />
      {level}
    </span>
  );
}

const SOS_STYLE: Record<SosStatus, { className: string; Icon: LucideIcon }> = {
  ACTIVE: { className: "bg-awas/10 text-awas ring-awas/30", Icon: Siren },
  CLAIMED: {
    className: "bg-info/10 text-info ring-info/30",
    Icon: UserRoundCheck,
  },
  RESOLVED: {
    className: "bg-aman/10 text-aman ring-aman/30",
    Icon: CheckCircle2,
  },
  CANCELLED: {
    className: "bg-canvas text-muted ring-line",
    Icon: CircleDashed,
  },
  EXPIRED: {
    className: "bg-canvas text-muted ring-line",
    Icon: CircleDashed,
  },
};

export function SosStatusPill({ status }: { status: SosStatus }) {
  const s = SOS_STYLE[status];
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-semibold ring-1 ring-inset ${s.className}`}
    >
      <s.Icon className="size-3.5" aria-hidden />
      {SOS_STATUS_LABEL[status]}
    </span>
  );
}

export function PageHeader({
  title,
  description,
  actions,
}: {
  title: string;
  description?: ReactNode;
  actions?: ReactNode;
}) {
  return (
    <div className="admin-page-header mb-6 flex flex-wrap items-end justify-between gap-4 rounded-[20px] border border-outline bg-surface p-5 sm:p-6">
      <div className="min-w-0">
        <h1 className="text-2xl font-bold tracking-tight text-navy">{title}</h1>
        {description ? (
          <p className="mt-1 max-w-3xl text-sm text-muted">{description}</p>
        ) : null}
      </div>
      {actions ? (
        <div className="flex flex-wrap items-center gap-2">{actions}</div>
      ) : null}
    </div>
  );
}

export function Card({
  children,
  className = "",
  as: Tag = "section",
}: {
  children: ReactNode;
  className?: string;
  as?: "section" | "div" | "aside";
}) {
  return (
    <Tag
      className={`admin-card rounded-[20px] border border-outline bg-surface shadow-[0_2px_0_var(--shadow)] ${className}`}
    >
      {children}
    </Tag>
  );
}

export function CardHeader({
  title,
  actions,
  description,
}: {
  title: string;
  actions?: ReactNode;
  description?: string;
}) {
  return (
    <div className="admin-card-header flex flex-wrap items-center justify-between gap-3 border-b border-line bg-surface px-5 py-4">
      <div>
        <h2 className="text-[17px] font-bold text-navy">{title}</h2>
        {description ? (
          <p className="mt-0.5 text-xs text-muted">{description}</p>
        ) : null}
      </div>
      {actions}
    </div>
  );
}

type Variant = "primary" | "accent" | "secondary" | "danger" | "ghost";

const VARIANT: Record<Variant, string> = {
  primary:
    "bg-primary text-on-primary border border-primary shadow-[0_2px_0_var(--shadow)] hover:bg-[var(--primary-hover)]",
  accent:
    "bg-surface text-ink border border-outline shadow-[0_2px_0_var(--shadow)] hover:bg-canvas",
  secondary:
    "bg-surface text-ink border border-outline hover:bg-canvas",
  danger:
    "bg-surface text-danger-ink border border-danger-ink/65 hover:bg-canvas",
  ghost: "text-ink hover:bg-canvas",
};

export function Button({
  variant = "primary",
  size = "md",
  loading = false,
  icon: Icon,
  className = "",
  children,
  disabled,
  ...rest
}: ButtonHTMLAttributes<HTMLButtonElement> & {
  variant?: Variant;
  size?: "sm" | "md";
  loading?: boolean;
  icon?: LucideIcon;
}) {
  return (
    <button
      {...rest}
      disabled={disabled || loading}
      className={`inline-flex items-center justify-center gap-2 rounded-full font-semibold transition-colors focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus disabled:cursor-not-allowed disabled:opacity-55 ${
        size === "sm" ? "min-h-10 px-4 text-sm" : "min-h-12 px-5 text-sm"
      } ${VARIANT[variant]} ${className}`}
    >
      {loading ? (
        <LoaderCircle className="size-4 animate-spin" aria-hidden />
      ) : Icon ? (
        <Icon className="size-4" aria-hidden />
      ) : null}
      {children}
    </button>
  );
}

const fieldClass =
  "w-full rounded-2xl border border-line bg-surface px-4 text-sm text-navy outline-none transition-colors placeholder:text-muted/70 focus:border-focus focus:ring-2 focus:ring-focus/20 disabled:bg-canvas";

function FieldShell({
  id,
  label,
  hint,
  error,
  children,
}: {
  id: string;
  label: string;
  hint?: string;
  error?: string | null;
  children: ReactNode;
}) {
  return (
    <div>
      <label
        htmlFor={id}
        className="mb-1.5 block text-sm font-semibold text-navy"
      >
        {label}
      </label>
      {children}
      {error ? (
        <p
          role="alert"
          className="mt-1.5 flex items-center gap-1 text-xs font-medium text-awas"
        >
          <CircleAlert className="size-3.5" aria-hidden /> {error}
        </p>
      ) : hint ? (
        <p className="mt-1.5 text-xs text-muted">{hint}</p>
      ) : null}
    </div>
  );
}

export function TextField({
  label,
  hint,
  error,
  className = "",
  ...rest
}: InputHTMLAttributes<HTMLInputElement> & {
  label: string;
  hint?: string;
  error?: string | null;
}) {
  const id = useId();
  return (
    <FieldShell id={id} label={label} hint={hint} error={error}>
      <input
        id={id}
        {...rest}
        aria-invalid={error ? true : undefined}
        className={`${fieldClass} min-h-12 ${className}`}
      />
    </FieldShell>
  );
}

export function TextArea({
  label,
  hint,
  error,
  ...rest
}: TextareaHTMLAttributes<HTMLTextAreaElement> & {
  label: string;
  hint?: string;
  error?: string | null;
}) {
  const id = useId();
  return (
    <FieldShell id={id} label={label} hint={hint} error={error}>
      <textarea
        id={id}
        {...rest}
        aria-invalid={error ? true : undefined}
        className={`${fieldClass} py-3`}
      />
    </FieldShell>
  );
}

export function SelectField({
  label,
  hint,
  error,
  children,
  ...rest
}: SelectHTMLAttributes<HTMLSelectElement> & {
  label: string;
  hint?: string;
  error?: string | null;
}) {
  const id = useId();
  return (
    <FieldShell id={id} label={label} hint={hint} error={error}>
      <select id={id} {...rest} className={`${fieldClass} min-h-12`}>
        {children}
      </select>
    </FieldShell>
  );
}

export function Segmented<T extends string>({
  label,
  value,
  options,
  onChange,
}: {
  label: string;
  value: T;
  options: { value: T; label: string; count?: number }[];
  onChange: (v: T) => void;
}) {
  return (
    <div
      role="radiogroup"
      aria-label={label}
      className="inline-flex flex-wrap gap-1 rounded-full border border-navy bg-surface p-1 shadow-[0_2px_0_rgba(16,38,61,0.12)]"
    >
      {options.map((o) => {
        const selected = o.value === value;
        return (
          <button
            key={o.value}
            type="button"
            role="radio"
            aria-checked={selected}
            onClick={() => onChange(o.value)}
            className={`inline-flex min-h-9 items-center gap-1.5 rounded-full px-3.5 text-sm font-semibold transition-colors ${
              selected
                ? "bg-primary text-on-primary"
                : "text-navy hover:bg-canvas"
            }`}
          >
            {o.label}
            {o.count !== undefined ? (
              <span
                className={`rounded-full px-1.5 text-xs tabular-nums ${
                  selected ? "bg-surface text-ink font-bold" : "bg-surface text-muted"
                }`}
              >
                {o.count}
              </span>
            ) : null}
          </button>
        );
      })}
    </div>
  );
}

const ALERT_STYLE = {
  error: {
    className: "border-danger-ink/50 bg-surface text-danger-ink",
    Icon: CircleAlert,
    role: "alert",
  },
  success: {
    className: "border-success-ink/50 bg-surface text-success-ink",
    Icon: CheckCircle2,
    role: "status",
  },
  info: {
    className: "border-line bg-surface text-ink",
    Icon: Info,
    role: "status",
  },
} as const;

export function Alert({
  tone,
  children,
  onDismiss,
}: {
  tone: keyof typeof ALERT_STYLE;
  children: ReactNode;
  onDismiss?: () => void;
}) {
  const s = ALERT_STYLE[tone];
  return (
    <div
      role={s.role}
      className={`flex items-start gap-2.5 rounded-2xl border px-4 py-3 text-sm font-medium ${s.className}`}
    >
      <s.Icon className="mt-0.5 size-4 shrink-0" aria-hidden />
      <div className="min-w-0 flex-1">{children}</div>
      {onDismiss ? (
        <button
          type="button"
          onClick={onDismiss}
          aria-label="Tutup pesan"
          className="-m-1 grid size-8 place-items-center rounded-full hover:bg-black/5"
        >
          <X className="size-4" aria-hidden />
        </button>
      ) : null}
    </div>
  );
}

export function EmptyState({
  icon: Icon,
  title,
  children,
}: {
  icon: LucideIcon;
  title: string;
  children?: ReactNode;
}) {
  return (
    <div className="flex flex-col items-center px-6 py-12 text-center">
      <span className="grid size-12 place-items-center rounded-full border border-navy bg-peach text-orange">
        <Icon className="size-6" aria-hidden />
      </span>
      <p className="mt-3 font-bold text-navy">{title}</p>
      {children ? (
        <div className="mt-1 max-w-sm text-sm text-muted">{children}</div>
      ) : null}
    </div>
  );
}

export function SkeletonRows({ rows = 4 }: { rows?: number }) {
  return (
    <div className="space-y-3 p-5" role="status" aria-label="Memuat data">
      {Array.from({ length: rows }, (_, i) => (
        <div key={i} className="h-14 animate-pulse rounded-2xl bg-canvas" />
      ))}
    </div>
  );
}

export function ConfirmDialog({
  open,
  title,
  children,
  confirmLabel,
  tone = "primary",
  requireReason,
  reasonLabel = "Alasan",
  busy,
  onConfirm,
  onClose,
}: {
  open: boolean;
  title: string;
  children?: ReactNode;
  confirmLabel: string;
  tone?: "primary" | "accent" | "danger";
  requireReason?: boolean;
  reasonLabel?: string;
  busy?: boolean;
  onConfirm: (reason: string) => void;
  onClose: () => void;
}) {
  const ref = useRef<HTMLDialogElement>(null);
  const [reason, setReason] = useState("");

  useEffect(() => {
    const d = ref.current;
    if (!d) return;
    if (open && !d.open) {
      setReason("");
      d.showModal();
    } else if (!open && d.open) {
      d.close();
    }
  }, [open]);

  const valid = !requireReason || reason.trim().length >= 3;

  return (
    <dialog
      ref={ref}
      onClose={onClose}
      className="m-auto w-[min(92vw,30rem)] rounded-[20px] border-[1.5px] border-navy bg-surface p-0 text-navy shadow-[0_4px_0_#10263D] backdrop:bg-[#071B2B]/65"
    >
      <form
        method="dialog"
        onSubmit={(e) => {
          e.preventDefault();
          if (valid) onConfirm(reason.trim());
        }}
      >
        <div className="px-6 pt-6">
          <h2 className="text-lg font-bold text-navy">{title}</h2>
          {children ? (
            <div className="mt-2 text-sm leading-relaxed text-muted">
              {children}
            </div>
          ) : null}
          {requireReason ? (
            <div className="mt-4">
              <TextArea
                label={reasonLabel}
                rows={3}
                maxLength={500}
                value={reason}
                onChange={(e) => setReason(e.target.value)}
                hint="Tercatat di log audit atas nama Anda"
              />
            </div>
          ) : null}
        </div>
        <div className="mt-6 flex flex-wrap justify-end gap-2 border-t border-line bg-surface px-6 py-4">
          <Button
            type="button"
            variant="secondary"
            onClick={onClose}
            disabled={busy}
          >
            Batal
          </Button>
          <Button type="submit" variant={tone} disabled={!valid} loading={busy}>
            {confirmLabel}
          </Button>
        </div>
      </form>
    </dialog>
  );
}
