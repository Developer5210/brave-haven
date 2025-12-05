//

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/text_styles.dart';
import '../../../../core/constants/assets.dart';
import '../../domain/entities/safety_word_entity.dart';
import '../bloc/safety_words_cubit.dart';
import 'safety_word_tile.dart';

class SafetyWordsList extends StatelessWidget {
  final List<SafetyWordEntity> safetyWords;
  final String? playingSafetyWordId;
  final String? downloadingSafetyWordId;

  const SafetyWordsList({
    super.key,
    required this.safetyWords,
    this.playingSafetyWordId,
    this.downloadingSafetyWordId,
  });

  @override
  Widget build(BuildContext context) {
    // Group safety words by category
    final groups = <String, List<SafetyWordEntity>>{};
    for (final w in safetyWords) {
      groups.putIfAbsent(w.category, () => []).add(w);
    }

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<SafetyWordsCubit>().refreshSafetyWords();
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: groups.entries
            .map(
              (e) => _CategorySection(
                category: e.key,
                items: e.value,
                playingId: playingSafetyWordId,
                downloadingId: downloadingSafetyWordId,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final String category;
  final List<SafetyWordEntity> items;
  final String? playingId;
  final String? downloadingId;

  const _CategorySection({
    required this.category,
    required this.items,
    required this.playingId,
    required this.downloadingId,
  });

  @override
  Widget build(BuildContext context) {
    final icon = category == 'sos' ? MyAssets.info : MyAssets.record;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Image.asset(icon),
              const SizedBox(width: 6),
              Text(category.toUpperCase(), style: AppStyles.body2()),
            ],
          ),
        ),
        ...items.map(
          (w) => Column(
            children: [
              SafetyWordTile(
                safetyWord: w,
                isPlaying: playingId == w.safetyWordId,
                isDownloading: downloadingId == w.safetyWordId,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
