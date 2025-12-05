import 'package:app/shared/widgets/spaces.dart';
import 'package:flutter/material.dart';

import '../../app/themes/text_styles.dart';
import '../../app/themes/colors.dart';

import 'card_widget.dart';
import 'exit_bn.dart';

class AuthBgWidget extends StatelessWidget {
  final String bnText1;
  final String bnText2;
  final dynamic pressed1;
  final dynamic pressed2;
  final int selectedTab;
  final List<Widget> children;
  final bool? showExit;
  final bool? isProfile;

  const AuthBgWidget({
    super.key,
    required this.bnText1,
    required this.bnText2,
    required this.pressed1,
    required this.pressed2,
    required this.selectedTab,
    required this.children,
    this.showExit = false,
    this.isProfile = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 150.0),
        child: showExit == true ? ExitBn() : SizedBox.shrink(),
      ),

      body: Column(
        children: [
          // === Custom Header with Wave & Tabs ===
          SizedBox(
            height: 200,

            child: Stack(
              children: [
                // Wave Background
                // Image.asset(MyAssets.topBanner),
                ClipPath(
                  clipper: WaveClipperWidget(),
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [MyAppColors.primary, MyAppColors.primaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
                // Back Arrow
                Positioned(
                  top: MediaQuery.of(context).padding.top + 16,
                  left: 16,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                // Custom Tab Buttons
                Positioned(
                  bottom: 0,
                  left: 24,
                  right: 24,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: CardWidget(
                      color: Color(0xffF8F9FA),
                      padding: 5,
                      child: Row(
                        children: [
                          // Log In Button
                          Expanded(
                            child: ElevatedButton(
                              onPressed: pressed1,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: selectedTab == 0
                                    ? MyAppColors.primary
                                    : Colors.transparent,
                                foregroundColor: selectedTab == 0
                                    ? MyAppColors.primary
                                    : Colors.transparent,
                                elevation: selectedTab == 0 ? 4 : 0,

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: Text(
                                bnText1,
                                style: AppStyles.body2(
                                  color: selectedTab == 0
                                      ? MyAppColors.textWhite
                                      : MyAppColors.textGrey,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Sign Up Button
                          Expanded(
                            child: ElevatedButton(
                              onPressed: pressed2,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: selectedTab == 1
                                    ? MyAppColors.primary
                                    : Colors.transparent,
                                foregroundColor: selectedTab == 1
                                    ? MyAppColors.primary
                                    : Colors.transparent,
                                elevation: selectedTab == 1 ? 4 : 0,

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              child: Text(
                                bnText2,
                                style: AppStyles.body2(
                                  color: selectedTab == 1
                                      ? MyAppColors.textWhite
                                      : MyAppColors.textGrey,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SpaceH10(),
          // === Body Content ===
          Expanded(
            child: CardWidget(
              padding: 5,

              child: IndexedStack(index: selectedTab, children: children),
            ),
          ),
        ],
      ),
    );
  }
}

// Wave Background Clipper
class WaveClipperWidget extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 60);

    var firstControlPoint = Offset(size.width / 4, size.height);
    var firstEndPoint = Offset(size.width / 2, size.height - 40);
    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );

    var secondControlPoint = Offset(size.width * 3 / 4, size.height - 80);
    var secondEndPoint = Offset(size.width, size.height - 40);
    path.quadraticBezierTo(
      secondControlPoint.dx,
      secondControlPoint.dy,
      secondEndPoint.dx,
      secondEndPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
