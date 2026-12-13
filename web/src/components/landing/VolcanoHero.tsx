"use client";
import { useEffect, useRef, useState } from "react";
import Link from "next/link";

const stops = [
  ["Permukiman", "Perjalanan dimulai di antara rumah-rumah warga di kaki gunung."],
  ["Lereng", "Ikuti lembah menuju lereng. Relief gunung memengaruhi arah aliran material."],
  ["Kawah", "Gas dan material vulkanik dapat keluar melalui lubang erupsi."],
  ["Kolom abu", "Pada erupsi eksplosif, abu dapat terangkat lalu terbawa angin hingga jauh dari puncak."],
  ["Awan panas", "Campuran gas, abu, dan batuan panas dapat bergerak cepat menuruni lereng."],
  ["Lahar", "Air dan endapan vulkanik dapat mengalir melalui lembah sungai, termasuk setelah erupsi."],
] as const;

export default function VolcanoHero() {
  const track = useRef<HTMLDivElement>(null);
  const host = useRef<HTMLDivElement>(null);
  const current = useRef(0);
  const [index, setIndex] = useState(0);
  const [ready, setReady] = useState(false);

  useEffect(() => {
    const mount = host.current;
    const area = track.current;
    if (!mount || !area) return;

    const shortScreen = matchMedia("(max-height: 510px)");
    function update() {
      if (!area || shortScreen.matches) return;
      const travel = area.offsetHeight - window.innerHeight;
      if (travel <= 0) return;
      const progress = Math.min(1, Math.max(0, -area.getBoundingClientRect().top / travel));
      current.current = progress * (stops.length - 1);
      setIndex(Math.round(current.current));
    }

    // Muat Three.js hanya ketika pengunjung mendekati tur.
    let disposed = false;
    let cleanup: (() => void) | undefined;
    const observer = new IntersectionObserver(([entry]) => {
      if (!entry.isIntersecting) return;
      observer.disconnect();
      import("./volcanoScene")
        .then(({ mountVolcano }) => {
          if (!disposed) cleanup = mountVolcano(mount, current, () => setReady(true));
        })
        .catch(() => {
          // Poster dan penjelasan tiap tahap tetap bisa dibaca.
        });
    }, { rootMargin: "400px" });
    observer.observe(mount);
    window.addEventListener("scroll", update, { passive: true });
    window.addEventListener("resize", update);
    const frame = requestAnimationFrame(update);
    return () => {
      disposed = true;
      cancelAnimationFrame(frame);
      window.removeEventListener("scroll", update);
      window.removeEventListener("resize", update);
      observer.disconnect();
      cleanup?.();
    };
  }, []);

  function go(i: number) {
    const area = track.current;
    if (!area) return;
    if (!matchMedia("(max-height: 510px)").matches) {
      const travel = area.offsetHeight - window.innerHeight;
      window.scrollTo({
        top: window.scrollY + area.getBoundingClientRect().top + travel * i / (stops.length - 1),
        behavior: "instant",
      });
    }
    current.current = i;
    setIndex(i);
  }

  return (
    <div ref={track} className="journey">
      <figure className="journey-screen">
        <div
          ref={host}
          className="journey-world"
          role="img"
          aria-label={ready ? stops[index][1] : "Ilustrasi gunung api"}
          style={{
            backgroundImage: ready ? "none" : "url(/merapi-fajar-web.jpg)",
          }}
        />
        <figcaption>
          <small>Simulasi edukasi · Gunung rekaan</small>
          <h3>{stops[index][0]}</h3>
          <p>{stops[index][1]}</p>
          <div className="volcano-controls">
            {stops.map(([name], i) => (
              <button
                key={name}
                type="button"
                aria-pressed={i === index}
                onClick={() => go(i)}
              >
                {name}
              </button>
            ))}
          </div>
          <Link href="/demo?route=/belajar/gunung-api" className="mx-2">Buka panduan di demo (perlu masuk) →</Link>
          <a className="mx-2" href="#tentang">Lanjut ke informasi Wero ↓</a>
        </figcaption>
      </figure>
    </div>
  );
}
