import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/presence_record.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';

class PresenceHistoryScreen extends StatelessWidget {
  const PresenceHistoryScreen({Key? key}) : super(key: key);

  Future<void> _launchMaps(BuildContext context, String location) async {
    if (location == "Não disponível") return;

    // Codifica a string de localização para ser segura para uma URL
    final query = Uri.encodeComponent(location);
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível abrir o app de mapas.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final dataProvider = Provider.of<DataProvider>(context);
    final currentUser = authProvider.currentUser!;

    final List<PresenceRecord> records = (currentUser.userType == 'admin')
        ? dataProvider.presenceRecords
        : dataProvider.getRecordsForUser(currentUser.email);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de Presença'),
      ),
      body: records.isEmpty
          ? const Center(child: Text('Nenhum registro de presença encontrado.'))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];
                final isLocationAvailable = record.location != "Não disponível" && record.location != null;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 80,
                          height: 80,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(record.photoPath),
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, st) => Container(color: Colors.grey.shade300, child: const Icon(Icons.image_not_supported, color: Colors.grey)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(record.userId, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                              if (record.turma.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2.0),
                                  child: Text(
                                    'Turma: ${record.turma}',
                                    style: TextStyle(color: Colors.grey.shade800, fontSize: 13),
                                  ),
                                ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('dd/MM/yyyy HH:mm:ss').format(record.timestamp),
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                              const SizedBox(height: 4),
                              InkWell(
                                onTap: () {
                                  if (record.location != null) {
                                    _launchMaps(context, record.location!);
                                  }
                                },
                                child: Text(
                                  "Local: ${record.location ?? 'Não disponível'}",
                                  style: TextStyle(
                                    color: isLocationAvailable ? Colors.blue : Colors.grey.shade700,
                                    decoration: isLocationAvailable ? TextDecoration.underline : TextDecoration.none,
                                    fontSize: 12,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
