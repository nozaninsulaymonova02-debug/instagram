// Соҳиб: Sino.
//
// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: КОРТИ ҶОЙГИРШАВӢ дар чат. Пахш → Google Maps.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар функсия дар поён)
// ==========================================================
// Ҷойгиршавӣ дар чат. Пахш → Google Maps.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:team3/shared/design/chat_colors.dart';

class LocationCard extends StatelessWidget {
  final double lat;
  final double lng;
  final String label;
  const LocationCard({
    super.key,
    required this.lat,
    required this.lng,
    this.label = '',
  });

  // ▶ Харитаро мекушояд.
  Future<void> _open() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _open,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 240,
          color: ChatColors.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 110,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [ChatColors.locationStart, ChatColors.locationEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.location_on,
                    size: 44,
                    color: ChatColors.error,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.isEmpty ? 'Ҷойгиршавӣ' : label,
                      style: const TextStyle(
                        color: ChatColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)} · Кушодан дар харита',
                      style: const TextStyle(
                        color: ChatColors.link,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
