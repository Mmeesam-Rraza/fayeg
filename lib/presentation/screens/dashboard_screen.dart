import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/data_providers.dart';
import '../../core/providers/settings_providers.dart';
import '../../core/services/pdf_service.dart';
import '../../domain/entities/class_entity.dart';
import '../../domain/entities/class_stats.dart';
import '../routes/app_routes.dart';
import '../routes/route_args.dart';
import '../widgets/app_scaffold.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classesAsync = ref.watch(classesProvider);
    final statsAsync = ref.watch(classStatsProvider);
    final query = ref.watch(searchQueryProvider);
    final searchAsync = ref.watch(studentSearchProvider(query));
    final hodName = ref.watch(hodNameProvider);
    return AppScaffold(
      actions: [
        IconButton(
          icon: const Icon(Icons.settings),
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
        ),
      ],
      body: classesAsync.when(
        data: (classes) {
          final statsMap = _statsMap(statsAsync.valueOrNull);
          final totals = _totalStats(statsMap);
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(classesProvider);
              ref.invalidate(classStatsProvider);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SearchBar(
                  value: query,
                  onChanged: (value) {
                    ref.read(searchQueryProvider.notifier).state = value;
                  },
                ),
                const SizedBox(height: 12),
                if (query.isNotEmpty)
                  searchAsync.when(
                    data: (students) {
                      if (students.isEmpty) {
                        return const Text('No results');
                      }
                      return Column(
                        children: students.map((student) {
                          final classEntity =
                              classes.firstWhere((c) => c.id == student.classId);
                          return ListTile(
                            title: Text(student.name.isEmpty
                                ? 'Roll ${student.rollNumber}'
                                : student.name),
                            subtitle: Text(
                              '${classEntity.name} • Roll ${student.rollNumber}',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.student,
                                arguments: StudentDetailArgs(
                                  classId: student.classId,
                                  rollNumber: student.rollNumber,
                                  className: classEntity.name,
                                  year: classEntity.year,
                                  tutorName: classEntity.tutorName,
                                ),
                              );
                            },
                          );
                        }).toList(),
                      );
                    },
                    error: (_, __) => const Text('Search failed'),
                    loading: () => const LinearProgressIndicator(),
                  ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Overall Statistics',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            _StatChip(label: 'Total', value: totals.total),
                            _StatChip(label: 'Red', value: totals.red),
                            _StatChip(label: 'Yellow', value: totals.yellow),
                            _StatChip(label: 'Green', value: totals.green),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () async {
                            await PdfService.generateAllClassesSummary(
                              context,
                              classes,
                              statsMap,
                              hodName,
                            );
                          },
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text('Generate All Classes Summary PDF'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Classes',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth >= 900
                        ? 4
                        : constraints.maxWidth >= 600
                            ? 3
                            : 2;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: classes.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.05,
                      ),
                      itemBuilder: (context, index) {
                        final classEntity = classes[index];
                        final stats = statsMap[classEntity.id];
                        return _ClassCard(
                          entity: classEntity,
                          stats: stats,
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.classScreen,
                              arguments: ClassScreenArgs(
                                classId: classEntity.id,
                                className: classEntity.name,
                                year: classEntity.year,
                                tutorName: classEntity.tutorName,
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
        error: (_, __) => const Center(child: Text('Failed to load classes')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Map<int, ClassStats> _statsMap(List<ClassStats>? stats) {
    if (stats == null) {
      return {};
    }
    return {for (final s in stats) s.classId: s};
  }

  ClassStats _totalStats(Map<int, ClassStats> statsMap) {
    int total = 0;
    int red = 0;
    int yellow = 0;
    int green = 0;
    for (final stat in statsMap.values) {
      total += stat.total;
      red += stat.red;
      yellow += stat.yellow;
      green += stat.green;
    }
    return ClassStats(
      classId: 0,
      total: total,
      red: red,
      yellow: yellow,
      green: green,
    );
  }
}

class _SearchBar extends StatefulWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.value, required this.onChanged});

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _SearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value &&
        _controller.text != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      decoration: const InputDecoration(
        labelText: 'Search by name, roll, or class',
        prefixIcon: Icon(Icons.search),
        border: OutlineInputBorder(),
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  final ClassEntity entity;
  final ClassStats? stats;
  final VoidCallback onTap;

  const _ClassCard({
    required this.entity,
    required this.stats,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statsText = stats == null
        ? 'No data'
        : 'R ${stats!.red} | Y ${stats!.yellow} | G ${stats!.green} | T ${stats!.total}';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entity.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(entity.year),
              const SizedBox(height: 8),
              Text(
                entity.tutorName.isEmpty ? 'Tutor: Not set' : entity.tutorName,
              ),
              const Spacer(),
              Text(statsText),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text('$label: $value'),
    );
  }
}
