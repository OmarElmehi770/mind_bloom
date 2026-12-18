import 'package:equatable/equatable.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result/result.dart';
import '../../domain/entities/timeline_event.dart';
import '../../domain/repositories/progress_repository.dart';

enum ProgressStatus { initial, loading, loaded, failure }

class ProgressTimelineState extends Equatable {
  const ProgressTimelineState({
    this.status = ProgressStatus.initial,
    this.events = const [],
    this.selectedType,
    this.errorMessage,
  });

  final ProgressStatus status;
  final List<TimelineEvent> events;
  final TimelineEventType? selectedType; // null = 'All'
  final String? errorMessage;

  List<TimelineEvent> get filteredEvents {
    if (selectedType == null) return events;
    return events.where((e) => e.type == selectedType).toList();
  }

  /// Extracts numeric score data points sorted chronologically for fl_chart
  List<FlSpot> get chartSpots {
    final scored = events.where((e) => e.score != null).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    if (scored.isEmpty) return const [];
    return scored.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.score!.toDouble());
    }).toList();
  }

  ProgressTimelineState copyWith({
    ProgressStatus? status,
    List<TimelineEvent>? events,
    TimelineEventType? selectedType,
    bool clearType = false,
    String? errorMessage,
  }) =>
      ProgressTimelineState(
        status: status ?? this.status,
        events: events ?? this.events,
        selectedType: clearType ? null : (selectedType ?? this.selectedType),
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [status, events, selectedType, errorMessage];
}

class ProgressTimelineCubit extends Cubit<ProgressTimelineState> {
  ProgressTimelineCubit(this._repo) : super(const ProgressTimelineState());

  final ProgressRepository _repo;

  Future<void> load(String childId) async {
    emit(state.copyWith(status: ProgressStatus.loading));
    final result = await _repo.getTimelineEventsForChild(childId);
    emit(switch (result) {
      Ok(data: final list) => ProgressTimelineState(
          status: ProgressStatus.loaded,
          events: list,
          selectedType: state.selectedType,
        ),
      Err(:final failure) => state.copyWith(
          status: ProgressStatus.failure,
          errorMessage: failure.message,
        ),
    });
  }

  void filterType(TimelineEventType? type) {
    if (type == null) {
      emit(state.copyWith(clearType: true));
    } else {
      emit(state.copyWith(selectedType: type));
    }
  }

  Future<void> logEvent(TimelineEvent event) async {
    final result = await _repo.recordEvent(event);
    if (result is Ok<TimelineEvent>) {
      emit(state.copyWith(
        events: [result.data, ...state.events],
      ));
    }
  }
}
