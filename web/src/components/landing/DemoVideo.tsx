import Image from 'next/image';
import { Clapperboard } from 'lucide-react';
import { youtubeEmbedUrl } from '@/lib/youtube';

export default function DemoVideo({ url }: { url?: string }) {
  const embedUrl = youtubeEmbedUrl(url);

  return (
    <figure className="fajar-demo-video">
      <div className="fajar-video-screen">
        {embedUrl ? (
          <iframe
            src={embedUrl}
            title="Video demo aplikasi Wero"
            loading="lazy"
            referrerPolicy="strict-origin-when-cross-origin"
            allow="accelerometer; encrypted-media; gyroscope; picture-in-picture; fullscreen"
            allowFullScreen
          />
        ) : (
          <div className="fajar-video-placeholder">
            <Image
              src="/merapi-fajar-web.jpg"
              alt=""
              fill
              sizes="100vw"
              className="fajar-video-poster"
            />
            <div className="fajar-video-placeholder-copy">
              <Image src="/logo-wero-white.png" alt="Wero" width={140} height={43} />
              <span className="fajar-video-symbol" aria-hidden="true">
                <Clapperboard size={32} />
              </span>
              <p className="fajar-video-placeholder-title">Video demo segera hadir.</p>
              <p>
                Jelajahi Wero lewat pratinjau aplikasi.
              </p>
            </div>
          </div>
        )}
      </div>
      <figcaption className="fajar-video-caption">
        <div className="fajar-video-caption-content">
          <div>
            <span className="text-xs font-bold uppercase tracking-wide text-orange">Demo aplikasi Wero</span>
            <h2 id="video-demo-heading" className="mt-2 text-2xl font-bold tracking-tight text-ink sm:text-3xl">
              Kenali alurnya, siapkan langkahmu.
            </h2>
          </div>
          <p className="text-sm leading-relaxed text-muted sm:text-base">
            Lihat cara Wero membantu warga membaca kabar MAGMA, menemukan titik
            bantuan, belajar mitigasi, dan mengirim SOS untuk berkoordinasi dengan posko.
          </p>
        </div>
      </figcaption>
    </figure>
  );
}
