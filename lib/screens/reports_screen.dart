import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/presence_record.dart';
import '../providers/data_provider.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<PresenceRecord> records = Provider.of<DataProvider>(context).presenceRecords;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios Gerais'),
      ),
      body: records.isEmpty
          ? const Center(child: Text('Nenhum registro de presença encontrado no sistema.'))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];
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
                              Text(
                                "Local: ${record.location}",
                                style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                                overflow: TextOverflow.ellipsis,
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
