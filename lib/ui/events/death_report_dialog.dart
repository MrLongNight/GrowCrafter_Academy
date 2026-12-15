import 'package:material_ui/material_ui.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/sim/harvest/death_report.dart';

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
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.eco_outlined, color: Colors.red, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _t(context, 'Pflanze verloren', 'Plant lost'),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _t(context, 'Ursache: ', 'Cause: ') +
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
                        _t(context, 'Verlauf der letzten Tage', 'Recent timeline'),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      if (report.timeline.length >= 2)
                        SizedBox(
                          height: 150,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _DeathTimelinePainter(report.timeline),
                          ),
                        )
                      else
                        Text(
                          _t(
                            context,
                            'Für diesen Zeitraum liegen nicht genügend Messwerte vor.',
                            'There are not enough saved measurements for this period.',
                          ),
                        ),
                      if (report.contributingFactors.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          _t(context, 'Begünstigende Faktoren', 'Contributing factors'),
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
                        _t(context, 'Passende Lerninhalte', 'Related learning content'),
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
                                'death-learning-' + recommendation.contentId,
                              ),
                              onPressed: () => onOpenLearningContent(
                                recommendation.contentId,
                              ),
                              icon: const Icon(Icons.school_outlined),
                              label: Text(
                                _learningTitle(context, recommendation.contentId),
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
                    child: Text(_t(context, 'Schließen', 'Close')),
                  ),
                  FilledButton(
                    key: const Key('death-report-new-grow'),
                    onPressed: onNewGrow,
                    child: Text(_t(context, 'Neuen Grow starten', 'Start a new grow')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _causeLabel(BuildContext context, PlantDeathCause cause) =>
      switch (cause) {
        PlantDeathCause.neglect => _t(context, 'Vernachlässigung', 'Neglect'),
        PlantDeathCause.rootRot => _t(context, 'Wurzelfäule', 'Root rot'),
        PlantDeathCause.nutrientBurn => _t(context, 'Nährstoffbrand', 'Nutrient burn'),
        PlantDeathCause.mold => _t(context, 'Schimmel', 'Mold'),
        PlantDeathCause.heat => _t(context, 'Hitzeschaden', 'Heat damage'),
        PlantDeathCause.cold => _t(context, 'Kälteschaden', 'Cold damage'),
        PlantDeathCause.other => _t(context, 'Unbekannte Ursache', 'Unknown cause'),
      };

  String _factorLabel(BuildContext context, String factor) => switch (factor) {
    'underwatering' => _t(context, 'Zu wenig Wasser', 'Underwatering'),
    'overwatering' => _t(context, 'Zu viel Wasser', 'Overwatering'),
    'nutrientDeficiency' => _t(context, 'Nährstoffmangel', 'Nutrient deficiency'),
    'nutrientBurn' => _t(context, 'Nährstoffbrand', 'Nutrient burn'),
    'heatStress' => _t(context, 'Hitzestress', 'Heat stress'),
    'coldStress' => _t(context, 'Kältestress', 'Cold stress'),
    'excessHumidity' => _t(context, 'Erhöhte Luftfeuchtigkeit', 'Elevated humidity'),
    'lowHumidity' => _t(context, 'Niedrige Luftfeuchtigkeit', 'Low humidity'),
    'moldPressure' => _t(context, 'Schimmeldruck', 'Mold pressure'),
    'lightInsufficient' => _t(context, 'Zu wenig Licht', 'Insufficient light'),
    'lightTooClose' => _t(context, 'Lampe zu nah', 'Lamp too close'),
    'substratePhStress' => _t(context, 'Substrat-pH außerhalb des Bereichs', 'Substrate pH outside range'),
    'germinationFailed' => _t(context, 'Keimung fehlgeschlagen', 'Germination failed'),
    _ => factor,
  };

  String _learningTitle(BuildContext context, String contentId) =>
      switch (contentId) {
        DeathLearningIds.watering => _t(context, 'Wasser & Gießen', 'Watering'),
        DeathLearningIds.nutrients => _t(context, 'Nährstoffe', 'Nutrients'),
        DeathLearningIds.climate => _t(context, 'Klima & Luftfeuchtigkeit', 'Climate & humidity'),
        DeathLearningIds.lighting => _t(context, 'Licht & Beleuchtung', 'Lighting'),
        DeathLearningIds.substrate => _t(context, 'Substrat & Töpfe', 'Substrate & pots'),
        DeathLearningIds.genetics => _t(context, 'Samen & Genetik', 'Seeds & genetics'),
        _ => contentId,
      };
}

String _t(BuildContext context, String de, String en) =>
    Localizations.localeOf(context).languageCode == 'de' ? de : en;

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
