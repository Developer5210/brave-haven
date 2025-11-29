// lib/features/security/presentation/widgets/security_questions_widget.dart
import 'package:flutter/material.dart';

class SecurityQuestionsWidget extends StatelessWidget {
  final List<String> predefinedQuestions;
  final List<String?> selectedQuestions;
  final List<TextEditingController> answerControllers;
  final Function(int index, String? value) onQuestionChanged;
  final Color? primaryColor;

  const SecurityQuestionsWidget({
    super.key,
    required this.predefinedQuestions,
    required this.selectedQuestions,
    required this.answerControllers,
    required this.onQuestionChanged,
    this.primaryColor,
  });

  Color get _primaryColor => primaryColor ?? const Color(0xFF6A4C9C);

  @override
  Widget build(BuildContext context) {
    return Column(children: List.generate(3, (i) => _buildQuestionField(i)));
  }

  Widget _buildQuestionField(int index) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Question ${index + 1}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        _buildQuestionDropdown(index),
        const SizedBox(height: 16),
        _buildAnswerField(index),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildQuestionDropdown(int index) {
    return DropdownButtonFormField<String>(
      value: selectedQuestions[index],
      isExpanded: true,
      decoration: InputDecoration(
        hintText: 'Select a question',
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 16,
        ),
        border: _buildBorder(Colors.grey.shade300),
        enabledBorder: _buildBorder(Colors.grey.shade300),
        focusedBorder: _buildBorder(_primaryColor, width: 2),
      ),
      items: predefinedQuestions
          .where(
            (q) =>
                !selectedQuestions.contains(q) || selectedQuestions[index] == q,
          )
          .map(
            (question) => DropdownMenuItem(
              value: question,
              child: Text(
                question,
                style: const TextStyle(fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: (value) => onQuestionChanged(index, value),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select a question';
        }
        return null;
      },
    );
  }

  Widget _buildAnswerField(int index) {
    return TextFormField(
      maxLength: 10,
      controller: answerControllers[index],
      textInputAction: index == 2 ? TextInputAction.done : TextInputAction.next,
      decoration: InputDecoration(
        hintText: 'Your answer',
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 16,
        ),
        border: _buildBorder(Colors.grey.shade300),
        enabledBorder: _buildBorder(Colors.grey.shade300),
        focusedBorder: _buildBorder(_primaryColor, width: 2),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter an answer';
        }
        if (value.trim().length < 2) {
          return 'Answer must be at least 2 characters';
        }
        return null;
      },
    );
  }

  OutlineInputBorder _buildBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
