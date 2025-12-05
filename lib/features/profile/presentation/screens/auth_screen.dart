import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/text_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/strings.dart';
import '../../../../shared/widgets/auth_bg_widget.dart';
import '../../../../shared/widgets/button.dart';
import '../../../../shared/widgets/custom_field_widget.dart';
import '../../../../shared/widgets/spaces.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class LoginSignupScreen extends StatelessWidget {
  final ProfileBloc bloc;
  final int initialTab;

  const LoginSignupScreen({super.key, required this.bloc, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: bloc..add(LoadProfileEvent()),
      child: _LoginSignupContent(initialTab: initialTab),
    );
  }
}

class _LoginSignupContent extends StatefulWidget {
  final int initialTab;

  const _LoginSignupContent({required this.initialTab});

  @override
  State<_LoginSignupContent> createState() => _LoginSignupContentState();
}

class _LoginSignupContentState extends State<_LoginSignupContent> {
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  void _onTabChanged(int index) {
    setState(() {
      _selectedTab = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) {
        if (current is ProfileError && (previous is ProfileLoading)) {
          return true;
        }
        if (current is ProfileSuccess && (previous is ProfileLoading)) {
          return true;
        }
        return false;
      },
      listener: (context, state) {
        if (state is ProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }

        if (state is ProfileSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: state.isEmailVerified
                  ? Colors.green
                  : Colors.orange,
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: state.isEmailVerified ? 2 : 4),
            ),
          );
          // Navigate back with success flag (verification screen will show if needed)
          Navigator.pop(context, true);
        }
      },
      child: AuthBgWidget(
        bnText1: 'Log In',
        bnText2: "Sign Up",
        pressed1: () => _onTabChanged(0),
        pressed2: () => _onTabChanged(1),
        selectedTab: _selectedTab,
        children: [
          LoginTab(onForgotPassword: () => _onTabChanged(2)),
          const SignupTab(),
          ForgotPasswordTab(onBackToLogin: () => _onTabChanged(0)),
        ],
      ),
    );
  }
}

class AuthTitleWidget extends StatelessWidget {
  final String title;
  final String subTitle;

  const AuthTitleWidget({
    super.key,
    required this.title,
    required this.subTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
          child: Text(
            title,
            style: AppStyles.heading2(color: MyAppColors.textPrimary),
          ),
        ),
        const SpaceH10(),
        Text(
          subTitle,
          style: AppStyles.body2(color: MyAppColors.textGrey),
          textAlign: TextAlign.center,
        ),
        const SpaceH10(),
      ],
    );
  }
}

class LoginTab extends StatefulWidget {
  final VoidCallback onForgotPassword;

  const LoginTab({super.key, required this.onForgotPassword});

  @override
  State<LoginTab> createState() => _LoginTabState();
}

