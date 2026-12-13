import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

@immutable
class VolcanoTourStop {
  const VolcanoTourStop(this.title, this.subtitle, this.description, this.icon);
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
}

const volcanoTourStops = [
  VolcanoTourStop(
    'Bentang gunung',
    'Kenali bentuknya',
    'Tubuh gunung api tersusun dari material yang terakumulasi melalui aktivitas vulkanik. Model rekaan ini memperlihatkan puncak, lereng, dan lembah.',
    WeroIcons.landscape_outlined,
  ),
  VolcanoTourStop(
    'Kawah',
    'Lihat bagian puncak',
    'Kawah merupakan cekungan di sekitar bukaan gunung api. Gas dan material vulkanik dapat keluar melalui bukaan tersebut.',
    WeroIcons.filter_tilt_shift_rounded,
  ),
  VolcanoTourStop(
    'Kolom abu',
    'Material terbawa ke udara',
    'Erupsi dapat melemparkan pecahan material vulkanik ke udara. Abu dapat terbawa angin; arah pada ilustrasi ini bukan prakiraan sebaran.',
    WeroIcons.cloud_outlined,
  ),
  VolcanoTourStop(
    'Awan panas',
    'Bergerak di dekat permukaan',
    'Awan panas merupakan campuran gas panas, abu, dan pecahan batuan yang bergerak cepat dari gunung api. Jalur pada model hanya ilustrasi.',
    WeroIcons.blur_on_rounded,
  ),
  VolcanoTourStop(
    'Lahar',
    'Air dan material vulkanik',
    'Lahar adalah aliran campuran air dan material vulkanik. Hujan dapat menggerakkan kembali endapan melalui lembah, termasuk setelah erupsi.',
    WeroIcons.water_outlined,
  ),
  VolcanoTourStop(
    'Permukiman',
    'Hubungkan dengan lingkungan',
    'Model memperlihatkan contoh hubungan permukiman, lereng, dan sungai. Letak rumah tidak menunjukkan wilayah aman atau berbahaya di lokasi nyata.',
    WeroIcons.holiday_village_outlined,
  ),
];
