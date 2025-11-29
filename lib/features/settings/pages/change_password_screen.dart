// lib/features/settings/presentation/pages/change_password_screen.dart
import 'dart:async';

import 'package:app/app/routes/route_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/service_locator.dart';
import '../../profile/domain/usecases/auth_usecases.dart';
import '../../profile/presentation/bloc/profile_bloc.dart';
import '../../profile/presentation/bloc/profile_event.dart';
import '../../profile/presentation/bloc/profile_state.dart';
import '../../sync/domain/usecases/sync_usecases.dart';
import '../widgets/action_buttons.dart';
import '../widgets/info_card.dart';
import '../widgets/page_header.dart';
import '../widgets/password_field.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc(),
      child: const _ChangePasswordView(),
    );
  }
}

class _ChangePasswordView extends StatefulWidget {
  const _ChangePasswordView();

  @override
  State<_ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<_ChangePasswordView>
    with WidgetsBindingObserver {
  bool _isLoading = false;
  bool _canResend = true;
  int _countdown = 60;
  Timer? _timer;
  String? _userEmail;
  String? _currentPassword;
  bool _passwordFieldLocked = false;
  bool _isCheckingPassword = false;
  int _checkCounter = 0;
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAuthAndProceed();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _currentPassword != null &&
        !_isCheckingPassword &&
        _passwordFieldLocked) {
      _checkIfPasswordChanged();
    }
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

  Future<void> _onPasswordConfirm() async {
    final password = _passwordController.text.trim();

    if (password.isEmpty) {
      _showSnackBar('Please enter your password', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Try to reauthenticate
      final success = await _reauthenticateUser(password);

      if (success) {
        setState(() {
          _currentPassword = password;
          _isLoading = false;
          _passwordFieldLocked = true;
        });
        // Send reset email immediately after successful authentication
        _sendResetEmail();
      } else {
        setState(() => _isLoading = false);
        _showSnackBar('Invalid password. Please try again.', isError: true);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Authentication failed. Please try again.', isError: true);
    }
  }

  Future<bool> _reauthenticateUser(String password) async {
    try {
      final result = await sl<CheckIfPasswordChangedUseCase>().call(
        param: password,
      );
      // If password hasn't changed (result is false), authentication is successful
      return !result;
    } catch (e) {
      return false;
    }
  }

  Future<void> _checkIfPasswordChanged() async {
    if (_currentPassword == null) return;

    setState(() => _isCheckingPassword = true);

    final passwordChanged = await sl<CheckIfPasswordChangedUseCase>().call(
      param: _currentPassword!,
    );

    setState(() => _isCheckingPassword = false);

    if (passwordChanged && mounted) {
      _timer?.cancel();
      _showSuccessAndLogout();
    }
  }

  void _startCountdownAndPasswordCheck() {
    setState(() {
      _canResend = false;
      _countdown = 60;
      _checkCounter = 0;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _checkCounter++;

      // Check password every 5 seconds in background
      if (_checkCounter % 5 == 0) {
        _checkIfPasswordChanged();
      }

      // Update countdown
      if (_countdown == 0) {
        timer.cancel();
        if (mounted) {
          setState(() => _canResend = true);
        }
      } else {
        if (mounted) {
          setState(() => _countdown--);
        }
      }
    });
  }

  Future<void> _showSuccessAndLogout() async {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Password changed successfully! Please log in with your new password.',
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 500));

    await sl<ClearAllLocalDataUseCase>().call(param: null);
    await sl<LogoutUseCase>().call(param: null);

    if (mounted) {
      context.go(MyRouteNames.notes);
    }
  }

  Future<void> _sendResetEmail() async {
    if (_userEmail == null || _userEmail!.isEmpty) {
      _showSnackBar(
        'Unable to get your email. Please try again later.',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);
    context.read<ProfileBloc>().add(SendPasswordResetEvent(_userEmail!));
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
        title: const Text('Change Password'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is PasswordResetSent) {
            setState(() => _isLoading = false);
            _startCountdownAndPasswordCheck();
            _showSnackBar(
              'Password reset link sent to ${state.email}. Check your inbox.',
            );
          } else if (state is ProfileError) {
            setState(() => _isLoading = false);
            _showSnackBar(state.message, isError: true);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const PageHeader(
                icon: Icons.lock_reset,
                iconColor: Color(0xFF6A4C9C),
                title: 'Change Password',
              ),
              const SizedBox(height: 24),
              _EmailDisplay(email: _userEmail!),
              const SizedBox(height: 16),
              Text(
                _passwordFieldLocked
                    ? 'Password reset link sent to your email. You\'ll be automatically logged out once you change your password.'
                    : 'Enter your current password to receive a password reset link.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (_passwordFieldLocked)
                InfoCard(
                  icon: Icons.info_outline,
                  iconColor: Colors.blue.shade700,
                  backgroundColor: Colors.blue.shade50,
                  borderColor: Colors.blue.shade200,
                  message:
                      'Monitoring for password change. You\'ll be logged out automatically once password is changed.',
                  textColor: Colors.blue.shade900,
                )
              else
                PasswordField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  onToggleVisibility: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  onFieldSubmitted: (_) => _onPasswordConfirm(),
                ),
              const SizedBox(height: 24),
              ActionButtons(
                onCancel: _isLoading ? null : () => context.pop(),
                onConfirm: _passwordFieldLocked
                    ? (_isLoading || !_canResend ? null : _sendResetEmail)
                    : (_isLoading ? null : _onPasswordConfirm),
                confirmText: _passwordFieldLocked
                    ? (_canResend ? 'Resend Link' : 'Resend ($_countdown)')
                    : 'Continue',
                isLoading: _isLoading,
                confirmColor: const Color(0xFF6A4C9C),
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
