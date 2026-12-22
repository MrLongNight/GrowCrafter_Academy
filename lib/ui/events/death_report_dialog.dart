import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/sim/harvest/death_report.dart';
import 'package:growcrafter_academy/l10n/generated/app_localizations.dart';
import 'package:growcrafter_academy/ui/comic/comic_panel.dart';
import 'package:material_ui/material_ui.dart';

/// Explains a plant death, recent conditions and related learning content.
class DeathReportDialog extends StatelessWidget {
  /// Creates the plant-death report dialog.
  const DeathReportDialog({
    required this.report,
    required this.onOpenLearningContent,
    required this.onNewGrow,
    super.key,
  });

  /// Report assembled from the death event and saved timeline samples.
  final DeathReport report;

  /// Opens a stable learning-content identifier.
  final ValueChanged<String> onOpenLearningContent;

  /// Starts a fresh grow after the report is reviewed.
  final VoidCallback onNewGrow;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: const Key('death-report-dialog'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: ComicPanel(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720, maxHeight: 680),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.eco_outlined,
                    color: Theme.of(context).colorScheme.error,
                    size: 30,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.death_report_plant_lost,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)!.death_report_cause +
                    _causeLabel(context, report.cause),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!
                            .death_report_recent_timeline,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      if (report.timeline.length >= 2) ...[
                        ExcludeSemantics(
                          child: SizedBox(
                            height: 112,
                            width: double.infinity,
                            child: CustomPaint(
                              painter: _DeathTimelinePainter(report.timeline),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 10,
                          runSpacing: 2,
                          children: [
                            _legendItem(
                              context,
                              Icons.water_drop_outlined,
                              const Color(0xFF2E7D32),
                              AppLocalizations.of(context)!
                                  .grow_room_moisture_2,
                            ),
                            _legendItem(
                              context,
                              Icons.cloud_outlined,
                              const Color(0xFF1565C0),
                              AppLocalizations.of(context)!
                                  .grow_room_humidity_2,
                            ),
                            _legendItem(
                              context,
                              Icons.warning_amber_rounded,
                              const Color(0xFFC65102),
                              AppLocalizations.of(context)!.grow_room_stress,
                            ),
                            _legendItem(
                              context,
                              Icons.thermostat,
                              const Color(0xFF8A5A00),
                              AppLocalizations.of(context)!
                                  .grow_room_temperature,
                            ),
                          ],
                        ),
                      ] else
                        Text(
                          AppLocalizations.of(context)!
                              .death_report_there_are_not_enough_saved,
                        ),
                      if (report.contributingFactors.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(context)!
                              .death_report_contributing_factors,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final factor in report.contributingFactors)
                              Chip(label: Text(_factorLabel(context, factor))),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(context)!
                            .death_report_related_learning_content,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      for (final recommendation in report.recommendations)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              key: Key(
                                'death-learning-${recommendation.contentId}',
                              ),
                              onPressed: () => onOpenLearningContent(
                                recommendation.contentId,
                              ),
                              icon: const Icon(Icons.school_outlined),
                              label: Text(
                                _learningTitle(
                                  context,
                                  recommendation.contentId,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      AppLocalizations.of(context)!.death_report_close,
                    ),
                  ),
                  FilledButton(
                    key: const Key('death-report-new-grow'),
                    onPressed: onNewGrow,
                    child: Text(
                      AppLocalizations.of(context)!
                          .death_report_start_a_new_grow,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legendItem(
    BuildContext context,
    IconData icon,
    Color color,
    String label,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 4),
      Text(label, style: Theme.of(context).textTheme.labelSmall),
    ],
  );

  String _causeLabel(BuildContext context, PlantDeathCause cause) =>
      switch (cause) {
        PlantDeathCause.neglect => AppLocalizations.of(
          context,
        )!.game_event_death_cause_neglect,
        PlantDeathCause.rootRot => AppLocalizations.of(
          context,
        )!.game_event_death_cause_root_rot,
        PlantDeathCause.nutrientBurn => AppLocalizations.of(
          context,
        )!.game_event_death_cause_nutrient_burn,
        PlantDeathCause.mold => AppLocalizations.of(
          context,
        )!.game_event_death_cause_mold,
        PlantDeathCause.heat => AppLocalizations.of(
          context,
        )!.death_report_heat_damage,
        PlantDeathCause.cold => AppLocalizations.of(
          context,
        )!.death_report_cold_damage,
        PlantDeathCause.other => AppLocalizations.of(
          context,
        )!.game_event_death_cause_other,
      };

  String _factorLabel(BuildContext context, String factor) => switch (factor) {
    'underwatering' => AppLocalizations.of(context)!.death_report_underwatering,
    'overwatering' => AppLocalizations.of(context)!.death_report_overwatering,
    'nutrientDeficiency' => AppLocalizations.of(
      context,
    )!.death_report_nutrient_deficiency,
    'nutrientBurn' => AppLocalizations.of(
      context,
    )!.game_event_death_cause_nutrient_burn,
    'heatStress' => AppLocalizations.of(context)!.death_report_heat_stress,
    'coldStress' => AppLocalizations.of(context)!.death_report_cold_stress,
    'excessHumidity' => AppLocalizations.of(
      context,
    )!.death_report_elevated_humidity,
    'lowHumidity' => AppLocalizations.of(context)!.death_report_low_humidity,
    'moldPressure' => AppLocalizations.of(context)!.death_report_mold_pressure,
    'lightInsufficient' => AppLocalizations.of(
      context,
    )!.death_report_insufficient_light,
    'lightTooClose' => AppLocalizations.of(
      context,
    )!.death_report_lamp_too_close,
    'substratePhStress' => AppLocalizations.of(
      context,
    )!.death_report_substrate_ph_outside_range,
    'germinationFailed' => AppLocalizations.of(
      context,
    )!.death_report_germination_failed,
    _ => factor,
  };

  String _learningTitle(BuildContext context, String contentId) =>
      switch (contentId) {
        DeathLearningIds.watering => AppLocalizations.of(
          context,
        )!.death_report_watering,
        DeathLearningIds.nutrients => AppLocalizations.of(
          context,
        )!.death_report_nutrients,
        DeathLearningIds.climate => AppLocalizations.of(
          context,
        )!.death_report_climate_humidity,
        DeathLearningIds.lighting => AppLocalizations.of(
          context,
        )!.death_report_lighting,
        DeathLearningIds.substrate => AppLocalizations.of(
          context,
        )!.death_report_substrate_pots,
        DeathLearningIds.genetics => AppLocalizations.of(
          context,
        )!.death_report_seeds_genetics,
        _ => contentId,
      };
}

class _DeathTimelinePainter extends CustomPainter {
  _DeathTimelinePainter(this.points);

  final List<DeathTimelinePoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 8.0;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    final grid = Paint()
      ..color = Colors.black12
      ..strokeWidth = 1;
    for (var index = 0; index <= 4; index++) {
      final y = rect.top + rect.height * index / 4;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), grid);
    }
    _draw(
      canvas,
      rect,
      points.map((point) => point.moisturePercent).toList(),
      Colors.green,
    );
    _draw(
      canvas,
      rect,
      points.map((point) => point.humidityPercent).toList(),
      Colors.blue,
    );
    _draw(
      canvas,
      rect,
      points.map((point) => point.stressPercent).toList(),
      Colors.deepOrange,
    );
    _draw(
      canvas,
      rect,
      points
          .map(
            (point) => ((point.temperatureCelsius + 10) / 70 * 100)
                .clamp(0, 100)
                .toDouble(),
          )
          .toList(),
      Colors.amber,
    );
  }

  void _draw(Canvas canvas, Rect rect, List<double> values, Color color) {
    if (values.length < 2) return;
    final path = Path();
    for (var index = 0; index < values.length; index++) {
      final x = rect.left + rect.width * index / (values.length - 1);
      final y = rect.bottom - rect.height * values[index].clamp(0, 100) / 100;
      if (index == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _DeathTimelinePainter oldDelegate) =>
      oldDelegate.points != points;
}
