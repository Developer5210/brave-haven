// lib/features/security/presentation/screens/security_questions_setup_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../bloc/security_cubit.dart';
import '../bloc/security_state.dart';
import '../widgets/security_questions_widget.dart';

class SecurityQuestionsSetupScreen extends StatefulWidget {
  const SecurityQuestionsSetupScreen({super.key});

  @override
  State<SecurityQuestionsSetupScreen> createState() =>
      _SecurityQuestionsSetupScreenState();
}

class _SecurityQuestionsSetupScreenState
    extends State<SecurityQuestionsSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final List<TextEditingController> _answerControllers = List.generate(
    3,
    (_) => TextEditingController(),
  );

  final List<String> _predefinedQuestions = [
    "What was the name of your first pet?",
    "In which city were you born?",
    "What is your mother's maiden name?",
    "What was the name of your first school?",
    "What is your favorite book?",
    "What was your childhood nickname?",
    "What is the name of your favorite teacher?",
    "What street did you grow up on?",
  ];

  final List<String?> _selectedQuestions = [null, null, null];

  @override
  void dispose() {
    for (var controller in _answerControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onSave() {
    if (_formKey.currentState!.validate()) {
      final questionsAndAnswers = <Map<String, String>>[];

      for (int i = 0; i < 3; i++) {
        questionsAndAnswers.add({
          'question': _selectedQuestions[i]!,
          'answer': _answerControllers[i].text.trim(),
        });
      }

      context.read<SecurityCubit>().saveSecurityQuestions(questionsAndAnswers);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SecurityCubit, SecurityState>(
      listener: (context, state) {
        if (state is SecurityQuestionsSaved) {
          context.goNamed(MyRouteNames.protected);
        } else if (state is SecurityError) {
          _showSnackBar(state.message);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => context.pop(),
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Text(
                'Security Questions',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Set up 3 security questions to recover your PIN if you forget it. Choose questions only you know the answer to.',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 32),
              SecurityQuestionsWidget(
                predefinedQuestions: _predefinedQuestions,
                selectedQuestions: _selectedQuestions,
                answerControllers: _answerControllers,
                onQuestionChanged: (index, value) {
                  setState(() {
                    _selectedQuestions[index] = value;
                  });
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6A4C9C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save & Continue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
