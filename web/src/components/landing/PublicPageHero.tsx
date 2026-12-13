import Image from 'next/image';
import type { ReactNode } from 'react';
import '@/app/public-pages.css';

export default function PublicPageHero({ id, eyebrow, title, description, actions, artwork }: {
  id: string;
  eyebrow: string;
  title: ReactNode;
  description: string;
  actions?: ReactNode;
  artwork?: ReactNode;
}) {
  return (
    <section className={`info-hero info-hero-scenic${artwork ? '' : ' info-hero-single'}`} aria-labelledby={id}>
      <Image src="/merapi-foothills-dense-v1.webp" alt="" fill priority sizes="(max-width: 1160px) 100vw, 1160px" className="info-hero-landscape" />
      <div className="info-hero-copy">
        <span className="info-eyebrow">{eyebrow}</span>
        <h1 id={id}>{title}</h1>
        <p>{description}</p>
        {actions && <div className="info-actions">{actions}</div>}
      </div>
      {artwork}
    </section>
  );
}
