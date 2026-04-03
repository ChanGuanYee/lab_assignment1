import 'package:flutter/material.dart';
import 'dart:typed_data';

class ResultScreen extends StatelessWidget {
  final Uint8List imageBytes;
  final Map<String, dynamic> suggestions;

  const ResultScreen({
    super.key,
    required this.imageBytes,
    required this.suggestions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Generated Event Plan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Event Poster',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                imageBytes,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),

            Text(
              suggestions['event_title'] ?? 'Generated Event Plan',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.deepPurple),
            ),
            const SizedBox(height: 16),

            _buildSectionTitle('Proposed Schedule'),
            _buildListSection(suggestions['schedule']),

            _buildSectionTitle('Budget Breakdown'),
            _buildListSection(suggestions['budget_breakdown']),

            _buildSectionTitle('Marketing Tips'),
            _buildListSection(suggestions['marketing_tips']),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildListSection(dynamic items) {
    if (items == null || items is! List || items.isEmpty) {
      return const Text('No further details are available at present.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map<Widget>((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6.0, left: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('• ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              Expanded(child: Text(item.toString(), style: const TextStyle(fontSize: 16))),
            ],
          ),
        );
      }).toList(),
    );
  }
}