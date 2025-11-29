// lib/features/settings/presentation/pages/delete_account_screen.dart
import 'package:app/app/routes/route_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/service_locator.dart';
import '../../profile/domain/usecases/auth_usecases.dart';
import '../../profile/presentation/bloc/profile_bloc.dart';
import '../../profile/presentation/bloc/profile_event.dart';
import '../../profile/presentation/bloc/profile_state.dart';
import '../widgets/action_buttons.dart';
import '../widgets/info_card.dart';
import '../widgets/page_header.dart';
import '../widgets/password_field.dart';

class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc(),
      child: const _DeleteAccountView(),
    );
  }
}

class _DeleteAccountView extends StatefulWidget {
  const _DeleteAccountView();

  @override
  State<_DeleteAccountView> createState() => _DeleteAccountViewState();
}

class _DeleteAccountViewState extends State<_DeleteAccountView> {
  bool _isDeleting = false;
  String? _userEmail;
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _checkAuthAndProceed();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _checkAuthAndProceed() async {
    final isLoggedIn = await sl<CheckAuthStateUseCase>().call(param: null);

    if (!isLoggedIn) {
      _showSnackBar('Please log in first', isError: true);
      if (mounted) context.pop();
      return;
    }

    final email = await sl<GetCurrentUserEmailUseCase>().call(param: null);
    if (email == null) {
      _showSnackBar('Unable to get user email', isError: true);
      if (mounted) context.pop();
      return;
    }

    setState(() => _userEmail = email);
  }

  Future<void> _onDelete() async {
    final password = _passwordController.text.trim();

    if (password.isEmpty) {
      _showSnackBar('Please enter your password', isError: true);
      return;
    }

    setState(() => _isDeleting = true);
    context.read<ProfileBloc>().add(DeleteAccountEvent(password: password));
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_userEmail == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Delete Account'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _isDeleting ? null : () => context.pop(),
        ),
      ),
      body: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is AccountDeleted) {
            _showSnackBar('Account deleted successfully');
            context.go(MyRouteNames.notes);
          } else if (state is ProfileError) {
            setState(() => _isDeleting = false);
            _showSnackBar(state.message, isError: true);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const PageHeader(
                icon: Icons.warning_rounded,
                iconColor: Colors.red,
                title: 'Delete Account?',
                titleSize: 28,
              ),
              const SizedBox(height: 24),
              _EmailDisplay(email: _userEmail!),
              const SizedBox(height: 20),
              InfoCard(
                icon: Icons.error_outline,
                iconColor: Colors.red.shade700,
                backgroundColor: Colors.red.shade50,
                borderColor: Colors.red.shade200,
                title: 'This action is permanent',
                titleColor: Colors.red.shade900,
                children: [
                  _WarningItem('Firebase account will be deleted'),
                  _WarningItem('All cloud data will be lost'),
                  _WarningItem('All PINs will be removed'),
                  _WarningItem('Security questions will be deleted'),
                  _WarningItem('All notes and local data will be cleared'),
                  const SizedBox(height: 8),
                  Text(
                    'This cannot be undone.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Enter your password to confirm deletion',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 12),
              PasswordField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                onToggleVisibility: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                onFieldSubmitted: (_) => _onDelete(),
              ),
              const SizedBox(height: 24),
              ActionButtons(
                onCancel: _isDeleting ? null : () => context.pop(),
                onConfirm: _isDeleting ? null : _onDelete,
                confirmText: 'Delete Forever',
                isLoading: _isDeleting,
                confirmColor: Colors.red.shade600,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmailDisplay extends StatelessWidget {
  final String email;

  const _EmailDisplay({required this.email});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.email_outlined, size: 18, color: Colors.grey.shade700),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              email,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _WarningItem extends StatelessWidget {
  final String text;

  const _WarningItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Colors.red.shade700,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: Colors.red.shade900,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
