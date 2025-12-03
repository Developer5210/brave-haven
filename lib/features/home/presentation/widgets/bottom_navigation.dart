part of '../screens/home_screen.dart';

class _MyBottomNavigation extends StatefulWidget {
  const _MyBottomNavigation({required this.onChanged, this.initialIndex = 0});

  final ValueChanged<int> onChanged;
  final int initialIndex;

  @override
  State<_MyBottomNavigation> createState() => _MyBottomNavigationState();
}

class _MyBottomNavigationState extends State<_MyBottomNavigation>
    with SingleTickerProviderStateMixin {
  late int _selectedIndex;
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTap(int i) {
    if (_selectedIndex == i) return;

    setState(() => _selectedIndex = i);
    widget.onChanged(i);

    _animationController.reset();
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(icon: MyAssets.home, label: 'Home', index: 0),
          _buildNavItem(icon: MyAssets.contact, label: 'Contacts', index: 1),
          _buildNavItem(icon: MyAssets.profile, label: 'Partners', index: 2),
          _buildNavItem(icon: MyAssets.settings, label: 'Settings', index: 3),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required String icon,
    required String label,
    required int index,
  }) {
    final isActive = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 16 : 0,
          vertical: isActive ? 8 : 10,
        ),
        decoration: BoxDecoration(
          color: isActive ? MyAppColors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: isActive ? Border.all(color: MyAppColors.primary) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              padding: EdgeInsets.symmetric(horizontal: isActive ? 0 : 25),
              child: Image.asset(
                icon,
                color: isActive ? MyAppColors.primary : MyAppColors.grey,
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: isActive
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(width: 8),
                        FadeTransition(
                          opacity: _animation,
                          child: Text(
                            label,
                            style: AppStyles.body3(
                              color: MyAppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
