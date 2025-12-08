//

import 'dart:io';

import 'package:app/shared/widgets/app_buttons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/app_colors.dart';
import '../../../../app/themes/text_styles.dart';
import '../../../../shared/widgets/app_confirmation_dialog.dart';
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
            padding: EdgeInsets.symmetric(vertical: 12.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.blueCardBg,
            ),
            child: ListTile(
              leading: _buildActionButton(context),
              title: Text(safetyWord.text, style: AppStyles.body2()),
              trailing: AppButtons.icon(
                isCircle: false,
                icon: CupertinoIcons.delete,
                iconColor: AppColors.primaryDark,
                backgroundColor: AppColors.errorLight,
                onPressed: () => _handleDelete(context),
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
      return AppButtons.icon(
        size: 32,
        icon: isPlaying ? Icons.stop : Icons.play_arrow,
        onPressed: () {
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
      builder: (_) => AppConfirmationDialog(type: DialogType.delete),
    );

    if (ok == true && context.mounted) {
      context.read<SafetyWordsCubit>().deleteSafetyWordById(
        safetyWord.safetyWordId,
      );
    }
  }
}
