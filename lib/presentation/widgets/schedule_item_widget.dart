import 'package:flutter/material.dart';

import '../../domain/entities/schedule_item.dart';

class ScheduleItemWidget extends StatefulWidget {
  final String title;
  final String time;
  final String? location;
  final String? teacher;
  final Color borderColor;
  final Gradient? borderGradient;
  final String? typeLabel;
  final List<ScheduleSubgroup>? subgroups;
  final VoidCallback? onTap;

  const ScheduleItemWidget({
    super.key,
    required this.title,
    required this.time,
    this.location,
    this.teacher,
    this.borderColor = Colors.transparent,
    this.borderGradient,
    this.typeLabel,
    this.subgroups,
    this.onTap,
  });

  @override
  State<ScheduleItemWidget> createState() => _ScheduleItemWidgetState();
}

class _ScheduleItemWidgetState extends State<ScheduleItemWidget> {
  bool _expanded = false;

  Widget _info(IconData icon, String? value) {
    if (value == null || value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasSubgroups = widget.subgroups?.isNotEmpty ?? false;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            left: BorderSide(
              color: widget.borderGradient == null
                  ? widget.borderColor
                  : Colors.transparent,
              width: 4,
            ),
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: hasSubgroups
                      ? () => setState(() => _expanded = !_expanded)
                      : widget.onTap,
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (hasSubgroups)
                              Icon(
                                _expanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                              ),
                          ],
                        ),
                        if (widget.typeLabel != null || hasSubgroups) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              if (widget.typeLabel != null)
                                _typeBadge(widget.typeLabel!),
                              if (hasSubgroups) _badge('Подгруппы'),
                            ],
                          ),
                        ],
                        const SizedBox(height: 8),
                        _info(Icons.schedule, widget.time),
                        if (!hasSubgroups) ...[
                          _info(Icons.location_on, widget.location),
                          _info(Icons.person, widget.teacher),
                        ],
                      ],
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeInOutCubic,
                  child: _expanded && hasSubgroups
                      ? Container(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: widget.subgroups!
                                .map(
                                  (group) => Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .surface,
                                      border: Border.all(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .outlineVariant,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _badge(group.name),
                                        if (group.type != null &&
                                            group.type!.trim().isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          _typeBadge(_typeLabel(group.type!)),
                                        ],
                                        if (group.subject != null &&
                                            group.subject!.isNotEmpty &&
                                            group.subject != widget.title) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            group.subject!,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                        _info(
                                          Icons.location_on,
                                          group.location,
                                        ),
                                        _info(Icons.person, group.teacher),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
            if (widget.borderGradient != null)
              Positioned(
                left: -4,
                top: 0,
                bottom: 0,
                width: 4,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: widget.borderGradient),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _typeBadge(String label) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: scheme.primary,
        ),
      ),
    );
  }

  String _typeLabel(String type) {
    switch (type.trim().toLowerCase()) {
      case 'зачёт':
      case 'зачет':
        return 'Зачёт';
      case 'лабораторная':
        return 'Лабораторная';
      case 'пз':
        return 'Практическое занятие';
      case 'дифф':
        return 'Дифф. зачёт';
      default:
        return type;
    }
  }

  Widget _badge(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}
