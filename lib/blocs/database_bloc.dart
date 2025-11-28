import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spooky_bloc/database/database_helper.dart';
import 'package:spooky_bloc/events/database_events.dart';
import 'package:spooky_bloc/models/audio_item.dart';
import 'package:spooky_bloc/states/database_states.dart';

// BLoC para manejar la base de datos
class DatabaseBloc extends Bloc<DatabaseEvent, DatabaseState> {
  final DatabaseHelper databaseHelper;

  DatabaseBloc({required this.databaseHelper}) : super(DatabaseInitialState()) {
    // Registrar los manejadores de eventos
    on<InitializeDatabaseEvent>(_onInitializeDatabase);
    on<LoadAllSongsEvent>(_onLoadAllSongs);
    on<AddSongEvent>(_onAddSong);
    on<UpdateSongEvent>(_onUpdateSong);
    on<DeleteSongEvent>(_onDeleteSong);
    on<CheckIfSongsExistEvent>(_onCheckIfSongsExist);
  }

  // Manejador para inicializar la base de datos
  Future<void> _onInitializeDatabase(
    InitializeDatabaseEvent event,
    Emitter<DatabaseState> emit,
  ) async {
    try {
      //Emitimos un estado de que la base de datos se está cargando
      emit(DatabaseLoadingState());

      // Cargar canciones iniciales (solo si no existen)
      await databaseHelper.loadInitialSongs();

      // Cargar todas las canciones
      final songs = await databaseHelper.getAllAudioItems();

      //Si no hay canciones en la base de datos
      if (songs.isEmpty) {
        emit(const DatabaseEmptyState());
      } else {
        //Si hay canciones en la base de datos (Es más por formalidad que otra cosa)
        emit(DatabaseLoadedState(songs: songs, isInitialLoad: true));
      }
    } catch (e) {
      //Estado de error
      emit(DatabaseErrorState(error: 'Error al inicializar: $e'));
    }
  }

  // Manejador para cargar todas las canciones
  Future<void> _onLoadAllSongs(
    LoadAllSongsEvent event,
    Emitter<DatabaseState> emit,
  ) async {
    try {
      //Estado de carga de canciones
      emit(DatabaseLoadingState());

      //Igual obtener las canciones con el databaseHelper
      final songs = await databaseHelper.getAllAudioItems();

      if (songs.isEmpty) {
        emit(const DatabaseEmptyState());
      } else {
        emit(DatabaseLoadedState(songs: songs));
      }
    } catch (e) {
      emit(DatabaseErrorState(error: 'Error al cargar canciones: $e'));
    }
  }

  // Manejador para agregar una canción
  Future<void> _onAddSong(
    AddSongEvent event,
    Emitter<DatabaseState> emit,
  ) async {
    try {
      final currentState = state;

      // Insertar la canción en la BD
      final songId = await databaseHelper.insertAudioItem(event.song);

      // Crear una copia de la canción con el ID asignado
      final songWithId = event.song.copyWith(id: songId);

      // Emitir estado de canción agregada
      emit(SongAddedState(song: songWithId));

      // Recargar todas las canciones para actualizar la lista
      if (currentState is DatabaseLoadedState) {
        final updatedSongs = List<AudioItem>.from(currentState.songs)
          ..add(songWithId);
        emit(DatabaseLoadedState(songs: updatedSongs));
      } else {
        // Si no hay estado cargado, cargar todas las canciones
        add(LoadAllSongsEvent());
      }
    } catch (e) {
      emit(DatabaseErrorState(error: 'Error al agregar canción: $e'));
    }
  }

  // Manejador para actualizar una canción
  Future<void> _onUpdateSong(
    UpdateSongEvent event,
    Emitter<DatabaseState> emit,
  ) async {
    try {
      if (event.song.id == null) {
        emit(const DatabaseErrorState(
            error: 'No se puede actualizar: la canción no tiene ID'));
        return;
      }

      final currentState = state;

      // Actualizar en la BD
      await databaseHelper.updateAudioItem(event.song);

      // Emitir estado de canción actualizada
      emit(SongUpdatedState(song: event.song));

      // Actualizar la lista si hay un estado cargado
      if (currentState is DatabaseLoadedState) {
        final updatedSongs = currentState.songs.map((song) {
          return song.id == event.song.id ? event.song : song;
        }).toList();
        emit(DatabaseLoadedState(songs: updatedSongs));
      } else {
        add(LoadAllSongsEvent());
      }
    } catch (e) {
      emit(DatabaseErrorState(error: 'Error al actualizar canción: $e'));
    }
  }

  // Manejador para eliminar una canción
  Future<void> _onDeleteSong(
    DeleteSongEvent event,
    Emitter<DatabaseState> emit,
  ) async {
    try {
      final currentState = state;

      // Eliminar de la BD
      await databaseHelper.deleteAudioItem(event.songId);

      // Emitir estado de canción eliminada
      emit(SongDeletedState(songId: event.songId));

      // Actualizar la lista si hay un estado cargado
      if (currentState is DatabaseLoadedState) {
        final updatedSongs = currentState.songs
            .where((song) => song.id != event.songId)
            .toList();

        if (updatedSongs.isEmpty) {
          emit(const DatabaseEmptyState());
        } else {
          emit(DatabaseLoadedState(songs: updatedSongs));
        }
      } else {
        add(LoadAllSongsEvent());
      }
    } catch (e) {
      emit(DatabaseErrorState(error: 'Error al eliminar canción: $e'));
    }
  }

  // Manejador para verificar si existen canciones
  Future<void> _onCheckIfSongsExist(
    CheckIfSongsExistEvent event,
    Emitter<DatabaseState> emit,
  ) async {
    try {
      final hasSongs = await databaseHelper.hasAudioItems();

      if (hasSongs) {
        // Cargar las canciones si existen
        add(LoadAllSongsEvent());
      } else {
        emit(const DatabaseEmptyState(
            message: 'No hay canciones. Inicializa la base de datos.'));
      }
    } catch (e) {
      emit(DatabaseErrorState(error: 'Error al verificar canciones: $e'));
    }
  }
}