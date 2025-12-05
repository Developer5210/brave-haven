import 'package:app/app/routes/route_names.dart';
import 'package:app/app/themes/text_styles.dart';
import 'package:app/app/themes/colors.dart';
import 'package:app/core/constants/assets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final String? title;

  final Color? bgColor;

  final bool? showLogOut;
  final bool? showCustomIcon;
  final IconData? customIcon;

  final void Function()? backPressed;
  final void Function()? logOutPressed;
  final void Function()? customIconPressed;

  const AppBarWidget({
    super.key,
    this.title,

    this.bgColor,

    this.showLogOut = true,

    this.backPressed,
    this.logOutPressed,
    this.customIconPressed,
    this.showCustomIcon = false,
    this.customIcon,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: bgColor ?? MyAppColors.appBarColor,

      leading: Builder(
        builder: (context) {
          return Padding(
            padding: const EdgeInsets.only(left: 15.0),
            child: InkWell(
              onTap:
                  backPressed ??
                  () {
                    Navigator.pop(context);
                  },
              child: Image.asset(MyAssets.arrowLeft),
            ),
          );
        },
      ),
      centerTitle: true,
      title: Text(title ?? '', style: AppStyles.subBody()),

      actions: [
        showCustomIcon == true
            ? Padding(
                padding: const EdgeInsets.all(8.0),
                child: InkWell(
                  onTap: customIconPressed,
                  child: Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: MyAppColors.white,
                    ),
                    child: Icon(customIcon, size: 22),
                  ),
                ),
              )
            : SizedBox.shrink(),
        showLogOut == true
            ? InkWell(
                onTap: () {
                  context.goNamed(MyRouteNames.notes);
                },
                child: Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: MyAppColors.white,
                  ),
                  child: Icon(Icons.logout_outlined, size: 22),
                ),
              )
            : SizedBox.shrink(),
        SizedBox(width: 8.0),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
