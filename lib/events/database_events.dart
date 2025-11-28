import 'package:equatable/equatable.dart';
import 'package:spooky_bloc/models/audio_item.dart';

// Clase abstracta para los eventos de la base de datos
abstract class DatabaseEvent extends Equatable {
  const DatabaseEvent();

  @override
  List<Object?> get props => [];
}

// Evento para inicializar la base de datos y cargar canciones
class InitializeDatabaseEvent extends DatabaseEvent {}

// Evento para cargar todas las canciones desde la BD
class LoadAllSongsEvent extends DatabaseEvent {}

// Evento para agregar una canción
class AddSongEvent extends DatabaseEvent {
  final AudioItem song;

  const AddSongEvent({required this.song});

  @override
  List<Object?> get props => [song];
}

// Evento para actualizar una canción
class UpdateSongEvent extends DatabaseEvent {
  final AudioItem song;

  const UpdateSongEvent({required this.song});

  @override
  List<Object?> get props => [song];
}

// Evento para eliminar una canción
class DeleteSongEvent extends DatabaseEvent {
  final int songId;

  const DeleteSongEvent({required this.songId});

  @override
  List<Object?> get props => [songId];
}

// Evento para verificar si hay canciones en la BD
class CheckIfSongsExistEvent extends DatabaseEvent {}