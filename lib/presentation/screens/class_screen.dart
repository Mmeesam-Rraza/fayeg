import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/data_providers.dart';
import '../../core/providers/settings_providers.dart';
import '../../core/services/pdf_service.dart';
import '../../core/utils/color_tags.dart';
import '../../domain/entities/class_stats.dart';
import '../../domain/entities/roll_view.dart';
import '../routes/app_routes.dart';
import '../routes/route_args.dart';
import '../widgets/app_scaffold.dart';

class ClassScreen extends ConsumerWidget {
  final ClassScreenArgs args;

  const ClassScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rollsAsync = ref.watch(rollViewsProvider(args.classId));
    final statsAsync = ref.watch(classStatsByIdProvider(args.classId));
    final hodName = ref.watch(hodNameProvider);
    return AppScaffold(
      actions: [
        IconButton(
          icon: const Icon(Icons.picture_as_pdf),
          onPressed: () async {
            final rolls = rollsAsync.valueOrNull ?? [];
            await PdfService.generateClassPdf(
              context,
              classArgs: args,
              rolls: rolls,
              stats: statsAsync.valueOrNull,
              hodName: hodName,
            );
          },
        ),
      ],
      body: CustomScrollView(
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: _ClassHeaderDelegate(
              minHeight: 120,
              maxHeight: 160,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _ClassHeader(
                  args: args,
                  stats: statsAsync.valueOrNull,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: rollsAsync.when(
              data: (rolls) => SliverList(
                delegate: SliverChildListDelegate(
                  rolls
                      .map(
                        (roll) => _RollTile(
                          roll: roll,
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.student,
                              arguments: StudentDetailArgs(
                                classId: args.classId,
                                rollNumber: roll.rollNumber,
                                className: args.className,
                                year: args.year,
                                tutorName: args.tutorName,
                              ),
                            );
                          },
                          onClear: () async {
                            await ref
                                .read(studentRepositoryProvider)
                                .clearStudent(args.classId, roll.rollNumber);
                            ref.invalidate(rollViewsProvider(args.classId));
                            ref.invalidate(classStatsByIdProvider(args.classId));
                            ref.invalidate(classStatsProvider);
                          },
                          onExport: () async {
                            await PdfService.generateClassPdf(
                              context,
                              classArgs: args,
                              rolls: rolls,
                              stats: statsAsync.valueOrNull,
                              hodName: hodName,
                            );
                          },
                        ),
                      )
                      .toList(),
                ),
              ),
              loading: () => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => const SliverFillRemaining(
                child: Center(child: Text('Failed to load rolls')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassHeader extends StatelessWidget {
  final ClassScreenArgs args;
  final ClassStats? stats;

  const _ClassHeader({required this.args, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(args.className, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(args.year),
            const SizedBox(height: 4),
            Text(args.tutorName.isEmpty ? 'Tutor: Not set' : args.tutorName),
            if (stats != null) ...[
              const SizedBox(height: 8),
              Text(
                'R ${stats!.red} | Y ${stats!.yellow} | G ${stats!.green} | T ${stats!.total}',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ClassHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double minHeight;
  final double maxHeight;
  final Widget child;

  _ClassHeaderDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _ClassHeaderDelegate oldDelegate) {
    return oldDelegate.minHeight != minHeight ||
        oldDelegate.maxHeight != maxHeight ||
        oldDelegate.child != child;
  }
}

class _RollTile extends StatelessWidget {
  final RollView roll;
  final VoidCallback onTap;
  final VoidCallback onClear;
  final VoidCallback onExport;

  const _RollTile({
    required this.roll,
    required this.onTap,
    required this.onClear,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    final tag = ColorTagX.fromValue(roll.colorTag);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: tag.color,
          child: Text(roll.rollNumber.toString()),
        ),
        title: Text(roll.name.isEmpty ? 'Not assigned' : roll.name),
        subtitle: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: tag.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            if (roll.photoPath.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(roll.photoPath),
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                ),
              )
            else
              const Text('No photo'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'clear') {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Clear student data?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Confirm'),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                onClear();
              }
            } else if (value == 'export') {
              onExport();
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'clear', child: Text('Clear student data')),
            PopupMenuItem(value: 'export', child: Text('Export class PDF')),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
