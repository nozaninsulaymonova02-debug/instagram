// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ⊕ → ҶОЙГИРШАВӢ: иҷозат → GPS → диалог бо номи ҷой → (lat, lng, ном).
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// ⊕ → Ҷойгиршавӣ: ҷойи ҳозира (geolocator) + номи ихтиёрӣ.
// Location API-и сервер холист, бинобар ин координатҳо дар матни паём
// ("📍loc:lat,lng") фиристода мешаванд.
import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';

import 'package:team3/shared/design/chat_colors.dart';
import 'package:team3/pages/chat/widgets/snack.dart';

// ▶ Ҷойи ҳозираро мегирад ва тасдиқ мепурсад.
/// (lat, lng, номи ҷой) ё null.
Future<(double, double, String)?> pickCurrentLocation(
  BuildContext context,
) async {
  Position? pos;
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      if (context.mounted) {
        showSnack(context, 'Ҷойгиршавӣ (GPS) хомӯш аст', error: true);
      }
      return null;
    }
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      if (context.mounted) {
        showSnack(context, 'Иҷозати ҷойгиршавӣ дода нашуд', error: true);
      }
      return null;
    }
    pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  } catch (e) {
    if (context.mounted) {
      showSnack(context, 'Ҷойгиршавӣ муайян нашуд: $e', error: true);
    }
    return null;
  }
  if (!context.mounted) return null;
  final label = TextEditingController();
  final p = pos;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: ChatColors.surface,
      title: const Text('Фиристодани ҷойгиршавӣ'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.place, color: ChatColors.error),
              const SizedBox(width: 8),
              Text(
                '${p.latitude.toStringAsFixed(5)}, '
                '${p.longitude.toStringAsFixed(5)}',
                style: const TextStyle(color: ChatColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: label,
            maxLength: 40,
            decoration: const InputDecoration(
              hintText: 'Номи ҷой (ихтиёрӣ), масалан: Хона',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Бекор'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Фиристодан'),
        ),
      ],
    ),
  );
  final text = label.text;
  label.dispose();
  return ok == true ? (p.latitude, p.longitude, text) : null;
}
