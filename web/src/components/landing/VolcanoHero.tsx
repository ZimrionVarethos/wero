"use client";
import { useEffect, useRef, useState } from "react";
import Link from "next/link";
import * as THREE from "three";

const stops = [
  ["Permukiman", "Perjalanan dimulai di antara rumah-rumah warga di kaki gunung."],
  ["Lereng", "Ikuti lembah menuju lereng. Relief gunung memengaruhi arah aliran material."],
  ["Kawah", "Gas dan material vulkanik dapat keluar melalui lubang erupsi."],
  ["Kolom abu", "Pada erupsi eksplosif, abu dapat terangkat lalu terbawa angin hingga jauh dari puncak."],
  ["Awan panas", "Campuran gas, abu, dan batuan panas dapat bergerak cepat menuruni lereng."],
  ["Lahar", "Air dan endapan vulkanik dapat mengalir melalui lembah sungai, termasuk setelah erupsi."],
] as const;

type Point = [number, number, number];
const route: Point[] = [
  [2, 4, 66],
  [12, 9, 38],
  [12, 28, 14],
  [22, 27, 44],
  [11, 14, 39],
  [1, 6, 58],
];
const targets: Point[] = [
  [0, 12, -20],
  [0, 10, -14],
  [0, 17, -17],
  [0, 23, -16],
  [3, 11, -4],
  [2, 2, 18],
];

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

    const reduced = matchMedia("(prefers-reduced-motion: reduce)");
    function update() {
      if (!area) return;
      const travel = area.offsetHeight - window.innerHeight;
      if (travel <= 0) return;
      const value = Math.max(
        0,
        Math.min(5, (-area.getBoundingClientRect().top / travel) * 5),
      );
      current.current = value;
      setIndex(Math.round(value));
    }
    window.addEventListener("scroll", update, { passive: true });
    update();

    let renderer: THREE.WebGLRenderer;
    try {
      renderer = new THREE.WebGLRenderer({ antialias: true, alpha: false });
    } catch {
      return () => window.removeEventListener("scroll", update);
    }

    mount.appendChild(renderer.domElement);
    renderer.domElement.setAttribute("aria-hidden", "true");
    renderer.setPixelRatio(Math.min(devicePixelRatio, 1.6));
    // Langit fajar Merapi Saat Fajar
    renderer.setClearColor(0x10263d);
    const world = new THREE.Scene();
    world.fog = new THREE.FogExp2(0x13304a, 0.0085);
    world.add(new THREE.HemisphereLight(0xffe1cf, 0x10263d, 2.35));
    const sun = new THREE.DirectionalLight(0xffcfa8, 2.75);
    sun.position.set(26, 34, 18);
    world.add(sun);

    const cam = new THREE.PerspectiveCamera(54, 1, 0.1, 240);
    function add(
      g: THREE.BufferGeometry,
      color: number,
      x: number,
      y: number,
      z: number,
    ) {
      const mesh = new THREE.Mesh(
        g,
        new THREE.MeshStandardMaterial({ color, flatShading: true }),
      );
      mesh.position.set(x, y, z);
      world.add(mesh);
      return mesh;
    }

    function elevation(x: number, z: number) {
      const r = Math.hypot(x, z + 17);
      const a = Math.atan2(z + 17, x);
      return (
        Math.max(
          0,
          22 -
            r * 0.82 +
            Math.sin(a * 11 + r * 0.12) * Math.min(r * 0.11, 1.6),
        ) -
        Math.max(0, 4 - r) * 1.1
      );
    }

    const ground = new THREE.PlaneGeometry(180, 180, 110, 110);
    ground.rotateX(-Math.PI / 2);
    const points = ground.attributes.position;
    const colors: number[] = [];
    for (let i = 0; i < points.count; i++) {
      const x = points.getX(i);
      const z = points.getZ(i);
      const h = elevation(x, z);
      points.setY(i, h);
      // Palet puncak biru-slate fajar -> lereng pinus teal -> terasering hijau desa
      const c = new THREE.Color(
        h > 13 ? 0x3b637f : h > 6 ? 0x26585c : 0x3f7a52,
      );
      c.multiplyScalar(0.95 + 0.05 * Math.sin(x * 0.9 + z));
      colors.push(c.r, c.g, c.b);
    }
    ground.setAttribute("color", new THREE.Float32BufferAttribute(colors, 3));
    ground.computeVertexNormals();
    world.add(
      new THREE.Mesh(
        ground,
        new THREE.MeshStandardMaterial({
          vertexColors: true,
          flatShading: true,
        }),
      ),
    );

    for (let i = 0; i < 24; i++) {
      const x = (i % 2 ? 1 : -1) * (5 + Math.floor(i / 8) * 5);
      const z = 18 + (Math.floor(i / 2) % 4) * 9 + Math.sin(i) * 2;
      add(new THREE.BoxGeometry(3.8, 2.5, 4), 0xfcfcfa, x, 1.25, z);
      const roof = add(new THREE.ConeGeometry(3.6, 2, 4), 0xbf4305, x, 3.4, z);
      roof.rotation.y = Math.PI / 4;
    }

    for (let i = 0; i < 85; i++) {
      const x = Math.sin(i * 2.4) * (14 + (i % 34));
      const z = Math.cos(i * 4.1) * 48;
      const h = elevation(x, z);
      if (h < 8) {
        add(new THREE.ConeGeometry(1, 3.4, 6), 0x1a4a44, x, h + 1.6, z);
      }
    }

    const particles = Array.from({ length: 48 }, () =>
      add(new THREE.IcosahedronGeometry(1, 1), 0x9ab0bd, 0, 0, 0),
    );

    const observer = new ResizeObserver(() => {
      if (!mount.clientHeight) return;
      cam.aspect = mount.clientWidth / mount.clientHeight;
      cam.updateProjectionMatrix();
      renderer.setSize(mount.clientWidth, mount.clientHeight);
    });
    observer.observe(mount);

    let visible = true;
    const visibility = new IntersectionObserver(([e]) => {
      visible = e.isIntersecting;
    });
    visibility.observe(mount);

    let pos = 0;
    let rendered = false;
    renderer.setAnimationLoop((ms) => {
      if (!visible) return;
      pos = reduced.matches
        ? Math.round(current.current)
        : pos + (current.current - pos) * 0.09;
      const a = Math.floor(pos);
      const b = Math.min(5, a + 1);
      const t = pos - a;
      const xyz = (v: Point[]) =>
        new THREE.Vector3(...v[a]).lerp(new THREE.Vector3(...v[b]), t);
      cam.position.copy(xyz(route));
      cam.lookAt(xyz(targets));
      const phase = Math.round(pos);
      particles.forEach((p, i) => {
        p.visible = phase >= 3;
        if (!p.visible) return;
        const u = (i / 48 + (reduced.matches ? 0 : ms * 0.00012)) % 1;
        const x =
          phase === 3
            ? u * u * 13
            : phase === 4
              ? 5 * u
              : 3 * Math.sin(u * 8);
        const z =
          phase === 3 ? -17 : -17 + u * (phase === 4 ? 29 : 63);
        const y = phase === 3 ? 19 + u * 16 : elevation(x, z) + 0.8;
        p.position.set(
          x + Math.sin(i * 17) * u * 2,
          y,
          z + Math.cos(i) * u,
        );
        p.scale.setScalar(0.35 + u * (phase === 5 ? 1.1 : 2.2));
        p.material.color.setHex(phase === 5 ? 0xbf4305 : 0xd6eef2);
      });
      renderer.render(world, cam);
      if (!rendered) {
        rendered = true;
        setReady(true);
      }
    });

    return () => {
      window.removeEventListener("scroll", update);
      observer.disconnect();
      visibility.disconnect();
      renderer.setAnimationLoop(null);
      world.traverse((o) => {
        if (o instanceof THREE.Mesh) {
          o.geometry.dispose();
          const materials = Array.isArray(o.material)
            ? o.material
            : [o.material];
          materials.forEach((material) => material.dispose());
        }
      });
      renderer.dispose();
      renderer.domElement.remove();
    };
  }, []);

  function go(i: number) {
    const area = track.current;
    if (!area) return;
    window.scrollTo({
      top:
        window.scrollY +
        area.getBoundingClientRect().top +
        ((area.offsetHeight - window.innerHeight) * i) / 5,
      behavior: "instant",
    });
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
          aria-label={stops[index][1]}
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
          <Link href="/belajar/gunung-api" className="mr-4">Belajar mitigasi gunung api →</Link>
          <a href="#tentang">Lanjut ke informasi Wero ↓</a>
        </figcaption>
      </figure>
    </div>
  );
}
