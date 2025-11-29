import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/assets.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/service_locator.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../../../shared/widgets/show_image.dart';
import '../../../../shared/widgets/spaces.dart';
import '../../../interest_profiles/presentation/screens/interest_profiles_page.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../../../profile/domain/usecases/profile_local_usecases.dart';
import '../../../settings/pages/settings_page.dart';
import '../../../trusted_contacts/presentation/screens/trusted_contacts_list_page.dart';
import '../widgets/user_slider_widget.dart';

part '../widgets/bottom_navigation.dart';
part 'home_page.dart';

class MyHomeScreen extends StatefulWidget {
  const MyHomeScreen({super.key});

  @override
  State<MyHomeScreen> createState() => _MyHomeScreenState();
}

class _MyHomeScreenState extends State<MyHomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _controller;
  int _currentIndex = 0;
  MyUserEntity? _user;

  static const List<String> _titles = [
    Strings.dashboard,
    Strings.trustedContacts,
    Strings.interestProfile,
    Strings.settings,
  ];

  @override
  void initState() {
    super.initState();
    _controller = TabController(length: 4, vsync: this);
    _controller.addListener(_handleTabChange);
    _currentIndex = _controller.index;
    _loadProfileImage();
  }

  void _loadProfileImage() async {
    final either = await sl<MyGetUserUC>()(param: null);
    either.fold((e) => null, (u) => setState(() => _user = u));
  }

  void _handleTabChange() {
    // update only on index change (avoid rebuilds on animation)
    if (!_controller.indexIsChanging && mounted) {
      final newIndex = _controller.index;
      if (newIndex != _currentIndex) {
        setState(() => _currentIndex = newIndex);
      }
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTabChange);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF764BA2), Color(0xFF667EEA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _titles[_currentIndex],
                      style: AppStyles.subHeading(color: MyAppColors.textWhite),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        MyShowImage(
                          width: 42.0,
                          height: 42.0,
                          shape: BoxShape.circle,
                          imagePath: _user?.profilePicLocalPath,
                          imageUrl: _user?.profilePicUrl,
                          imageAsset: MyAssets.myProfile,
                          imageText: _user?.name,
                          onTap: () async {
                            await context.push(MyRouteNames.myProfile);
                            if (!mounted) return;
                            _loadProfileImage();
                          },
                        ),
                        // GestureDetector(
                        //   onTap: () async {
                        //     await context.push(MyRouteNames.myProfile);
                        //     if (!mounted) return;
                        //     _loadProfileImage();
                        //   },
                        //   child: CustomCircularImage(
                        //     radius: 55,
                        //     height: 40,
                        //     width: 40,
                        //     isProfile: true,
                        //     isBorder: false,
                        //     path: _pUrl,
                        //   ),
                        // ),
                        SpaceW10(),
                        GestureDetector(
                          onTap: () {
                            context.goNamed(MyRouteNames.notes);
                          },
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: MyAppColors.white.withValues(
                              alpha: 0.3,
                            ),
                            child: const Center(
                              child: Icon(Icons.logout_outlined, size: 22),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SpaceH10(),
              // Content
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32.0),
                      topRight: Radius.circular(32.0),
                    ),
                  ),
                  child: TabBarView(
                    physics: const NeverScrollableScrollPhysics(),
                    controller: _controller,
                    children: const [
                      _MyHome(),
                      TrustedContactsListPage(),
                      MyInterestProfilesPage(),
                      SettingsPage(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _MyBottomNavigation(
          onChanged: (i) => _controller.animateTo(i),
        ),
      ),
    );
  }
}
