import '../models/family_checkin.dart';

String? normalizeFamilyPhone(String input) {
  final value = input.trim();
  if (!RegExp(r'^\+?[0-9().\s-]+$').hasMatch(value)) return null;
  var digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  if (!value.startsWith('+')) {
    if (digits.startsWith('00')) {
      digits = digits.substring(2);
    } else if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    }
  }
  if (!RegExp(r'^[1-9][0-9]{6,14}$').hasMatch(digits)) return null;
  return '+$digits';
}

String formatFamilyTime(DateTime value) {
  final wib = value.toUtc().add(const Duration(hours: 7));
  String pad(int value) => value.toString().padLeft(2, '0');
  return '${pad(wib.day)}-${pad(wib.month)}-${wib.year} ${pad(wib.hour)}:${pad(wib.minute)} WIB';
}

bool hasFamilyCoordinates(FamilyCheckin checkin) =>
    checkin.latitude != null &&
    checkin.longitude != null &&
    checkin.latitude!.isFinite &&
    checkin.longitude!.isFinite &&
    checkin.latitude!.abs() <= 90 &&
    checkin.longitude!.abs() <= 180;

String familyShareMessage(
  FamilyCheckin checkin, {
  bool includeNote = false,
  bool includeLocation = false,
}) {
  final name = checkin.userName.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
  final lines = <String>[
    'Kabar keselamatan Wero',
    'Dari: $name',
    'Kondisi: ${checkin.statusLabel}',
    'Dicatat: ${formatFamilyTime(checkin.createdAt)}',
  ];
  if (includeNote && (checkin.note?.trim().isNotEmpty ?? false)) {
    lines.add('Catatan: ${checkin.note!.trim()}');
  }
  if (includeLocation && hasFamilyCoordinates(checkin)) {
    lines.add(
      'Lokasi saat check-in: https://www.openstreetmap.org/?mlat=${checkin.latitude}&mlon=${checkin.longitude}#map=16/${checkin.latitude}/${checkin.longitude}',
    );
  }
  lines.add(
    'Ini kabar pribadi pada waktu di atas, bukan pembaruan lokasi langsung.',
  );
  return lines.join('\n');
}

Uri familyWhatsAppUri(String phoneNumber, String message) {
  final phone = normalizeFamilyPhone(phoneNumber);
  if (phone == null) throw const FormatException('Nomor WhatsApp tidak valid.');
  return Uri.https('wa.me', '/${phone.substring(1)}', {'text': message});
}
