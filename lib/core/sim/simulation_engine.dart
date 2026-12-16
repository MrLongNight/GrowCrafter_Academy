// The worker factory remains beside its JSON isolate configuration.
// ignore_for_file: sort_constructors_first

import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/journal/grow_journal.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/climate/climate_equipment.dart';
import 'package:growcrafter_academy/core/sim/climate/room_climate.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/plant/plant_simulation.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';
import 'package:growcrafter_academy/core/time/sim_time.dart';

/// Immutable result of advancing the simulation.
final class SimulationOutput {
  /// Creates a simulation result.
  SimulationOutput({required this.state, required List<GameEvent> events})
    : events = List<GameEvent>.unmodifiable(events);

  /// Updated game snapshot.
  final GameState state;

  /// Typed events produced by the elapsed simulation interval.
  final List<GameEvent> events;
}

/// Deterministic simulation runner using fixed one-minute steps.
final class SimulationEngine {
  /// Creates a simulation engine with an optional approved strain registry.
  const SimulationEngine({
    this.strains = const {},
    this.baseEquipment = ClimateEquipmentSetup.basic,
  });

  /// Approved strain definitions keyed by stable identifier.
  final Map<String, StrainDef> strains;

  /// Basic equipment values used when no upgraded equipment is installed.
  final ClimateEquipmentSetup baseEquipment;

  /// Serializes the deterministic configuration needed by a worker isolate.
  Map<String, Object?> toJson() => {
    'strains': strains.values.map((strain) => strain.toJson()).toList(),
  };

  /// Restores an engine configuration in a worker isolate.
  factory SimulationEngine.fromJson(Map<String, Object?> json) {
    final rawStrains = json['strains'];
    if (rawStrains is! List) {
      throw const FormatException('Invalid simulation engine strain config.');
    }
    final strains = <String, StrainDef>{};
    for (final entry in rawStrains) {
      if (entry is! Map) {
        throw const FormatException('Invalid simulation engine strain entry.');
      }
      final strain = StrainDef.fromJson(Map<String, Object?>.from(entry));
      if (strains.containsKey(strain.id)) {
        throw FormatException('Duplicate simulation strain id: ${strain.id}');
      }
      strains[strain.id] = strain;
    }
    return SimulationEngine(strains: Map.unmodifiable(strains));
  }

  /// Advances [state] by [simElapsed], retaining any unfinished fixed step.
  SimulationOutput advance(GameState state, Duration simElapsed) {
    final clock = SimClock.fromState(state.sim);
    final rng = SeededRng.fromJson(state.rng);
    var nextState = state;
    final events = <GameEvent>[];
    clock.advance(simElapsed, (step) {
      nextState = _step(nextState, step, clock.simNow, rng, events);
    });
    nextState = nextState.copyWith(sim: clock.toState(), rng: rng.toJson());
    return SimulationOutput(state: nextState, events: events);
  }

  GameState _step(
    GameState state,
    Duration step,
    DateTime simNow,
    SeededRng rng,
    List<GameEvent> events,
  ) {
    if (step != kSimStep) {
      throw ArgumentError.value(step, 'step');
    }
    final equipment = _equipmentFor(state);
    final roomClimate = RoomClimate.at(
      baseline: state.room.environment,
      simTimeUtc: simNow,
    );
    final transpiration = state.plants
        .fold<double>(0, (total, plant) => total + plant.size * 0.08)
        .clamp(0, 1)
        .toDouble();
    final previousClimate = _previousClimate(state);
    final tentClimate = TentClimate.advanceMinute(
      room: roomClimate,
      equipment: equipment,
      simTimeUtc: simNow,
      plantTranspirationLoad: transpiration,
      previous: previousClimate,
    );

    final measurement = equipment.measure(
      temperatureCelsius: tentClimate.temperatureCelsius,
      relativeHumidityPercent: tentClimate.relativeHumidityPercent,
    );
    final plants = <PlantState>[];
    for (final plant in state.plants) {
      final strain = strains[plant.strainId];
      if (strain == null) {
        plants.add(plant);
        continue;
      }
      final lightOn = equipment.timer.isOnAt(simNow.hour);
      final result = PlantSimulation.advanceMinute(
        plant: plant,
        strain: strain,
        climate: tentClimate,
        lightFactor: lightOn ? equipment.lamp.lightFactor : 0,
        lightHoursPerDay: equipment.timer.hoursOn.toDouble(),
        rng: rng,
        lightOn: lightOn,
      );
      plants.add(result.plant);
      for (final event in result.events) {
        if (event is PlantDied) {
          events.add(
            PlantDied(
              cause: event.cause,
              contributingFactors: event.contributingFactors,
              learnLinkId: event.learnLinkId,
              plantId: plant.id,
              timeSeconds:
                  simNow
                      .add(const Duration(minutes: 1))
                      .millisecondsSinceEpoch ~/
                  1000,
            ),
          );
        } else {
          events.add(event);
        }
      }
    }

    final room = state.room.copyWith(
      additionalFields: {
        ...state.room.additionalFields,
        'tentClimate': tentClimate.toJson(),
        'measuredClimate': {
          'temperatureCelsius': measurement.temperatureCelsius,
          'relativeHumidityPercent': measurement.relativeHumidityPercent,
        },
      },
    );
    final journal = _appendJournalSample(
      state.journal,
      plants: plants,
      timeSeconds: simNow.millisecondsSinceEpoch ~/ 1000,
      temperatureCelsius: measurement.temperatureCelsius,
      humidityPercent: measurement.relativeHumidityPercent,
    );
    return state.copyWith(plants: plants, room: room, journal: journal);
  }

