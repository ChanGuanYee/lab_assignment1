import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'image_generation_service.dart';
import 'firebase_ai_logic.dart';
import 'result_screen.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _participantsController = TextEditingController();
  final TextEditingController _themeController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _durationController.dispose();
    _budgetController.dispose();
    _participantsController.dispose();
    _themeController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _generateEventDetails() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final duration = _durationController.text;
      final budget = _budgetController.text;
      final participants = _participantsController.text;
      final theme = _themeController.text;
      final location = _locationController.text;

      final imagePrompt = "A professional, eye-catching event poster for a student event. Theme: $theme. Location: $location. No text on image.";
      final textPrompt = """
        You are an event planner. Generate a plan for a student event based on these parameters:
        - Theme: $theme
        - Duration: $duration hours
        - Budget: RM $budget
        - Expected Participants: $participants
        - Location: $location

        Provide the output strictly in the following JSON format:
        {
          "event_title": "...",
          "schedule": ["09:00 - Activity 1", "10:00 - Activity 2"],
          "budget_breakdown": ["Food: RM 100", "Decor: RM 50"],
          "marketing_tips": ["Tip 1", "Tip 2"]
        }
        """;

      final results = await Future.wait([
        ImageGenerationService.generateImage(imagePrompt),
        FirebaseAILogic.generateSuggestions(textPrompt),
      ]);

      final Uint8List? imageBytes = results[0] as Uint8List?;
      final Map<String, dynamic>? suggestions = results[1] as Map<String, dynamic>?;

      if (mounted) {
        setState(() => _isLoading = false);

        if (imageBytes != null && suggestions != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ResultScreen(
                imageBytes: imageBytes,
                suggestions: suggestions,
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Generation failed. Please check your API key or network connection.')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Event Planner Setup')),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('We are currently using AI to generate posters and proposals...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _themeController,
                      decoration: const InputDecoration(labelText: 'Event Theme', border: OutlineInputBorder()),
                      validator: (value) => value!.isEmpty ? 'This field is mandatory' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(labelText: 'Event Location', border: OutlineInputBorder()),
                      validator: (value) => value!.isEmpty ? 'This field is mandatory' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _durationController,
                            decoration: const InputDecoration(labelText: 'Duration', border: OutlineInputBorder()),
                            keyboardType: TextInputType.number,
                            validator: (value) => value!.isEmpty ? 'This field is mandatory' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _budgetController,
                            decoration: const InputDecoration(labelText: 'Budget', border: OutlineInputBorder()),
                            keyboardType: TextInputType.number,
                            validator: (value) => value!.isEmpty ? 'This field is mandatory' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _participantsController,
                      decoration: const InputDecoration(labelText: 'Expected Participants', border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                      validator: (value) => value!.isEmpty ? 'This field is mandatory' : null,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _generateEventDetails,
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: const Text('Generate Event Plan & Poster', style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}