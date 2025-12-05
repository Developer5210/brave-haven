//

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/text_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/assets.dart';
import '../../../../shared/widgets/app_confirm_dialog.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../../../shared/widgets/date_icon.dart';
import '../../../../shared/widgets/gradient_icon.dart';
import '../../../../shared/widgets/spaces.dart';
import '../../domain/entities/safety_word_entity.dart';
import '../bloc/safety_words_cubit.dart';

class SafetyWordTile extends StatelessWidget {
  final SafetyWordEntity safetyWord;
  final bool isPlaying;
  final bool isDownloading;

  const SafetyWordTile({
    super.key,
    required this.safetyWord,
    required this.isPlaying,
    required this.isDownloading,
  });

  bool get _isMediaAvailable {
    return (safetyWord.audioPath?.isNotEmpty ?? false) &&
        File(safetyWord.audioPath!).existsSync();
  }

  @override
  Widget build(BuildContext context) {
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
              title: Text(safetyWord.text, style: AppStyles.body2()),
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
                date: safetyWord.lastModifiedAt,
                isString: false,
              ),
              const SpaceW20(),
              DateIcon(
                isDate: false,
                date: safetyWord.lastModifiedAt,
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
          context.read<SafetyWordsCubit>().playAudio(
            safetyWord.safetyWordId,
            safetyWord.audioPath,
          );
        },
      );
    }

    // Not downloaded yet
    return GradientIconButton(
      radius: 30,
      icon: Icons.cloud_download,
      onTap: () {
        if (safetyWord.audioUrl != null) {
          context.read<SafetyWordsCubit>().downloadSafetyWordMedia(
            safetyWord.safetyWordId,
            safetyWord.audioUrl!,
          );
        }
      },
    );
  }

  Future<void> _handleDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: 'Delete Safety Word',
        message: 'Delete "${safetyWord.text}"?',
        confirmText: 'Yes',
        confirmColor: MyAppColors.red,
        onConfirm: () {},
      ),
    );

    if (ok == true && context.mounted) {
      context.read<SafetyWordsCubit>().deleteSafetyWordById(
        safetyWord.safetyWordId,
      );
    }
  }
}