  ClimateEquipmentSetup _equipmentFor(GameState state) {
    final basic = baseEquipment;
    final timer = _itemOfType(state, 'timer');
    final lamp = _itemOfType(state, 'ledLamp');
    final exhaust = _itemOfType(state, 'exhaustFan');
    final circulation = _itemOfType(state, 'circulationFan');
    final candidateOnHour = _integer(
      timer?.attributes['onHour'],
      basic.timer.onHour,
    );
    final candidateOffHour = _integer(
      timer?.attributes['offHour'],
      basic.timer.offHour,
    );
    final validTimer =
        candidateOnHour >= 0 &&
        candidateOnHour < 24 &&
        candidateOffHour >= 0 &&
        candidateOffHour < 24 &&
        candidateOnHour != candidateOffHour;
    final onHour = validTimer ? candidateOnHour : basic.timer.onHour;
    final offHour = validTimer ? candidateOffHour : basic.timer.offHour;
    final distance = _number(
      lamp?.attributes['distanceCentimeters'],
      basic.lamp.distanceCentimeters,
    ).clamp(10, 150).toDouble();
    final exhaustSpeed = _number(
      exhaust?.attributes['speed'],
      1,
    ).clamp(0, 1).toDouble();
    final circulationSpeed = _number(
      circulation?.attributes['speed'],
      1,
    ).clamp(0, 1).toDouble();
    return ClimateEquipmentSetup(
      tentVolumeCubicMeters: basic.tentVolumeCubicMeters,
      lamp: LedLamp(
        powerWatts: basic.lamp.powerWatts,
        efficiency: basic.lamp.efficiency,
        distanceCentimeters: distance,
      ),
      exhaust: ExhaustFan(
        airflowCubicMetersPerHour:
            basic.exhaust.airflowCubicMetersPerHour * exhaustSpeed,
      ),
      filter: basic.filter,
      circulation: CirculationFan(
        airMovement: basic.circulation.airMovement * circulationSpeed,
      ),
      sensor: basic.sensor,
      timer: LightTimer(onHour: onHour, offHour: offHour),
    );
  }

  List<Object?> _appendJournalSample(
    List<Object?> existingJournal, {
    required List<PlantState> plants,
    required int timeSeconds,
    required double temperatureCelsius,
    required double humidityPercent,
  }) {
    final journal = List<Object?>.from(existingJournal);
    final index = journal.indexWhere(
      (entry) =>
          entry is Map<String, Object?> && entry['recordType'] == 'growJournal',
    );
    GrowJournal growJournal;
    if (index >= 0) {
      try {
        growJournal = GrowJournal.fromJson(
          Map<String, Object?>.from(journal[index]! as Map<String, Object?>),
        );
      } on Object {
        growJournal = GrowJournal(growId: 'main');
      }
    } else {
      growJournal = GrowJournal(growId: 'main');
    }

    final lastSample = growJournal.samples.isEmpty
        ? null
        : growJournal.samples.last;
    if (lastSample != null &&
        timeSeconds - lastSample.timeSeconds <
            const Duration(hours: 12).inSeconds) {
      return journal;
    }

    final moisture = plants.isEmpty
        ? 0.0
        : plants.fold<double>(0, (total, plant) => total + plant.moisture) /
              plants.length;
    final stress = plants.isEmpty
        ? 0.0
        : plants.fold<double>(0, (total, plant) => total + plant.stress) /
              plants.length;
    growJournal = growJournal.appendSample(
      JournalSample(
        timeSeconds: timeSeconds,
        moisturePercent: moisture,
        temperatureCelsius: temperatureCelsius,
        humidityPercent: humidityPercent,
        stressPercent: stress,
      ),
    );
    final serialized = <String, Object?>{
      'recordType': 'growJournal',
      ...growJournal.toJson(),
    };
    if (index >= 0) {
      journal[index] = serialized;
    } else {
      journal.add(serialized);
    }
    return journal;
  }

  TentClimate? _previousClimate(GameState state) {
    final raw = state.room.additionalFields['tentClimate'];
    if (raw is! Map) return null;
    try {
      return TentClimate.fromJson(Map<String, Object?>.from(raw));
    } on Object {
      return null;
    }
  }

  static const Map<String, Set<String>> _equipmentTypeAliases = {
    'ledLamp': {'ledLamp', 'led_lamp'},
    'exhaustFan': {'exhaustFan', 'exhaust_fan'},
    'circulationFan': {'circulationFan', 'circulation_fan'},
    'carbonFilter': {'carbonFilter', 'carbon_filter'},
    'thermoHygrometer': {'thermoHygrometer', 'thermo_hygrometer'},
    'timer': {'timer', 'timer_switch'},
  };

  EquipmentItemState? _itemOfType(GameState state, String type) {
    final acceptedTypes = _equipmentTypeAliases[type] ?? {type};
    for (final item in state.room.equipment.items.values) {
      if (acceptedTypes.contains(item.type)) return item;
    }
    return null;
  }

  int _integer(Object? value, int fallback) => value is int ? value : fallback;

  double _number(Object? value, double fallback) =>
      value is num && value.toDouble().isFinite ? value.toDouble() : fallback;
}
