// Contacto mandado por el chat. Viaja como texto («👤 Nombre» y «📞 número»)
// para que las versiones antiguas y los avisos lo enseñen bien.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../common.dart';

String contactMessage(String name, String phone) => '👤 $name\n📞 $phone';

/// (nombre, teléfono) si el mensaje es un contacto.
(String, String)? parseContact(String body) {
  final m = RegExp(r'^👤 (.+)\n📞 ([+\d][\d\s().-]{2,})$').firstMatch(body.trim());
  return m == null ? null : (m[1]!.trim(), m[2]!.trim());
}

class ContactCard extends StatelessWidget {
  const ContactCard({super.key, required this.name, required this.phone, required this.color});
  final String name;
  final String phone;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(Icons.person_outline, color: color),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(color: color, fontSize: 17, fontWeight: FontWeight.w600)),
                    Text(phone, style: TextStyle(color: color, fontSize: 15)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 4,
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: color),
                icon: const Icon(Icons.call_outlined, size: 20),
                label: const Text('Llamar'),
                onPressed: () => launchUrl(Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[\s().-]'), ''))),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: color),
                icon: const Icon(Icons.copy_outlined, size: 20),
                label: const Text('Copiar'),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: phone));
                  showMessage(context, 'Número copiado');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
