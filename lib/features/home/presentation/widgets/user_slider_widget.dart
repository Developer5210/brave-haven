import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/colors.dart';
import '../bloc/ip_cubit.dart';
import '../bloc/ip_state.dart';
import 'add_profile_card.dart';
import 'user_card_widget.dart';

class UserSliderWidget extends StatelessWidget {
  const UserSliderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InterestProfilesCubit()..loadAll(),
      child: const _UserSliderLoader(),
    );
  }
}

class _UserSliderLoader extends StatelessWidget {
  const _UserSliderLoader();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InterestProfilesCubit, IpState>(
      builder: (context, state) {
        if (state is IpLoading || state is IpInitial) {
          return const SizedBox(
            height: 175,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is IpError) {
          return SizedBox(
            height: 175,
            child: Center(
              child: Text(
                state.message,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }
        if (state is IpEmpty) {
          return AddProfileCard(onTap: () {});
        }

        final cards = (state as IpLoaded).cards;
        return _UserSliderView(cards: cards);
      },
    );
  }
}

class _UserSliderView extends StatefulWidget {
  final List<ProfileCardVM> cards;

  const _UserSliderView({required this.cards});

  @override
  State<_UserSliderView> createState() => _UserSliderViewState();
}

class _UserSliderViewState extends State<_UserSliderView> {
  late final PageController _pageController;
  late final ValueNotifier<int> _currentIndex;
  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1.0);
    _currentIndex = ValueNotifier<int>(0);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) _startAutoPlay();
    });

    _pageController.addListener(_updateIndex);
  }

  @override
  void didUpdateWidget(covariant _UserSliderView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cards.length != widget.cards.length) {
      _autoPlayTimer?.cancel();
      _startAutoPlay();
    }
  }

  void _updateIndex() {
    if (!_pageController.hasClients) return;
    final int page = (_pageController.page?.round() ?? 0).clamp(
      0,
      widget.cards.length - 1,
    );
    if (_currentIndex.value != page) _currentIndex.value = page;
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    if (widget.cards.length < 2) return;
    _autoPlayTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_pageController.hasClients) return;
      final int nextPage = (_currentIndex.value + 1) % widget.cards.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.removeListener(_updateIndex);
    _pageController.dispose();
    _currentIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 185,
          child: ClipRect(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.cards.length,
              itemBuilder: (context, index) {
                final m = widget.cards[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.0),
                  child: UserCard3FlagsWidget(
                    imageUrl: m.imageUrl,
                    imageLocalPath: m.imageLocalPath,
                    name: m.name,
                    greenCount: m.greenCount,
                    neutralCount: m.neutralCount,
                    redCount: m.redCount,
                    isPositive: m.isPositive,
                    percent: m.percent,
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<int>(
          valueListenable: _currentIndex,
          builder: (_, index, __) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.cards.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: widget.cards.length > 10 ? 16 : 24,
                    height: 2,
                    decoration: BoxDecoration(
                      color: i == index
                          ? MyAppColors.primary
                          : MyAppColors.lightGrey,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
