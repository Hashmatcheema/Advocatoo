import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../app/theme/advocato_tokens.dart';
import '../database/case_list_item.dart';
import '../utils/constants.dart';
import 'slidable_case_card.dart';

/// Presentational Home case card.
///
/// Renders entirely from a prepared [CaseListItem] — no database streams — and
/// morphs into the detail screen via a container transform ([OpenContainer]),
/// while keeping swipe-to-edit/delete via [SlidableCaseCard].
class CaseListCard extends StatelessWidget {
  const CaseListCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.detailBuilder,
  });

  final CaseListItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Builds the destination (case detail) screen.
  final WidgetBuilder detailBuilder;

  @override
  Widget build(BuildContext context) {
    return SlidableCaseCard(
      title: item.title,
      subtitle: _subtitle(),
      onEdit: onEdit,
      onDelete: onDelete,
      child: OpenContainer<void>(
        transitionType: ContainerTransitionType.fadeThrough,
        transitionDuration: AdvocatoMotion.containerTransform,
        // Open the detail above the shell — the FAB and nav bar belong to the
        // tab roots only.
        useRootNavigator: true,
        closedColor: Theme.of(context).colorScheme.surface,
        openColor: Theme.of(context).colorScheme.surface,
        closedElevation: 0,
        openElevation: 0,
        closedShape: const RoundedRectangleBorder(
          borderRadius: AdvocatoRadius.card,
        ),
        closedBuilder: (context, open) => _CardSurface(
          item: item,
          onTap: () {
            HapticFeedback.selectionClick();
            open();
          },
        ),
        openBuilder: (context, _) => detailBuilder(context),
      ),
    );
  }

  String _subtitle() {
    final iso = item.nextHearingDate;
    if (iso == null || iso.isEmpty) {
      return 'No upcoming hearings';
    }
    String label;
    try {
      label =
          'Next: ${DateFormat(AppConstants.dateFormatPattern).format(DateTime.parse(iso))}';
    } catch (_) {
      label = 'Next: $iso';
    }
    if (item.nextHearingPurpose != null &&
        item.nextHearingPurpose!.isNotEmpty) {
      label += ' • ${item.nextHearingPurpose}';
    }
    return label;
  }
}

class _CardSurface extends StatelessWidget {
  const _CardSurface({required this.item, required this.onTap});

  final CaseListItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final urgency = AdvocatoStatus.urgencyFor(item.daysUntilNextHearing);
    final statusColor = item.isActive
        ? AdvocatoStatus.active
        : AdvocatoStatus.closed;

    // The Card inherits the themed surface + hairline border so every card
    // reads as a distinct layer; InkWell sits inside so the ripple paints on
    // the card itself.
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AdvocatoSpacing.card,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left accent bar reflects case status (active / closed).
              Container(
                width: 4,
                height: 48,
                decoration: BoxDecoration(
                  color: item.isActive
                      ? statusColor
                      : colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: AdvocatoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AdvocatoSpacing.sm),
                        _StatusBadge(item: item, color: statusColor),
                      ],
                    ),
                    const SizedBox(height: AdvocatoSpacing.xs + 2),
                    Row(
                      children: [
                        Icon(
                          Icons.event_rounded,
                          size: AdvocatoIconSize.xs,
                          color: urgency,
                        ),
                        const SizedBox(width: AdvocatoSpacing.xs),
                        Expanded(
                          child: Text(
                            _subtitle(context),
                            style: textTheme.bodySmall?.copyWith(
                              color: item.daysUntilNextHearing == null
                                  ? colorScheme.onSurfaceVariant
                                  : urgency,
                              fontWeight:
                                  item.daysUntilNextHearing != null &&
                                      item.daysUntilNextHearing! <= 7
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.docFolderCount > 0) ...[
                          const SizedBox(width: AdvocatoSpacing.sm),
                          Icon(
                            Icons.folder_outlined,
                            size: AdvocatoIconSize.xs,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${item.docFolderCount}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (item.clientName != null &&
                        item.clientName!.isNotEmpty) ...[
                      const SizedBox(height: AdvocatoSpacing.xs),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: AdvocatoIconSize.xs,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AdvocatoSpacing.xs),
                          Expanded(
                            child: Text(
                              item.clientName!,
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle(BuildContext context) {
    final days = item.daysUntilNextHearing;
    final iso = item.nextHearingDate;
    if (iso == null || iso.isEmpty || days == null) {
      return 'No upcoming hearings';
    }

    String dateLabel;
    try {
      dateLabel = DateFormat(
        AppConstants.dateFormatPattern,
      ).format(DateTime.parse(iso));
    } catch (_) {
      dateLabel = iso;
    }

    // Human, lawyer-friendly relative phrasing for near dates.
    final String prefix;
    if (days <= 0) {
      prefix = 'Today';
    } else if (days == 1) {
      prefix = 'Tomorrow';
    } else if (days <= 7) {
      prefix = 'In $days days';
    } else {
      prefix = 'Next: $dateLabel';
    }

    var label = days <= 7 ? '$prefix • $dateLabel' : prefix;
    if (item.nextHearingPurpose != null &&
        item.nextHearingPurpose!.isNotEmpty) {
      label += ' • ${item.nextHearingPurpose}';
    }
    return label;
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.item, required this.color});

  final CaseListItem item;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final status = item.status ?? 'Active';
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AdvocatoSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            item.isActive ? Icons.check_circle_rounded : Icons.lock_rounded,
            size: 10,
            color: color,
          ),
          const SizedBox(width: AdvocatoSpacing.xs),
          Text(
            status,
            style: textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
