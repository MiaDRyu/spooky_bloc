import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/models/audio_item.dart';
import 'package:spooky_bloc/states/player_states.dart';

//Creación de la clase Player Bloc para manejar Bloc
class PlayerBloc extends Bloc<PlayerEvents, PlayState> {
  //Atributos de la clase
  final AudioPlayer audioPlayer;
  final List<AudioItem> canciones;
  //Suscripciones que utilizaremos para manejar streams con listeners
  StreamSubscription? duracion, posicion, estado;

  //Constructor de PlayerBloc
  PlayerBloc({required this.audioPlayer, required this.canciones})
    : super(IniState()) {
      //Indicadores de los eventos (Cuando pase este evento hacer esto)
      on<LoadingEvent>(loading);
      on<PlayingEvent>(playing);
      on<PlayingPauseEvent>(playingPause);
      on<NextEvent>(next);
      on<PreviousEvent>(previous);
      on<SeekEvent>(seek);
      //Otro ejemplo de implementación (Menos organizado)
      on<UpdatePositionEvent>((event, emit) {
        if (state is PlayingState) {
          final actual = state as PlayingState;
          emit(actual.copy(position: event.position));
        }
      });
      on<UpdateDurationEvent>((event, emit) {
        if (state is PlayingState) {
          final actual = state as PlayingState;
          emit(actual.copy(duration: event.duration));
        }
      });
      on<SetVolumeEvent>(setVolume);
      on<SetPitchEvent>(setPitch);
      setup();
  }

  //Método para el evento de carga
  Future<void> loading(LoadingEvent event, Emitter<PlayState> emit) async {
    try {
      //Emitir el estado de carga
      emit(LodingState());

      //Tardate lo que te tengas que tardar, pero pausa al audioplayer y carga las canciones
      await audioPlayer.stop();

      await audioPlayer.setSourceAsset(canciones[event.index].assetPath);

      //Variable que obtiene la duración de la canción
      final Duration? dur = await audioPlayer.getDuration();

      //Emitir un playing state con el índice de la canción, la duración, posición
      //que no está reproduciendo, el volumen en máximo y si el estado es Playing
      //State que le de el pitch (Velocidad de reproducción) del estado, sino que
      //sea la velocidad normal
      emit(
        PlayingState(
          currentIndex: event.index,
          duration: dur ?? Duration.zero,
          position: Duration.zero,
          isPlaying: false,
          volume: 1.0,
          pitch: (state is PlayingState) ? (state as PlayingState).pitch : 1.0,
        ),
      );
      //Agregamos un PlayingEvent
      add(PlayingEvent());
      //Prints de debug en caso de errores
    } catch (e) {
      debugPrint(e.toString());
      emit(ErrorState(error: "Error: Audio no cargado"));
    }
  }

  //Cuando haya un PlayingEvent hacer...
  Future<void> playing(PlayingEvent event, Emitter<PlayState> emit) async {
    //Comprobamos si el estado es PlayingState
    if (state is PlayingState) {
      //Que se tarde lo que deba, pero que resuma la canción
      try {
        await audioPlayer.resume();
        //Establecer un PlayingState actual como el estado en que se encuentra actualmente
        final PlayingState actual = state as PlayingState;
        //Emitir la copia del PlayingState diciendole que ahora sí está reproduciendo
        emit(actual.copy(isPlaying: true));
        //Prints de debug
      } catch (e) {
        debugPrint(e.toString());
        emit(ErrorState(error: "Error: Audio no se pudo reproducir"));
      }
    }
  }

  //Método para cuando se pulse el botón de reproducir/pausar
  Future<void> playingPause(
    PlayingPauseEvent event,
    Emitter<PlayState> emit,
  ) async {
    //Comprobar si el estado es PlayingState
    if (state is PlayingState) {
      //De nuevo establecer el estado actual en una variable
      final actual = state as PlayingState;

      try {
        //Si en el estado actual se está reproduciendo, pausar la canción y emitir
        //Una copia del estado donde se establezca que ya no se está reproduciendo
        if (actual.isPlaying) {
          await audioPlayer.pause();
          emit(actual.copy(isPlaying: false));
          //Lo mismo pero al revés, si está pausado que reproduzca.
        } else {
          await audioPlayer.resume();
          emit(actual.copy(isPlaying: true));
        }
        //Prints de debug
      } catch (e) {
        emit(ErrorState(error: "Error al pausar o reanudar"));
      }
    }
  }

