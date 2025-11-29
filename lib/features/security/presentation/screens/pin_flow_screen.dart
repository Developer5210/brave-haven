// lib/features/security/presentation/screens/pin_flow_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../bloc/security_cubit.dart';
import '../bloc/security_state.dart';

/// Entry point for PIN flow - determines if user needs to create or enter PIN
class PinFlowScreen extends StatefulWidget {
  const PinFlowScreen({super.key});

  @override
  State<PinFlowScreen> createState() => _PinFlowScreenState();
}

class _PinFlowScreenState extends State<PinFlowScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SecurityCubit>().checkPinsExist();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SecurityCubit, SecurityState>(
      listener: (context, state) {
        if (state is PinsNotExist) {
          context.pushNamed(
            MyRouteNames.pinCreate,
            extra: {'cubit': context.read<SecurityCubit>(), 'isOriginal': true},
          );
        } else if (state is PinsExist) {
          context.pushNamed(
            MyRouteNames.pinEnter,
            extra: {'cubit': context.read<SecurityCubit>()},
          );
        }
      },
      child: const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
