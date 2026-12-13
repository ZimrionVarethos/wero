"use client";

import { useEffect, useId, useRef, type ReactNode } from "react";
import { X } from "lucide-react";

export function Modal({ open, title, description, children, onClose }: {
  open: boolean;
  title: string;
  description?: string;
  children: ReactNode;
  onClose: () => void;
}) {
  const dialog = useRef<HTMLDialogElement>(null);
  const titleId = useId();
  const descriptionId = useId();

  useEffect(() => {
    const element = dialog.current;
    if (!element) return;
    if (!open) {
      if (element.open) element.close();
      return;
    }
    if (!element.open) element.showModal();
    const previousOverflow = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    return () => { document.body.style.overflow = previousOverflow; };
  }, [open]);

  return (
    <dialog
      ref={dialog}
      aria-labelledby={titleId}
      aria-describedby={description ? descriptionId : undefined}
      onClose={(event) => {
        if (event.target === event.currentTarget) onClose();
      }}
      onClick={(event) => {
        if (event.target !== event.currentTarget) return;
        const bounds = event.currentTarget.getBoundingClientRect();
        if (event.clientX < bounds.left || event.clientX > bounds.right ||
            event.clientY < bounds.top || event.clientY > bounds.bottom) onClose();
      }}
      className="admin-modal m-auto w-[calc(100%_-_2rem)] max-w-3xl rounded-[20px] border border-outline bg-surface p-0 text-ink shadow-[0_4px_0_var(--shadow)] backdrop:bg-[#071B2B]/65"
    >
      <div className="sticky top-0 z-10 flex items-start justify-between gap-4 border-b border-line bg-surface px-5 py-4">
        <div className="min-w-0">
          <h2 id={titleId} className="text-lg font-bold">{title}</h2>
          {description ? <p id={descriptionId} className="mt-1 text-xs text-muted">{description}</p> : null}
        </div>
        <button type="button" onClick={onClose} aria-label={`Tutup ${title.toLowerCase()}`}
          className="grid size-10 shrink-0 place-items-center rounded-full border border-line bg-surface text-ink hover:bg-canvas">
          <X className="size-5" aria-hidden />
        </button>
      </div>
      <div className="space-y-4 p-4 sm:p-5">{children}</div>
    </dialog>
  );
}
