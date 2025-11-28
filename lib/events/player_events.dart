import 'package:equatable/equatable.dart';

//Creación de la clase PlayerEvents con Equatable
abstract class PlayerEvents extends Equatable {
  const PlayerEvents();

  //Lista de props que obtendrá Equatable
  @override
  List<Object> get props => [];
}

//LoadingEvent que requiere el índex de la canción
class LoadingEvent extends PlayerEvents {
  final int index;

  const LoadingEvent({required this.index});

  //Equatable recibe los props de index
  @override
  List<Object> get props => [index];
}

//Evento para actualizar la posición
class UpdatePositionEvent extends PlayerEvents {
  final Duration position;
  const UpdatePositionEvent({required this.position});
}

//Evento para actualizar la duración
class UpdateDurationEvent extends PlayerEvents {
  final Duration duration;
  const UpdateDurationEvent({required this.duration});
}

//Eventos de reproducción, pausa, next, previous...
class PlayingEvent extends PlayerEvents {}

class PlayingPauseEvent extends PlayerEvents {}

class NextEvent extends PlayerEvents {}

class PreviousEvent extends PlayerEvents {}

//SeekEvent que requiere la duración
class SeekEvent extends PlayerEvents {
  final Duration position;

  const SeekEvent({required this.position});
  @override
  List<Object> get props => [position];
}

//Eventos para actualizar el volumen y el pitch
class SetVolumeEvent extends PlayerEvents {
  final double volume;
  const SetVolumeEvent({required this.volume});
}

class SetPitchEvent extends PlayerEvents {
  final double pitch;
  const SetPitchEvent({required this.pitch});

  @override
  List<Object> get props => [pitch];
}