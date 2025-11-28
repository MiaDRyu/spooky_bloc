import 'package:equatable/equatable.dart';
import 'package:spooky_bloc/models/audio_item.dart';

// Clase abstracta para los estados de la base de datos
abstract class DatabaseState extends Equatable {
  const DatabaseState();

  @override
  List<Object?> get props => [];
}

// Estado inicial
class DatabaseInitialState extends DatabaseState {}

// Estado de carga
class DatabaseLoadingState extends DatabaseState {}

// Estado cuando las canciones están cargadas exitosamente
class DatabaseLoadedState extends DatabaseState {
  final List<AudioItem> songs;
  final bool isInitialLoad;

  const DatabaseLoadedState({
    required this.songs,
    this.isInitialLoad = false,
  });

  @override
  List<Object?> get props => [songs, isInitialLoad];

  // Método copy para crear copias con modificaciones
  DatabaseLoadedState copyWith({
    List<AudioItem>? songs,
    bool? isInitialLoad,
  }) {
    return DatabaseLoadedState(
      songs: songs ?? this.songs,
      isInitialLoad: isInitialLoad ?? this.isInitialLoad,
    );
  }
}

// Estado cuando la base de datos está vacía
class DatabaseEmptyState extends DatabaseState {
  final String message;

  const DatabaseEmptyState({
    this.message = 'No hay canciones en la base de datos',
  });

  @override
  List<Object?> get props => [message];
}

// Estado de error
class DatabaseErrorState extends DatabaseState {
  final String error;

  const DatabaseErrorState({required this.error});

  @override
  List<Object?> get props => [error];
}

// Estado cuando se agrega una canción exitosamente
class SongAddedState extends DatabaseState {
  final AudioItem song;

  const SongAddedState({required this.song});

  @override
  List<Object?> get props => [song];
}

// Estado cuando se actualiza una canción exitosamente
class SongUpdatedState extends DatabaseState {
  final AudioItem song;

  const SongUpdatedState({required this.song});

  @override
  List<Object?> get props => [song];
}

// Estado cuando se elimina una canción exitosamente
class SongDeletedState extends DatabaseState {
  final int songId;

  const SongDeletedState({required this.songId});

  @override
  List<Object?> get props => [songId];
}