class _LoginTabState extends State<LoginTab> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        // Pre-fill email from local DB
        if (state is ProfileLoaded || state is ProfileEmpty) {
          if (state is ProfileLoaded && _emailController.text.isEmpty) {
            _emailController.text = state.user.email;
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is ProfileLoading;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthTitleWidget(
                  title: Strings.logIn,
                  subTitle: Strings.logInTag,
                ),
                const SizedBox(height: 32),
                Text("Email Address", style: AppStyles.body2()),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _emailController,
                  showCustomPrefixIcon: true,
                  inputType: TextInputType.emailAddress,
                  hintText: 'Enter Your Email',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                    ).hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text("Password", style: AppStyles.body2()),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _passwordController,
                  showCustomPrefixIcon: true,
                  obscureText: true,
                  hintText: 'Enter Your Password',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                // Forgot Password Link
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: widget.onForgotPassword,
                    child: Text(
                      'Forgot Password?',
                      style: AppStyles.body2(
                        color: MyAppColors.primary,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                MyButtons.basic(
                  height: 55,
                  onPressed: isLoading
                      ? () {}
                      : () {
                          if (_formKey.currentState!.validate()) {
                            context.read<ProfileBloc>().add(
                              LoginEvent(
                                email: _emailController.text.trim(),
                                password: _passwordController.text,
                              ),
                            );
                          }
                        },
                  title: isLoading ? 'Logging in...' : 'Sign in',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// SignupTab remains exactly the same as your original code
class SignupTab extends StatefulWidget {
  const SignupTab({super.key});

  @override
  State<SignupTab> createState() => _SignupTabState();
}

class _SignupTabState extends State<SignupTab> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _agreedToTerms = false;

  int _nameCharCount = 0;
  int _phoneCharCount = 0;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_updateNameCharCount);
    _phoneController.addListener(_updatePhoneCharCount);
  }

  @override
  void dispose() {
    _nameController.removeListener(_updateNameCharCount);
    _phoneController.removeListener(_updatePhoneCharCount);
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _updateNameCharCount() {
    setState(() {
      _nameCharCount = _nameController.text.length;
    });
  }

  void _updatePhoneCharCount() {
    setState(() {
      _phoneCharCount = _phoneController.text.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileLoaded) {
          if (_nameController.text.isEmpty) {
            _nameController.text = state.user.name;
            _phoneController.text = state.user.phoneNumber ?? '';
            _emailController.text = state.user.email;
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is ProfileLoading;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthTitleWidget(
                  title: Strings.signUp,
                  subTitle: Strings.signUpTag,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Name", style: AppStyles.body2()),
                    Text(
                      "$_nameCharCount/50",
                      style: TextStyle(
                        fontSize: 12,
                        color: _nameCharCount > 50 ? Colors.red : Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _nameController,
                  showCustomPrefixIcon: true,
                  inputType: TextInputType.name,
                  hintText: 'Enter Your Name',
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                    LengthLimitingTextInputFormatter(50),
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your name';
                    }
                    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
                      return 'Name must contain only alphabets';
                    }
                    if (value.trim().length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Phone Number (Optional)", style: AppStyles.body2()),
                    Text(
                      "$_phoneCharCount/16",
                      style: TextStyle(
                        fontSize: 12,
                        color: _phoneCharCount > 16 ? Colors.red : Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _phoneController,
                  showCustomPrefixIcon: true,
                  inputType: TextInputType.phone,
                  hintText: '+1234567890',
                  inputFormatters: [
                    _PhoneNumberFormatter(),
                    LengthLimitingTextInputFormatter(16),
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return null;
                    }

                    final cleaned = value.replaceAll(' ', '');

                    if (!cleaned.startsWith('+')) {
                      return 'Phone must start with +';
                    }

                    if (cleaned.split('+').length - 1 > 1) {
                      return 'Phone can have only one +';
                    }

                    final digits = cleaned.substring(1);
                    if (!RegExp(r'^\d+$').hasMatch(digits)) {
                      return 'Invalid phone format';
                    }

                    if (digits.length < 10) {
                      return 'Phone must be at least 10 digits';
                    }
                    if (digits.length > 15) {
                      return 'Phone must not exceed 15 digits';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text("Email Address", style: AppStyles.body2()),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _emailController,
                  showCustomPrefixIcon: true,
                  inputType: TextInputType.emailAddress,
                  hintText: 'Enter Email Address',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                    ).hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text("Password", style: AppStyles.body2()),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _passwordController,
                  showCustomPrefixIcon: true,
                  obscureText: true,
                  hintText: 'Enter Password',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text("Confirm Password", style: AppStyles.body2()),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _confirmPasswordController,
                  showCustomPrefixIcon: true,
                  obscureText: true,
                  hintText: 'Confirm Password',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(
                      value: _agreedToTerms,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _agreedToTerms = value!;
                        });
                      },
                      activeColor: MyAppColors.primary,
                    ),
                    Expanded(
                      child: Text(
                        "By creating an account you agree to our Terms and Conditions/privacy policy",
                        style: AppStyles.body3(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                MyButtons.basic(
                  height: 55,
                  onPressed: () {
                    if (!isLoading) {
                      if (!_agreedToTerms) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please accept the Terms and Conditions to continue',
                            ),
                            backgroundColor: Colors.red,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      } else if (_formKey.currentState!.validate()) {
                        context.read<ProfileBloc>().add(
                          SignUpEvent(
                            name: _nameController.text.trim(),
                            email: _emailController.text.trim(),
                            phone: _phoneController.text.trim().isEmpty
                                ? null
                                : _phoneController.text.trim(),
                            password: _passwordController.text,
                          ),
                        );
                      }
                    }
                  },
                  title: isLoading ? 'Creating account...' : 'Sign Up',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ========== NEW: Forgot Password Tab ==========
class ForgotPasswordTab extends StatefulWidget {
  final VoidCallback onBackToLogin;

  const ForgotPasswordTab({super.key, required this.onBackToLogin});

  @override
  State<ForgotPasswordTab> createState() => _ForgotPasswordTabState();
}

class _ForgotPasswordTabState extends State<ForgotPasswordTab> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _emailSent = false;
  int _remainingSeconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _emailController.dispose();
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
      listener: (context, state) {
        if (state is PasswordResetSent) {
          setState(() {
            _emailSent = true;
          });
          _startTimer();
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

          if (_emailSent) {
            // Show success message screen
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Success Icon
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.mark_email_read_outlined,
                      size: 60,
                      color: Colors.green,
                    ),
                  ),
                  const SpaceH32(),

                  Text(
                    'Reset Link Sent!',
                    style: AppStyles.heading2(color: MyAppColors.textPrimary),
                    textAlign: TextAlign.center,
                  ),
                  const SpaceH16(),

                  Text(
                    'Password reset link has been sent to',
                    style: AppStyles.body2(color: MyAppColors.textGrey),
                    textAlign: TextAlign.center,
                  ),
                  const SpaceH8(),
                  Text(
                    _emailController.text.trim(),
                    style: AppStyles.body(
                      color: MyAppColors.primary,
                    ).copyWith(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SpaceH8(),
                  Text(
                    'Please check your email and follow the instructions to reset your password',
                    style: AppStyles.body2(color: MyAppColors.textGrey),
                    textAlign: TextAlign.center,
                  ),
                  const SpaceH40(),

                  // Resend Button with Timer
                  MyButtons.outline(
                    height: 55,
                    borderColor: MyAppColors.primary,
                    textColor: _remainingSeconds > 0
                        ? MyAppColors.textGrey
                        : MyAppColors.primary,
                    onPressed: _remainingSeconds > 0 || isLoading
                        ? () {}
                        : () {
                            context.read<ProfileBloc>().add(
                              SendPasswordResetEvent(
                                _emailController.text.trim(),
                              ),
                            );
                          },
                    title: _remainingSeconds > 0
                        ? 'Resend Link (0:${_remainingSeconds.toString().padLeft(2, '0')})'
                        : 'Resend Link',
                  ),
                  const SpaceH16(),

                  // Back to Login Button
                  MyButtons.basic(
                    height: 55,
                    onPressed: () {
                      setState(() {
                        _emailSent = false;
                      });
                      widget.onBackToLogin();
                    },
                    title: 'Back to Login',
                  ),
                ],
              ),
            );
          }

          // Show email input form
          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AuthTitleWidget(
                        title: 'Reset Password',
                        subTitle:
                            'Enter your email address and we\'ll send you a reset link',
                      ),
                      const SizedBox(height: 32),

                      // Email Icon
                      Center(
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: MyAppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.lock_reset,
                            size: 50,
                            color: MyAppColors.primary,
                          ),
                        ),
                      ),
                      const SpaceH32(),

                      Text("Email Address", style: AppStyles.body2()),
                      const SizedBox(height: 8),
                      CustomTextField(
                        controller: _emailController,
                        showCustomPrefixIcon: true,
                        inputType: TextInputType.emailAddress,
                        hintText: 'Enter Your Email',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!RegExp(
                            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                          ).hasMatch(value)) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),

                      MyButtons.basic(
                        height: 55,
                        onPressed: isLoading
                            ? () {}
                            : () {
                                if (_formKey.currentState!.validate()) {
                                  context.read<ProfileBloc>().add(
                                    SendPasswordResetEvent(
                                      _emailController.text.trim(),
                                    ),
                                  );
                                }
                              },
                        title: isLoading ? 'Sending...' : 'Send Reset Link',
                      ),
                      const SizedBox(height: 16),

                      // Back to Login Link
                      Center(
                        child: TextButton(
                          onPressed: widget.onBackToLogin,
                          child: Text(
                            'Back to Login',
                            style: AppStyles.body2(
                              color: MyAppColors.primary,
                            ).copyWith(decoration: TextDecoration.underline),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (isLoading)
                Container(
                  color: Colors.black26,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: MyAppColors.primary,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// Phone Number Formatter (unchanged)
class _PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    if (text.isEmpty) return newValue;

    if (!text.startsWith('+')) {
      return oldValue;
    }

    if (text.length > 1) {
      final afterPlus = text.substring(1);
      if (!RegExp(r'^[\d\s]*$').hasMatch(afterPlus)) {
        return oldValue;
      }
    }

    if (text.split('+').length - 1 > 1) {
      return oldValue;
    }

    return newValue;
  }
}
