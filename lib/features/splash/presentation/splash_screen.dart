// features/splash/presentation/screens/splash_screen.dart
import 'package:app/app/themes/colors.dart';
import 'package:app/core/constants/assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes/route_names.dart';
import '../bloc/splash_cubit.dart';
import '../bloc/splash_state.dart';


class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SplashCubit(),
      child: BlocListener<SplashCubit, SplashState>(
        listener: (context, state) {
          if (state is SplashNavigateToNotes) {
            context.goNamed(MyRouteNames.notes);
          }
        },
        child: Scaffold(
         backgroundColor: MyAppColors.white,
          body:  Center(
            child: Image.asset(MyAssets.splash,scale: 2.5,)
          ),
        ),
      ),
    );
  }
}