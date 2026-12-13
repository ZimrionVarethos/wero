import "./ScenicBackground.css";

export function ScenicHeroEdge() {
  return <div className="scenic-hero-edge" aria-hidden="true" />;
}

export default function ScenicBackground({ compact = false }: { compact?: boolean }) {
  return <div className={`scenic-background${compact ? " scenic-background-compact" : ""}`} aria-hidden="true" inert>
    <div className="scenic-wallpaper" />
  </div>;
}
