// lib/features/wake_words/presentation/widgets/wake_word_tile.dart

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/assets.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/gradient_icon.dart';
import '../../../../shared/widgets/spaces.dart';
import '../../domain/entities/wake_word_entity.dart';
import '../cubits/wake_word_manager/wake_word_manager_cubit.dart';
import 'date_icon.dart';

class WakeWordTile extends StatelessWidget {
  final WakeWordEntity wakeWord;
  final bool isPlaying;
  final bool isDownloading;

  const WakeWordTile({
    super.key,
    required this.wakeWord,
    required this.isPlaying,
    required this.isDownloading,
  });

  bool get _isMediaAvailable {
    return (wakeWord.audioPath?.isNotEmpty ?? false) &&
        File(wakeWord.audioPath!).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    final color = wakeWord.category == 'sos' ? Colors.red : MyAppColors.primary;

    return CardWidget(
      padding: 10,
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: MyAppColors.lightBlue2,
            ),
            child: ListTile(
              leading: _buildActionButton(context),
              title: Text(wakeWord.text, style: AppStyles.body2()),
              trailing: InkWell(
                onTap: () => _handleDelete(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: MyAppColors.red.withValues(alpha: 0.3),
                  ),
                  child: Image.asset(MyAssets.delete, scale: 1.5),
                ),
              ),
            ),
          ),
          const SpaceH10(),
          Row(
            children: [
              const SpaceW2(),
              DateIcon(
                isDate: true,
                date: wakeWord.lastModifiedAt,
                isString: false,
              ),
              const SpaceW20(),
              DateIcon(
                isDate: false,
                date: wakeWord.lastModifiedAt,
                isString: false,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    if (isDownloading) {
      return const SizedBox(
        width: 60,
        height: 60,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    if (_isMediaAvailable) {
      return GradientIconButton(
        radius: 30,
        icon: isPlaying ? Icons.stop : Icons.play_arrow,
        onTap: () {
          context.read<WakeWordManagerCubit>().playAudio(
            wakeWord.wakeWordId,
            wakeWord.audioPath,
          );
        },
      );
    }

    // Not downloaded yet
    return GradientIconButton(
      radius: 30,
      icon: Icons.cloud_download,
      onTap: () {
        if (wakeWord.audioUrl != null) {
          context.read<WakeWordManagerCubit>().downloadWakeWordMedia(
            wakeWord.wakeWordId,
            wakeWord.audioUrl!,
          );
        }
      },
    );
  }

  Future<void> _handleDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: 'Delete Wake Word',
        message: 'Delete "${wakeWord.text}"?',
        confirmText: 'Yes',
        confirmColor: MyAppColors.red,
      ),
    );

    if (ok == true && context.mounted) {
      context.read<WakeWordManagerCubit>().deleteWakeWordById(
        wakeWord.wakeWordId,
      );
    }
  }
}
