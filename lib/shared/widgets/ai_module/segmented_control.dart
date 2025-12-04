// import 'package:flutter/material.dart';
//
// import '../../../app/themes/ai_module_colors.dart';
// import '../../../app/themes/ai_module_decorations.dart';
// import '../../../app/themes/ai_module_spacings.dart';
// import '../../../app/themes/ai_module_text_styles.dart';
//
// class AiSegmentedControl<T> extends StatelessWidget {
//   final List<SegmentItem<T>> segments;
//   final T selectedValue;
//   final ValueChanged<T> onChanged;
//
//   const AiSegmentedControl({
//     Key? key,
//     required this.segments,
//     required this.selectedValue,
//     required this.onChanged,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: AiModuleColors.overlayBackground,
//         borderRadius: AiModuleDecorations.radiusLarge,
//       ),
//       child: Row(
//         children: segments.map((segment) {
//           final isSelected = segment.value == selectedValue;
//           return Expanded(
//             child: GestureDetector(
//               onTap: () => onChanged(segment.value),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 curve: Curves.easeInOut,
//                 padding: const EdgeInsets.symmetric(
//                   vertical: AiModuleSpacings.md,
//                 ),
//                 decoration: BoxDecoration(
//                   color: isSelected ? Colors.white : Colors.transparent,
//                   borderRadius: AiModuleDecorations.radiusMedium,
//                   boxShadow: isSelected ? AiModuleDecorations.cardShadow : null,
//                 ),
//                 child: Center(
//                   child: Text(
//                     segment.label,
//                     style: AiModuleTextStyles.labelBold.copyWith(
//                       color: isSelected
//                           ? AiModuleColors.primary
//                           : AiModuleColors.textSecondary,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }
// }
//
// class SegmentItem<T> {
//   final String label;
//   final T value;
//
//   SegmentItem({required this.label, required this.value});
// }
