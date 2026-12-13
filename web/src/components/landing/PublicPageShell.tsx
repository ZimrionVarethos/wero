import Link from 'next/link';
import PublicNav, { type PublicNavKey } from './PublicNav';
import ScenicBackground from './ScenicBackground';
import '@/app/public-pages.css';

export default function PublicPageShell({ active, children }: {
  active: PublicNavKey;
  children: React.ReactNode;
}) {
  return (
    <div className="public-scenic-page info-page">
      <ScenicBackground compact />
      <a href="#public-main" className="sr-only focus:not-sr-only">Lewati ke konten utama</a>
      <PublicNav active={active} variant="light" />
      <main id="public-main" className="info-main">{children}</main>
      <footer className="info-footer">
        <span>Wero · we are hero</span>
        <nav aria-label="Navigasi bagian bawah">
          <Link href="/">Download aplikasi</Link>
          <Link href="/cek-update">Cek Update</Link>
          <Link href="/about">About</Link>
          <Link href="/admin/login">Portal Petugas</Link>
        </nav>
      </footer>
    </div>
  );
}
