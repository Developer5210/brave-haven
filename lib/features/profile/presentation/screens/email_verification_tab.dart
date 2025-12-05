import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/text_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/button.dart';
import '../../../../shared/widgets/spaces.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class EmailVerificationWidget extends StatefulWidget {
  final String email;

  const EmailVerificationWidget({super.key, required this.email});

  @override
  State<EmailVerificationWidget> createState() =>
      _EmailVerificationWidgetState();
}

class _EmailVerificationWidgetState extends State<EmailVerificationWidget> {
  int _remainingSeconds = 0;
  Timer? _timer;
  bool _initialEmailSent = false;

  @override
  void initState() {
    super.initState();
    // Start timer on initial load (email was already sent on signup/login)
    if (!_initialEmailSent) {
      _startTimer();
      _initialEmailSent = true;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _remainingSeconds = 60;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) {
        // Only listen to verification-specific states
        if (current is EmailVerificationSent) return true;
        if (current is EmailVerificationChecked) return true;
        if (current is ProfileError &&
            previous is ProfileLoading &&
            previous.message != null &&
            (previous.message!.contains('verification') ||
                previous.message!.contains('Checking'))) {
          return true;
        }
        return false;
      },
      listener: (context, state) {
        if (state is EmailVerificationSent) {
          _startTimer();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Verification email sent to ${state.email}'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }

        if (state is EmailVerificationChecked) {
          if (state.isVerified) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
            // ONLY reload if verified - this will trigger parent to show SyncTab
            Future.delayed(Duration(milliseconds: 500), () {
              if (context.mounted) {
                context.read<ProfileBloc>().add(LoadProfileEvent());
              }
            });
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.orange,
                behavior: SnackBarBehavior.floating,
              ),
            );
            // Stay on current screen - don't reload
          }
        }

        if (state is ProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          final isLoading = state is ProfileLoading;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Email Icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: MyAppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.mark_email_unread_outlined,
                    size: 60,
                    color: MyAppColors.primary,
                  ),
                ),
                const SpaceH32(),

                // Title
                Text(
                  'Verify Your Email',
                  style: AppStyles.heading2(color: MyAppColors.textPrimary),
                  textAlign: TextAlign.center,
                ),
                const SpaceH16(),

                // Subtitle
                Text(
                  'A verification link has been sent to',
                  style: AppStyles.body2(color: MyAppColors.textGrey),
                  textAlign: TextAlign.center,
                ),
                const SpaceH8(),
                Text(
                  widget.email,
                  style: AppStyles.body(
                    color: MyAppColors.primary,
                  ).copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SpaceH8(),
                Text(
                  'Please verify your email to continue',
                  style: AppStyles.body2(color: MyAppColors.textGrey),
                  textAlign: TextAlign.center,
                ),
                const SpaceH40(),

                // Check Verification Button
                MyButtons.basic(
                  height: 55,
                  onPressed: isLoading
                      ? () {}
                      : () {
                          context.read<ProfileBloc>().add(
                            CheckEmailVerificationEvent(),
                          );
                        },
                  title: isLoading
                      ? 'Checking...'
                      : 'I\'ve Verified - Check Now',
                ),
                const SpaceH16(),

                // Resend Button with Timer
                MyButtons.outline(
                  height: 55,
                  borderColor: _remainingSeconds > 0
                      ? MyAppColors.textGrey
                      : MyAppColors.primary,
                  textColor: _remainingSeconds > 0
                      ? MyAppColors.textGrey
                      : MyAppColors.primary,
                  onPressed: _remainingSeconds > 0 || isLoading
                      ? () {}
                      : () {
                          context.read<ProfileBloc>().add(
                            SendEmailVerificationEvent(),
                          );
                        },
                  title: _remainingSeconds > 0
                      ? 'Resend Email (0:${_remainingSeconds.toString().padLeft(2, '0')})'
                      : 'Resend Email',
                ),
                const SpaceH16(),

                // Back to Auth Button
                TextButton(
                  onPressed: isLoading
                      ? null
                      : () => context.read<ProfileBloc>().add(LogoutEvent()),
                  child: Text(
                    'Logout & Back to Login',
                    style: AppStyles.body2(
                      color: MyAppColors.primary,
                    ).copyWith(decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
