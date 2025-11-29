// lib/features/security/presentation/screens/pin_reset_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../bloc/security_cubit.dart';
import '../bloc/security_state.dart';
import '../widgets/pin_input_widget.dart';
import '../widgets/security_questions_widget.dart';

enum ResetType { originalOnly, stealthOnly, both, securityQuestions }

class PinResetScreen extends StatefulWidget {
  final ResetType resetType;

  const PinResetScreen({super.key, required this.resetType});

  @override
  State<PinResetScreen> createState() => _PinResetScreenState();
}

class _PinResetScreenState extends State<PinResetScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // PIN values
  String _originalPin = '';
  String _originalPinConfirm = '';
  String _stealthPin = '';
  String _stealthPinConfirm = '';

  // Security Questions
  final List<String?> _selectedQuestions = [null, null, null];
  final List<TextEditingController> _answerControllers = List.generate(
    3,
    (_) => TextEditingController(),
  );
  final _formKey = GlobalKey<FormState>();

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

  late final int _totalPages;

  @override
  void initState() {
    super.initState();
    _totalPages = _calculateTotalPages();
  }

  int _calculateTotalPages() {
    switch (widget.resetType) {
      case ResetType.originalOnly:
        return 2; // PIN + Confirm
      case ResetType.stealthOnly:
        return 2; // PIN + Confirm
      case ResetType.both:
        return 4; // Original PIN + Confirm + Stealth PIN + Confirm
      case ResetType.securityQuestions:
        return 1; // Just questions page
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (var controller in _answerControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  List<Widget> _buildPages() {
    List<Widget> pages = [];

    switch (widget.resetType) {
      case ResetType.originalOnly:
        pages.add(_buildPinPage('Reset Original PIN', isOriginal: true));
        pages.add(
          _buildPinConfirmPage('Confirm Original PIN', isOriginal: true),
        );
        break;

      case ResetType.stealthOnly:
        pages.add(_buildPinPage('Reset Stealth PIN', isOriginal: false));
        pages.add(
          _buildPinConfirmPage('Confirm Stealth PIN', isOriginal: false),
        );
        break;

      case ResetType.both:
        pages.add(_buildPinPage('Reset Original PIN', isOriginal: true));
        pages.add(
          _buildPinConfirmPage('Confirm Original PIN', isOriginal: true),
        );
        pages.add(_buildPinPage('Reset Stealth PIN', isOriginal: false));
        pages.add(
          _buildPinConfirmPage('Confirm Stealth PIN', isOriginal: false),
        );
        break;

      case ResetType.securityQuestions:
        pages.add(_buildSecurityQuestionsPage());
        break;
    }

    return pages;
  }

  Widget _buildPinPage(String title, {required bool isOriginal}) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isOriginal
                ? 'Enter your new 4-digit PIN. You\'ll use this PIN every time you log in.'
                : 'Enter your new Stealth PIN. This PIN unlocks the hidden version of Brave Haven.',
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 40),
          PinInputWidget(
            onPinComplete: (pin) {
              setState(() {
                if (isOriginal) {
                  _originalPin = pin;
                } else {
                  _stealthPin = pin;
                }
              });
            },
            onButtonPressed: () => _onNext(isOriginal),
            buttonText: 'Next',
          ),
        ],
      ),
    );
  }

  Widget _buildPinConfirmPage(String title, {required bool isOriginal}) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Re-enter your PIN to confirm. This ensures you\'ve set it correctly.',
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 40),
          PinInputWidget(
            onPinComplete: (pin) {
              setState(() {
                if (isOriginal) {
                  _originalPinConfirm = pin;
                } else {
                  _stealthPinConfirm = pin;
                }
              });
            },
            onButtonPressed: () => _onConfirm(isOriginal),
            buttonText: (_currentPage == _totalPages - 1) ? 'Finish' : 'Next',
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityQuestionsPage() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Reset Security Questions',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Set up new security questions to recover your PIN if you forget it.',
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
            primaryColor: const Color(0xFF6A4C9C),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _onSaveSecurityQuestions,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6A4C9C),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Save & Finish',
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
    );
  }

  void _onNext(bool isOriginal) {
    final pin = isOriginal ? _originalPin : _stealthPin;

    if (pin.length != 4) {
      _showSnackBar('Please enter 4-digit PIN');
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() => _currentPage++);
  }

  void _onConfirm(bool isOriginal) {
    final pin = isOriginal ? _originalPin : _stealthPin;
    final confirmPin = isOriginal ? _originalPinConfirm : _stealthPinConfirm;

    if (confirmPin.length != 4) {
      _showSnackBar('Please enter 4-digit PIN');
      return;
    }

    if (pin != confirmPin) {
      _showSnackBar('PINs do not match');
      return;
    }

    // Check if stealth and original are the same (only for both reset)
    if (widget.resetType == ResetType.both && !isOriginal) {
      if (_stealthPin == _originalPin) {
        _showSnackBar('Stealth PIN must be different from Original PIN');
        return;
      }
    }

    // Save the PIN - the listener will handle navigation
    if (isOriginal) {
      context.read<SecurityCubit>().saveOriginalPin(pin);
    } else {
      context.read<SecurityCubit>().saveStealthPin(pin);
    }
  }

  void _onSaveSecurityQuestions() {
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

  void _onFinish() {
    _showSuccessSnackBar(_getSuccessMessage());
    context.goNamed(
      MyRouteNames.notes,
      extra: {'cubit': context.read<SecurityCubit>()},
    );
  }

  String _getSuccessMessage() {
    switch (widget.resetType) {
      case ResetType.originalOnly:
        return 'Original PIN reset successfully';
      case ResetType.stealthOnly:
        return 'Stealth PIN reset successfully';
      case ResetType.both:
        return 'Both PINs reset successfully';
      case ResetType.securityQuestions:
        return 'Security questions updated successfully';
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green.shade600),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SecurityCubit, SecurityState>(
      listener: (context, state) {
        if (state is SecurityError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red.shade600,
            ),
          );
        } else if (state is SecurityQuestionsSaved) {
          _onFinish();
        } else if (state is PinSaved) {
          // PIN saved successfully, move to next page or finish
          if (_currentPage == _totalPages - 1) {
            _onFinish();
          } else {
            _pageController.nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
            setState(() => _currentPage++);
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {
              if (_currentPage > 0) {
                _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
                setState(() => _currentPage--);
              } else {
                context.pop();
              }
            },
          ),
          title: widget.resetType == ResetType.securityQuestions
              ? null
              : Text(
                  'Step ${_currentPage + 1} of $_totalPages',
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                ),
        ),
        body: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: _buildPages(),
        ),
      ),
    );
  }
}
