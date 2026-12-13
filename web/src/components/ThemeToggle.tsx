"use client";

import { useSyncExternalStore } from "react";
import { Moon, Sun } from "lucide-react";
import { themeChangedEvent, themeStorageKey, type WebTheme } from "@/lib/theme";

let memoryPreference: WebTheme | null = null;

function storedTheme(): WebTheme | null {
  if (memoryPreference) return memoryPreference;
  try {
    const value = window.localStorage.getItem(themeStorageKey);
    return value === "light" || value === "dark" ? value : null;
  } catch { return null; }
}

function applyTheme(theme: WebTheme) {
  document.documentElement.dataset.theme = theme;
  document.documentElement.style.colorScheme = theme;
}

function snapshot() {
  return document.documentElement.dataset.theme === "dark";
}

function subscribe(callback: () => void) {
  const media = window.matchMedia("(prefers-color-scheme: dark)");
  const synchronize = () => {
    applyTheme(storedTheme() ?? (media.matches ? "dark" : "light"));
    callback();
  };
  const storage = (event: StorageEvent) => {
    if (event.key === themeStorageKey || event.key === null) {
      memoryPreference = null;
      synchronize();
    }
  };
  window.addEventListener("storage", storage);
  window.addEventListener(themeChangedEvent, callback);
  media.addEventListener("change", synchronize);
  return () => {
    window.removeEventListener("storage", storage);
    window.removeEventListener(themeChangedEvent, callback);
    media.removeEventListener("change", synchronize);
  };
}

export default function ThemeToggle({ onHero = false }: { onHero?: boolean }) {
  const isDark = useSyncExternalStore(subscribe, snapshot, () => false);
  const label = isDark ? "Aktifkan mode terang" : "Aktifkan mode gelap";
  return <button
    type="button"
    className={`theme-toggle${onHero ? " theme-toggle-hero" : ""}`}
    aria-label={label}
    title={label}
    aria-pressed={isDark}
    onClick={() => {
      const next = snapshot() ? "light" : "dark";
      memoryPreference = next;
      applyTheme(next);
      try { window.localStorage.setItem(themeStorageKey, next); } catch {}
      window.dispatchEvent(new Event(themeChangedEvent));
    }}
  >
    <Sun className="theme-icon-sun" size={19} strokeWidth={1.75} aria-hidden />
    <Moon className="theme-icon-moon" size={19} strokeWidth={1.75} aria-hidden />
  </button>;
}
