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
import 'package:team3/shared/i18n/app_language.dart';

// ▶ Ҷойи ҳозираро мегирад ва тасдиқ мепурсад.
/// (lat, lng, номи ҷой) ё null.
Future<(double, double, String)?> pickCurrentLocation(
  BuildContext context,
) async {
  Position? pos;
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      if (context.mounted) {
        showSnack(
          context,
          tr('Location (GPS) is off', 'Геолокация (GPS) выключена'),
          error: true,
        );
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
        showSnack(
          context,
          tr('Location permission denied', 'Нет разрешения на геолокацию'),
          error: true,
        );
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
      showSnack(
        context,
        tr(
          'Could not get location: $e',
          'Не удалось определить местоположение: $e',
        ),
        error: true,
      );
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
      title: Text(tr('Send location', 'Отправить местоположение')),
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
            decoration: InputDecoration(
              hintText: tr(
                'Place name (optional), e.g. Home',
                'Название места (необязательно), например: Дом',
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(tr('Cancel', 'Отмена')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(tr('Send', 'Отправить')),
        ),
      ],
    ),
  );
  final text = label.text;
  label.dispose();
  return ok == true ? (p.latitude, p.longitude, text) : null;
}
