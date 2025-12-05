import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../app/themes/text_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/assets.dart';
import '../../../../shared/widgets/auth_bg_widget.dart';
import '../../../../shared/widgets/button.dart';
import '../../../../shared/widgets/spaces.dart';
import '../../../sync/presentation/screens/sync_tab.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import 'email_verification_tab.dart';
import 'profile_tab.dart';

class MyProfileDetailScreen extends StatelessWidget {
  const MyProfileDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc()..add(LoadProfileEvent()),
      child: const _ProfileDetailContent(),
    );
  }
}

class _ProfileDetailContent extends StatefulWidget {
  const _ProfileDetailContent();

  @override
  State<_ProfileDetailContent> createState() => _ProfileDetailContentState();
}

class _ProfileDetailContentState extends State<_ProfileDetailContent> {
  int _selectedTab = 0;

  void _onTabChanged(int index) {
    setState(() {
      _selectedTab = index;
    });

    // Check auth state when switching to Sync tab
    if (index == 1) {
      context.read<ProfileBloc>().add(CheckAuthStateEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      // listenWhen: (previous, current) {
      //   // Listen to success and error states for snackbars
      //   if (current is ProfileSuccess) return true;
      //   if (current is ProfileError) return true;
      //   return false;
      // },
      // listener: (context, state) {
      //   // if (state is ProfileSuccess) {
      //   //   ScaffoldMessenger.of(context).showSnackBar(
      //   //     SnackBar(
      //   //       content: Text(state.message),
      //   //       backgroundColor: Colors.green,
      //   //       behavior: SnackBarBehavior.floating,
      //   //     ),
      //   //   );
      //   // }
      //   //
      //   // if (state is ProfileError) {
      //   //   ScaffoldMessenger.of(context).showSnackBar(
      //   //     SnackBar(
      //   //       content: Text(state.message),
      //   //       backgroundColor: Colors.red,
      //   //       behavior: SnackBarBehavior.floating,
      //   //     ),
      //   //   );
      //   // }
      // },
      buildWhen: (previous, current) {
        // Ignore these states - don't rebuild parent
        if (current is EmailVerificationSent) return false;
        if (current is EmailVerificationChecked) return false;
        if (current is ProfileLoading && current.message != null) return false;
        return true;
      },
      builder: (context, state) {
        final isLoggedIn = _getIsLoggedIn(state);
        final isEmailVerified = _getIsEmailVerified(state);
        final userEmail = _getUserEmail(state);

        // Determine what to show in Tab 2 (Data Sync)
        Widget tab2Content;
        if (!isLoggedIn) {
          // Not logged in → show auth gateway
          tab2Content = const GateWayTab();
        } else if (!isEmailVerified) {
          // Logged in but not verified → show verification screen
          tab2Content = EmailVerificationWidget(email: userEmail ?? '');
        } else {
          // Logged in and verified → show sync tab
          tab2Content = const SyncTab();
        }

        return AuthBgWidget(
          showExit: true,
          isProfile: true,
          selectedTab: _selectedTab,
          bnText1: 'My Profile',
          bnText2: 'Data Sync',
          pressed1: () => _onTabChanged(0),
          pressed2: () => _onTabChanged(1),
          children: [const MyProfileTab(), tab2Content],
        );
      },
    );
  }

  bool _getIsLoggedIn(ProfileState state) {
    if (state is ProfileLoaded) return state.isLoggedIn;
    if (state is ProfileEmpty) return state.isLoggedIn;
    if (state is ProfileSuccess) return state.isLoggedIn;
    if (state is AuthStateChanged) return state.isLoggedIn;
    return false;
  }

  bool _getIsEmailVerified(ProfileState state) {
    // Also check EmailVerificationChecked state
    if (state is EmailVerificationChecked && state.isVerified) return true;
    if (state is ProfileLoaded) return state.isEmailVerified;
    if (state is ProfileSuccess) return state.isEmailVerified;
    if (state is AuthStateChanged) return state.isEmailVerified;
    return false;
  }

  String? _getUserEmail(ProfileState state) {
    if (state is ProfileLoaded) return state.user.email;
    if (state is ProfileSuccess) return state.user?.email;
    if (state is AuthStateChanged) return state.user.email;
    return null;
  }
}

// ========== Gateway Tab (Not Logged In) ==========
class GateWayTab extends StatelessWidget {
  const GateWayTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SpaceH80(),
          Image.asset(MyAssets.sync),
          const SpaceH20(),
          Text(
            'Please sign in or create an account to access Data Sync. Your account ensures your data stays secure and recoverable.',
            style: AppStyles.body2(),
            textAlign: TextAlign.center,
          ),
          const SpaceH40(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: MyButtons.basic(
                  height: 50,
                  title: 'Sign In',
                  onPressed: () async {
                    final result = await context.pushNamed<bool>(
                      MyRouteNames.loginSignup,
                      extra: {
                        'bloc': context.read<ProfileBloc>(),
                        'initialTab': 0,
                      },
                    );

                    if (result == true && context.mounted) {
                      context.read<ProfileBloc>().add(LoadProfileEvent());
                    }
                  },
                ),
              ),
              const SpaceW10(),
              Flexible(
                child: MyButtons.outline(
                  height: 50,
                  borderColor: MyAppColors.primary,
                  textColor: MyAppColors.primary,
                  title: 'Create Account',
                  onPressed: () async {
                    final result = await context.pushNamed<bool>(
                      MyRouteNames.loginSignup,
                      extra: {
                        'bloc': context.read<ProfileBloc>(),
                        'initialTab': 1,
                      },
                    );

                    if (result == true && context.mounted) {
                      context.read<ProfileBloc>().add(LoadProfileEvent());
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
