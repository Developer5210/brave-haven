part of 'home_screen.dart';

class _MyHome extends StatelessWidget {
  const _MyHome();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Section
          Text(Strings.summary, style: AppStyles.subHeading()),
          const SizedBox(height: 16),
          const UserSliderWidget(),
          SpaceH20(),

          _buildMenuItem(
            icon: MyAssets.chat,
            title: 'Daily Journal',
            onTap: () => context.pushNamed('/journals'),
          ),
          SpaceH20(),

          _buildMenuItem(
            icon: MyAssets.report,
            title: 'Analysis Report',
            onTap: () => null,
            // onTap: () => context.push(
            //   MyRouteNames.aiAnalysis,
            //   extra: {'profileId': '', 'showDropDown': true},
            // ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required String icon,
    required String title,
    required VoidCallback onTap,
  }) => CardWidget(
    onTap: onTap,
    child: Row(
      children: [
        Image.asset(icon),

        const SizedBox(width: 12),
        Text(title, style: AppStyles.body()),
      ],
    ),
  );
}
