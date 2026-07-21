import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../utils/constants.dart';

class SkeletonCaseList extends StatelessWidget {
  const SkeletonCaseList({
    super.key,
    required this.isLoading,
    required this.cases,
    this.onTapCase,
  });

  final bool isLoading;
  final List<String> cases;
  final void Function(int index)? onTapCase;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final data = isLoading ? List.generate(6, (_) => 'Case Title') : cases;

    return Skeletonizer(
      enabled: isLoading,
      enableSwitchAnimation: true,
      justifyMultiLineText: true,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: data.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data[index],
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Next hearing: DD/MM/YYYY',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
