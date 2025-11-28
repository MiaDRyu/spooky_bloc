import 'package:equatable/equatable.dart';

//Creación de la clase PlayState con equatable
abstract class PlayState extends Equatable {
  const PlayState();

  @override
  List<Object> get props => [];
}

//InitState,LodingState y Error state
class IniState extends PlayState {}

class LodingState extends PlayState {}

class ErrorState extends PlayState {
  final String error;

  const ErrorState({required this.error});

  @override
  List<Object> get props => [error];
}

//Creación de la clase PlayingState con los atributos de índice actual, duración
//posición, volumen, pitch y si reproduce o no.
class PlayingState extends PlayState {
  final int currentIndex;
  final Duration duration;
  final Duration position;
  final double volume;
  final double pitch;
  final bool isPlaying;

  //Constructor del estado
  const PlayingState({
    required this.currentIndex,
    required this.duration,
    required this.position,
    required this.isPlaying,
    required this.volume,
    required this.pitch,
  });

  //Props para equatable
  @override
  List<Object> get props => [currentIndex, duration, position, volume, pitch, isPlaying];

  //Copia de PlayingState con la que actualizaremos los estados según los eventos
  PlayingState copy({
    int? currentIndex,
    Duration? duration,
    Duration? position,
    double? volume,
    double? pitch,
    bool? isPlaying,
  }) {
    //Constructor copia
    return PlayingState(
      currentIndex: currentIndex ?? this.currentIndex,
      duration: duration ?? this.duration,
      position: position ?? this.position,
      volume: volume ?? this.volume,
      pitch: pitch ?? this.pitch,
      isPlaying: isPlaying ?? this.isPlaying,
    );
  }
}
