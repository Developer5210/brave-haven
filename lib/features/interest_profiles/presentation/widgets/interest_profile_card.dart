import 'package:app/app/themes/text_styles.dart';
import 'package:app/app/themes/colors.dart';
import 'package:app/shared/widgets/card_widget.dart';
import 'package:app/shared/widgets/edit_delete_bn.dart';
import 'package:app/shared/widgets/show_image.dart';
import 'package:app/shared/widgets/spaces.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/assets.dart';
import '../../domain/entities/interest_profile_entity.dart';
import 'social_chip.dart';

class InterestProfileCard extends StatelessWidget {
  final InterestProfileEntity data;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const InterestProfileCard({
    super.key,
    required this.data,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final synced = data.isSynced;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: CardWidget(
        onTap: onEdit,
        padding: 10,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  MyShowImage(
                    imagePath: data.imageLocalPath,
                    imageUrl: data.imageUrl,
                    imageAsset: MyAssets.interestProfileCircle,
                  ),

                  // data.imageUrl == 'no-image-url'
                  //     ? Avatar(
                  //         initial: (data.name).isNotEmpty
                  //             ? data.name.substring(0, 1).toUpperCase()
                  //             : '?',
                  //       )
                  //     : CustomCircularImage(
                  //         isBorder: true,
                  //         isProfile: true,
                  //         path: data.imageUrl,
                  //       ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                data.name,
                                style: AppStyles.body(),
                                maxLines: 1,
                              ),
                            ),
                            EditDeleteBn(
                              isDelete: true,
                              isView: false,
                              onTap: onDelete,
                            ),
                            // Container(
                            //   padding: const EdgeInsets.symmetric(
                            //     horizontal: 8,
                            //     vertical: 4,
                            //   ),
                            //   decoration: BoxDecoration(
                            //     color: synced
                            //         ? MyAppColors.green.withValues(alpha: 0.1)
                            //         : MyAppColors.themeGrey.withValues(
                            //             alpha: 0.1,
                            //           ),
                            //     borderRadius: BorderRadius.circular(999),
                            //   ),
                            //   child: Row(
                            //     mainAxisSize: MainAxisSize.min,
                            //     children: [
                            //       Icon(
                            //         synced ? Icons.cloud_done : Icons.cloud_off,
                            //         size: 14,
                            //         color: synced
                            //             ? MyAppColors.green
                            //             : MyAppColors.themeGrey,
                            //       ),
                            //       const SizedBox(width: 4),
                            //       Text(
                            //         synced ? 'Synced' : 'Unsynced',
                            //         style: AppStyles.body3(
                            //           color: synced
                            //               ? MyAppColors.green
                            //               : MyAppColors.themeGrey,
                            //         ),
                            //       ),
                            //     ],
                            //   ),
                            // ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SpaceH20(),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // if ((data.gender).isNotEmpty)
                  //   _InfoChip(icon: Icons.wc_rounded, label: data.gender),
                  // if ((data.address).isNotEmpty)
                  //   _InfoChip(
                  //     icon: Icons.location_on_outlined,
                  //     label: data.address,
                  //   ),
                  if ((data.phone).isNotEmpty)
                    _InfoChip(icon: Icons.phone_outlined, label: data.phone),
                  // if ((data.email).isNotEmpty)
                  //   _InfoChip(icon: Icons.email_outlined, label: data.email),
                ],
              ),
              if ((data.socialLinks).isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: data.socialLinks
                      .map((s) => SocialChip(name: s.name, link: s.link))
                      .toList(),
                ),
              ],
              // SpaceH20(),
              // Row(
              //   spacing: 10,
              //   mainAxisAlignment: MainAxisAlignment.end,
              //   children: [
              //     // EditDeleteBn(isDelete: false, isView: true, onTap: onView),
              //     // EditDeleteBn(isDelete: false, isView: false, onTap: onEdit),
              //     // EditDeleteBn(isDelete: true, isView: false, onTap: onDelete),
              //   ],
              // ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: MyAppColors.themeLightGrey,
        borderRadius: BorderRadius.circular(55),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: MyAppColors.themeGrey),
          const SizedBox(width: 6),
          Text(label, style: AppStyles.body4()),
        ],
      ),
    );
  }
}
