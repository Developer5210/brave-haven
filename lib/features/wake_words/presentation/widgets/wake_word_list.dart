// lib/features/wake_words/presentation/widgets/wake_word_list.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../core/constants/assets.dart';
import '../../domain/entities/wake_word_entity.dart';
import '../cubits/wake_word_manager/wake_word_manager_cubit.dart';
import 'wake_word_tile.dart';

class WakeWordList extends StatelessWidget {
  final List<WakeWordEntity> wakeWords;
  final String? playingWakeWordId;
  final String? downloadingWakeWordId;

  const WakeWordList({
    super.key,
    required this.wakeWords,
    this.playingWakeWordId,
    this.downloadingWakeWordId,
  });

  @override
  Widget build(BuildContext context) {
    // Group wake words by category
    final groups = <String, List<WakeWordEntity>>{};
    for (final w in wakeWords) {
      groups.putIfAbsent(w.category, () => []).add(w);
    }

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<WakeWordManagerCubit>().refreshWakeWords();
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: groups.entries
            .map(
              (e) => _CategorySection(
                category: e.key,
                items: e.value,
                playingId: playingWakeWordId,
                downloadingId: downloadingWakeWordId,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final String category;
  final List<WakeWordEntity> items;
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
              WakeWordTile(
                wakeWord: w,
                isPlaying: playingId == w.wakeWordId,
                isDownloading: downloadingId == w.wakeWordId,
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
