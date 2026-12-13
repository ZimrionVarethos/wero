import '../models/emergency_guide.dart';

const geologyContentDigest =
    'a57f94026d596f6af2eea077742f42d05a767c23ae7d5bc61f9eecd3781e5f19';

const List<EmergencyGuide> geologyEmergencyGuides = [
  EmergencyGuide(
    id: "guide-gunung-api",
    title: "Kenali gunung, baca rekomendasinya",
    category: GuideCategory.volcano,
    iconName: "volcano",
    summary:
        "Hubungkan istilah pada tur 3D dengan cara membaca laporan gunung api.",
    emergencyNumbers: [],
    learningSlug: "gunung-api",
    reviewedAt: "2026-12-13",
    revision: "2026-12-13.1",
    sources: [
      GuideSource(
        label: "BNPB — Buku Saku Bencana, bagian erupsi gunung api",
        url: "https://bnpb.go.id/storage/app/media/Buku%20BNPB/Buku%20Saku%20Bencana%20BNPB.pdf#page=28",
      ),
      GuideSource(
        label: "USGS — Volcano Hazards Program Glossary",
        url: "https://www.usgs.gov/glossary/volcano-hazards-program-glossary",
      ),
    ],
    phases: [
      GuidePhase(
        phaseName: "Pahami istilah",
        instructions: [
          "Abu vulkanik dapat terbawa angin. Awan panas bergerak dekat permukaan sebagai campuran gas dan material vulkanik.",
          "Lahar merupakan campuran air dan material vulkanik; alirannya dapat mengikuti lembah sungai.",
        ],
      ),
      GuidePhase(
        phaseName: "Baca laporan dengan teliti",
        instructions: [
          "Cocokkan nama gunung, tanggal laporan, dan rekomendasi MAGMA Indonesia, PVMBG.",
          "Level I–IV adalah tingkat aktivitas. Batas wilayah yang harus dihindari mengikuti rekomendasi untuk gunung tersebut.",
        ],
      ),
      GuidePhase(
        phaseName: "Siapkan langkah bersama",
        instructions: [
          "Kenali jalur evakuasi dan titik kumpul yang ditetapkan setempat bersama keluarga.",
          "Ikuti pembatasan aktivitas dari otoritas. Tur 3D Wero memakai gunung rekaan dan tidak menunjukkan zona aman.",
        ],
      ),
    ],
  ),
  EmergencyGuide(
    id: "guide-gempa",
    title: "Siap sebelum guncangan",
    category: GuideCategory.earthquake,
    iconName: "earthquake",
    summary: "Kenali lingkungan dan pahami perlindungan diri saat gempa.",
    emergencyNumbers: [],
    learningSlug: "gempa-bumi",
    reviewedAt: "2026-12-13",
    revision: "2026-12-13.1",
    sources: [
      GuideSource(
        label: "BMKG — Antisipasi Gempa Bumi",
        url: "https://www.bmkg.go.id/gempabumi/mitigasi/antisipasi-gempabumi",
      ),
    ],
    phases: [
      GuidePhase(
        phaseName: "Sebelum gempa",
        instructions: [
          "Kenali pintu keluar dan tangga darurat. Amankan perabot yang dapat jatuh.",
          "Siapkan perlengkapan darurat dan sepakati titik berkumpul keluarga.",
        ],
      ),
      GuidePhase(
        phaseName: "Saat guncangan",
        instructions: [
          "Lindungi kepala dan badan dari benda jatuh; berlindung di bawah meja kokoh bila tersedia.",
          "Di luar bangunan, jauhi benda yang dapat roboh seperti tiang dan kaca.",
        ],
      ),
      GuidePhase(
        phaseName: "Setelah guncangan",
        instructions: [
          "Jika perlu keluar, gunakan tangga dengan hati-hati. Hindari lift dan bangunan rusak.",
          "Periksa informasi BMKG dan arahan petugas. Waspadai gempa susulan.",
        ],
      ),
    ],
  ),
  EmergencyGuide(
    id: "guide-tsunami",
    title: "Kenali tanda, pahami evakuasi",
    category: GuideCategory.tsunami,
    iconName: "tsunami",
    summary: "Siapkan pemahaman evakuasi sebelum beraktivitas di pesisir.",
    emergencyNumbers: [],
    learningSlug: "tsunami",
    reviewedAt: "2026-12-13",
    revision: "2026-12-13.1",
    sources: [
      GuideSource(
        label: "BMKG — Panduan Kesiapsiagaan Gempabumi, Tsunami, dan Sistem Peringatan Dini",
        url: "https://gaia.bmkg.go.id/edukasi-mkg/panduan-kesiapsiagaan-gempabumi-tsunami-dan-sistem-peringatan-dini-bmkg",
      ),
      GuideSource(
        label: "BNPB — Tips Berwisata Aman Bencana di Kawasan Pantai",
        url: "https://www.bnpb.go.id/berita/tips-berwisata-aman-bencana-di-kawasan-pantai",
      ),
    ],
    phases: [
      GuidePhase(
        phaseName: "Kenali lingkungan pesisir",
        instructions: [
          "Cari petunjuk jalur dan tempat evakuasi tsunami saat tiba di wilayah pesisir.",
          "Pelajari peringatan serta prosedur evakuasi setempat bersama keluarga.",
        ],
      ),
      GuidePhase(
        phaseName: "Tanggapi tanda alam",
        instructions: [
          "Gempa kuat atau berlangsung lama, perubahan air laut tidak biasa, dan gemuruh laut dapat menjadi tanda bahaya.",
          "Setelah melindungi diri dari gempa, segera evakuasi menuju tempat tinggi sesuai jalur setempat; jangan menunggu notifikasi aplikasi.",
        ],
      ),
      GuidePhase(
        phaseName: "Tetap ikuti arahan",
        instructions: [
          "Ikuti peringatan BMKG dan petugas. Jangan mendekati pantai untuk menonton.",
          "Tetap di tempat evakuasi sampai pihak berwenang mengizinkan kembali; gelombang dapat berulang.",
        ],
      ),
    ],
  ),
  EmergencyGuide(
    id: "guide-longsor",
    title: "Waspada lereng dan longsor",
    category: GuideCategory.landslide,
    iconName: "landslide",
    summary: "Kenali potensi gerakan tanah dan pentingnya arahan setempat.",
    emergencyNumbers: [],
    learningSlug: "gerakan-tanah",
    reviewedAt: "2026-12-13",
    revision: "2026-12-13.1",
    sources: [
      GuideSource(
        label: "BNPB — Buku Saku Bencana, bagian tanah longsor",
        url: "https://bnpb.go.id/storage/app/media/Buku%20BNPB/Buku%20Saku%20Bencana%20BNPB.pdf#page=42",
      ),
      GuideSource(
        label: "Badan Geologi — Contoh pemeriksaan gerakan tanah dan calon lahan relokasi",
        url: "https://geologi.esdm.go.id/index.php/media-center/laporan-pemeriksaan-gerakan-tanah-dan-calon-lahan-relokasi-di-kecamatan-purabaya-kabupaten-sukabumi-provinsi-jawa-barat",
      ),
    ],
    phases: [
      GuidePhase(
        phaseName: "Sebelum kejadian",
        instructions: [
          "Kenali kawasan rawan longsor dan rencana evakuasi lingkungan.",
          "Waspadai kondisi lereng saat hujan tinggi; keputusan teknis bangunan memerlukan pemeriksaan ahli.",
        ],
      ),
      GuidePhase(
        phaseName: "Saat ada bahaya",
        instructions: [
          "Jika terdengar gemuruh atau peringatan longsor, segera menjauh dari arah datangnya material menuju zona evakuasi setempat.",
          "Jangan mendekati lereng yang bergerak untuk mengambil gambar.",
        ],
      ),
      GuidePhase(
        phaseName: "Setelah kejadian",
        instructions: [
          "Hindari area longsor yang masih labil. Hujan dapat memicu kejadian susulan.",
          "Laporkan perubahan tanah kepada petugas dan ikuti hasil pemeriksaan wilayah; materi ini tidak menetapkan lokasi aman.",
        ],
      ),
    ],
  ),
];
