import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../../utils/constants.dart';

class CaseCardToDetail extends StatelessWidget {
  const CaseCardToDetail({
    super.key,
    required this.title,
    this.subtitle = 'Next hearing: DD/MM/YYYY',
    required this.detailBuilder,
  });

  final String title;
  final String? subtitle;
  final WidgetBuilder detailBuilder;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return OpenContainer<void>(
      transitionType: ContainerTransitionType.fadeThrough,
      transitionDuration: const Duration(milliseconds: 350),
      closedColor: colorScheme.surface,
      openColor: colorScheme.surface,
      closedElevation: 0,
      openElevation: 0,
      closedBuilder: (context, open) {
        return InkWell(
          onTap: open,
          borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
          child: Card(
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
                      color: colorScheme.secondary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Hero(
                          tag: 'case_card_title_$title',
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle ?? '',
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
          ),
        );
      },
      openBuilder: (context, _) => detailBuilder(context),
    );
  }
}