  //Cuando haya un NextEvent...
  Future<void> next(NextEvent event, Emitter<PlayState> emit) async {
    //Si el estado es PlayingState 
    if (state is PlayingState) {
      //Estado actual
      final actual = state as PlayingState;
      //Estado siguiente que es igual al índice actual más uno y sacamos el residuo
      //de la cantidad de canciones que tenemos (Esto para que se devuelva al inicio
      //cuando esté en la última canción)
      final siguiente = (actual.currentIndex + 1) % canciones.length;
      //Agregar un evento para cargar la canción que a su vez agrega un evento
      //Para reproducirla (""""Recursividad(?)"""")
      add(LoadingEvent(index: siguiente));
  }
}

  //Cuando haya un PreviousEvent...
  Future<void> previous(PreviousEvent event, Emitter<PlayState> emit) async {
    //Si el estado es PlayingState
  if (state is PlayingState) {
    //Estado actual
    final actual = state as PlayingState;
    //Si el índice del estado - 1 es menor que cero, devolver a la última canción
    final prevIndex = (actual.currentIndex - 1) < 0
        ? canciones.length - 1
        //Si no solamente restar el índice
        : actual.currentIndex - 1;
        //Agregar LoadingEvent
    add(LoadingEvent(index: prevIndex));
  }
}

  //Cuando haya un Seek Event
  Future<void> seek(SeekEvent event, Emitter<PlayState> emit) async {
    if (state is PlayingState) {
      //Usar la función seek de audioplayer pasandole la posición del evento
      await audioPlayer.seek(event.position);
    }
  }

  //Cuando haya un setVolumeEvent...
  Future<void> setVolume(SetVolumeEvent event, Emitter<PlayState> emit) async {
    //Usar la función de setVolume de audioplayer pasandole el volumen del evento
    await audioPlayer.setVolume(event.volume);
    
    if (state is PlayingState) {
      //Emitir una copia del estado con el volumen nuevo
      emit((state as PlayingState).copy(volume: event.volume));
    }
  }

  //Cuando haya un setPitchEvent
  Future<void> setPitch(SetPitchEvent event, Emitter<PlayState> emit) async {
  try {
    //Usar la función setPlaybackRate de audiplayer con el pitch del evento
    await audioPlayer.setPlaybackRate(event.pitch);
    if (state is PlayingState) {
      //Emitir una copia del estado con un pitch nuevo
      emit((state as PlayingState).copy(pitch: event.pitch));
    }
    //Prints de debug
  } catch (e) {
    debugPrint('Error setPitch: $e');
    emit(ErrorState(error: 'No se pudo cambiar el pitch'));
  }
}
  //Setup de Bloc (Como un InitState)
  void setup() {
    //Igualar el estado a un stream de audioplayer, el listen se suscribe a dicho
    //stream y manda estados cada vez que el playerState cambie
    estado = audioPlayer.onPlayerStateChanged.listen((playerState) {
      if (state is! PlayingState) return;
      //Variable que guarda el estado actual
      final estadoActual = state as PlayingState;
      //Agregar un Playing Event si PlayerState.playing es true y si el estadoActual
      //No está reproduciendo
      if (playerState == PlayerState.playing && !estadoActual.isPlaying) {
        add(PlayingEvent());
      }
      //Pausar si playerstate está pausado y el estado actual reproduce
      if (playerState == PlayerState.paused && estadoActual.isPlaying) {
        add(PlayingPauseEvent());
      }
    });

    posicion = audioPlayer.onPositionChanged.listen((pos) {
      add(UpdatePositionEvent(position: pos));
    });

    duracion = audioPlayer.onDurationChanged.listen((dur) {
      add(UpdateDurationEvent(duration: dur));
    });
  }
}
