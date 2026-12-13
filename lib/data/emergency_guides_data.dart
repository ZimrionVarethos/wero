import '../models/emergency_guide.dart';
import 'geology_guides_data.dart';

const List<EmergencyGuide> defaultEmergencyGuides = [
  ...geologyEmergencyGuides,
  EmergencyGuide(
    id: 'guide-banjir',
    title: 'Panduan Evakuasi Banjir & Cuaca Ekstrem',
    category: GuideCategory.flood,
    iconName: 'flood',
    summary:
        'Langkah mitigasi menghadapi kenaikan debit air dan evakuasi mandiri.',
    emergencyNumbers: ['112 (Darurat)', '115 (Basarnas)', '117 (BNPB)'],
    phases: [
      GuidePhase(
        phaseName: 'Sebelum Air Naik',
        instructions: [
          'Amankan dokumen penting dalam kantong plastik kedap air (Tas Siaga).',
          'Tinggikan barang elektronik dan perabotan ke lantai atas.',
          'Ketahui rute evakuasi menuju tempat penampungan sementara terdekat.',
        ],
      ),
      GuidePhase(
        phaseName: 'Saat Air Menggenang',
        instructions: [
          'Segera matikan sakelar meteran listrik rumah untuk cegah sengatan arus.',
          'Jangan berjalan atau berkendara di arus banjir setinggi lebih dari 15 cm.',
          'Gunakan tongkat untuk mendeteksi kedalaman dan lubang saluran air.',
          'Segera evakuasi anak-anak, lansia, dan kelompok rentan ke tempat aman.',
        ],
      ),
    ],
  ),
  EmergencyGuide(
    id: 'guide-kebakaran',
    title: 'Protokol Evakuasi Kebakaran & Asap',
    category: GuideCategory.fire,
    iconName: 'fire',
    summary:
        'Tindakan bertahan hidup saat terjadi kebakaran gedung atau pemukiman.',
    emergencyNumbers: ['113 (Pemadam Kebakaran)', '112 (Darurat Bebas Pulsa)'],
    phases: [
      GuidePhase(
        phaseName: 'Saat Muncul Api & Asap',
        instructions: [
          'Basahi kain atau masker dengan air lalu tutup hidung dan mulut.',
          'Merayap serendah mungkin dekat lantai karena udara bersih berada di bawah.',
          'Raba pintu dengan punggung tangan; jika panas, jangan dibuka!',
          'Tutup pintu di belakang Anda untuk memperlambat penyebaran api dan asap.',
          'Jika pakaian terbakar: Berhenti, Jatuhkan diri, dan Berguling (Stop, Drop, Roll).',
        ],
      ),
    ],
  ),
  EmergencyGuide(
    id: 'guide-p3k',
    title: 'Pertolongan Pertama Darurat (P3K)',
    category: GuideCategory.firstAid,
    iconName: 'health',
    summary: 'Tindakan penanganan cepat pendarahan hebat, luka bakar, dan patah tulang.',
    emergencyNumbers: ['119 (Ambulans Darurat)', '112 (Layanan Darurat)'],
    phases: [
      GuidePhase(
        phaseName: 'Penanganan Pendarahan Luar',
        instructions: [
          'Tekan langsung luka dengan kain bersih atau kasa steril selama 10 menit.',
          'Posisikan bagian yang terluka lebih tinggi dari jantung jika memungkinkan.',
          'Jangan cabut benda tajam yang tertancap di tubuh; ganjal di sekelilingnya.',
        ],
      ),
      GuidePhase(
        phaseName: 'Luka Bakar Panas',
        instructions: [
          'Aliri luka dengan air bersih bersuhu normal selama 15-20 menit.',
          'Jangan gunakan es batu, pasta gigi, mentega, atau minyak karena memperparah luka.',
          'Tutup luka dengan kain bersih lembap dan bawa ke fasilitas medis.',
        ],
      ),
    ],
  ),
];
