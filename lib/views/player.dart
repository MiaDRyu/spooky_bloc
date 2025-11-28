import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slider_drawer/flutter_slider_drawer.dart';
import 'package:spooky_bloc/blocs/database_bloc.dart';
import 'package:spooky_bloc/events/database_events.dart';
import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/states/database_states.dart';
import 'package:spooky_bloc/states/player_states.dart';
import 'package:spooky_bloc/views/settings.dart';
import 'package:spooky_bloc/views/swiper.dart';
import 'package:spooky_bloc/widgets/botonera.dart';
import 'package:spooky_bloc/widgets/circular_progress.dart';
import 'package:spooky_bloc/widgets/slider.dart';

import '../blocs/player_bloc.dart';
import '../models/audio_item.dart';

// Página principal del reproductor
class Player extends StatefulWidget {
  final AudioPlayer audioPlayer;

  const Player({Key? key, required this.audioPlayer}) : super(key: key);

  @override
  _PlayerState createState() => _PlayerState();
}

// Creación de la clase _PlayerState
class _PlayerState extends State<Player> {
  //Lista de canciones que se cargará desde la base de datos
  List<AudioItem> audioList = [];
  
  // Atributos de PlayerBloc, color y PageController para el swiper
  PlayerBloc? bloc;
  Color? wormColor;
  PageController? pageController;
  // Atributo llave global para el control del SliderDrawer
  GlobalKey<SliderDrawerState> _sliderDrawerKey = GlobalKey<SliderDrawerState>();

  // Initstate para los atributos
  @override
  void initState() {
    super.initState();
    wormColor = Color.fromARGB(255, 218, 28, 209);
    pageController = PageController(viewportFraction: .8);
    
    //Inicializar la base de datos usando BLoC
    context.read<DatabaseBloc>().add(InitializeDatabaseEvent());
  }

  // Construcción del widget principal
  @override
  Widget build(BuildContext context) {
    //Usar BlocBuilder para escuchar cambios en DatabaseBloc
    return BlocBuilder<DatabaseBloc, DatabaseState>(
      builder: (context, databaseState) {
        // Mostrar indicador de carga
        if (databaseState is DatabaseLoadingState) {
          return Scaffold(
            backgroundColor: const Color(0xff21176e),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: wormColor,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Cargando canciones...',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        }

        // Mostrar error
        if (databaseState is DatabaseErrorState) {
          return Scaffold(
            backgroundColor: const Color(0xff21176e),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, color: Colors.red, size: 60),
                  SizedBox(height: 20),
                  Text(
                    'Error: ${databaseState.error}',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      context.read<DatabaseBloc>().add(InitializeDatabaseEvent());
                    },
                    child: Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        // Mostrar mensaje si no hay canciones
        if (databaseState is DatabaseEmptyState) {
          return Scaffold(
            backgroundColor: const Color(0xff21176e),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.music_off, color: Colors.white54, size: 60),
                  SizedBox(height: 20),
                  Text(
                    databaseState.message,
                    style: TextStyle(color: Colors.white, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      context.read<DatabaseBloc>().add(InitializeDatabaseEvent());
                    },
                    child: Text('Cargar canciones'),
                  ),
                ],
              ),
            ),
          );
        }

        // Si hay canciones cargadas
        if (databaseState is DatabaseLoadedState) {
          audioList = databaseState.songs;

          // Inicializar PlayerBloc si aún no existe o si es la carga inicial
          if (bloc == null || databaseState.isInitialLoad) {
            bloc = PlayerBloc(
              audioPlayer: widget.audioPlayer,
              canciones: audioList,
            );
            bloc?.add(LoadingEvent(index: 0));
          }

          return _buildPlayerContent();
        }

        // Estado por defecto
        return Scaffold(
          backgroundColor: const Color(0xff21176e),
          body: Center(
            child: CircularProgressIndicator(color: wormColor),
          ),
        );
      },
    );
  }

  // Widget separado para el contenido del reproductor
  Widget _buildPlayerContent() {
    return BlocProvider.value(
      value: bloc!,
      child: Material(
        // SliderDrawer que abre un menú lateral
        child: SliderDrawer(
          key: _sliderDrawerKey,
          appBar: SliderAppBar(
            config: SliderAppBarConfig(
              backgroundColor: Color.fromARGB(255, 218, 28, 209),
              title: Text(
                "JazyPlayer",
                style: TextStyle(
                  fontFamily: "DMSerif",
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              trailing: IconButton(
                icon: Icon(Icons.settings, color: Colors.white),
                onPressed: () {
                  // ModalBottomSheet abierta por el botón de Settings
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (modalContext) {
                      // Padding para ajustar a la pantalla
                      return Padding(
                        padding: MediaQuery.of(context).viewInsets,
                        child: BlocProvider.value(
                          value: bloc!,
                          child: const Settings(),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
          sliderOpenSize: 179,
          slider: _buildDrawerMenu(context),
          child: _buildMainContent(context),
        ),
      ),
    );
  }

  // Constructor del SliderDrawer
  Widget _buildDrawerMenu(BuildContext context) {
    return Material(
      color: const Color(0xff1e1e2c),
      // Contenedor principal
      child: Container(
        padding: const EdgeInsets.only(top: 50, left: 20, right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ícono bonito
            CircleAvatar(
              radius: 50,
              backgroundColor: Color.fromARGB(255, 218, 28, 209),
              child: Icon(
                Icons.music_note,
                size: 50,
                color: Colors.white,
              ),
            ),
            // Título de la aplicación
            SizedBox(height: 20),
            Text(
              "JazyPlayer",
              style: TextStyle(
                fontFamily: "DMSerif",
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            // Pequeña separación
            SizedBox(height: 10),
            SizedBox(height: 40),
            // Constructor de los ítems del menú
            _buildMenuItem(
              // Botón para canción anterior
              icon: Icons.skip_previous,
              title: "Anterior",
              onTap: () async {
                if (_sliderDrawerKey.currentState != null) {
                  _sliderDrawerKey.currentState!.closeSlider();
                }
                // Calcular índice anterior
                final currentState = bloc?.state;
                if (currentState is PlayingState) {
                  final prevIndex = (currentState.currentIndex - 1) < 0
                      ? audioList.length - 1
                      : currentState.currentIndex - 1;
                  // Necesitamos hacer esto antes de mandar el evento pues
                  // Al estar en un contexto distinto puede dar errores
                  // Animar el pageController para el swiper
                  if (pageController != null && pageController!.hasClients) {
                    await pageController!.animateToPage(
                      prevIndex,
                      // Añadimos la duración para que se termine la animación
                      // antes de cargar la canción y que no se quede a medias
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                    );
                  }
                }
                // Disparar evento
                bloc?.add(PreviousEvent());
              },
            ),
            // Construir otro item del menú
            _buildMenuItem(
              icon: Icons.skip_next,
              title: "Siguiente",
              onTap: () async {
                // Cerrar el sliderDrawer después de hacer click
                if (_sliderDrawerKey.currentState != null) {
                  _sliderDrawerKey.currentState!.closeSlider();
                }

                // Calcular índice siguiente
                final currentState = bloc?.state;
                if (currentState is PlayingState) {
                  final nextIndex =
                      (currentState.currentIndex + 1) % audioList.length;

                  // Animar el pageController
                  if (pageController != null && pageController!.hasClients) {
                    await pageController!.animateToPage(
                      nextIndex,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                    );
                  }
                }
                // Disparar evento
                bloc?.add(NextEvent());
              },
            ),
            // Barra divisoria
            Divider(color: Colors.white24, height: 40),
            // Construimos otro item para el menú
            _buildMenuItem(
              icon: Icons.info_outline,
              title: "Acerca de",
              onTap: () {
                if (_sliderDrawerKey.currentState != null) {
                  _sliderDrawerKey.currentState!.closeSlider();
                }
                // Mostrar ventana de dialogo al pulsar el acerca de:
                _showAboutDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widget que construye los items, lo usamos para construir los items de
  // SliderDrawer
  Widget _buildMenuItem({
    // Atributos requeridos del widget con el que construimos
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            children: [
              Icon(icon, color: Color.fromARGB(255, 218, 28, 209), size: 24),
              SizedBox(width: 16),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Dialogo que mostramos al pulsar el botón de acerca de:
  void _showAboutDialog(BuildContext context) {
    // ShowDialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xff1e1e2c),
        title: Text(
          "Acerca de JazyPlayer",
          style: TextStyle(
            fontFamily: "DMSerif",
            color: Colors.white,
          ),
        ),
        content: Text(
          "Reproductor de música desarrollado con Flutter y Bloc.\n\nVersión 1.0.0\n\n© 2025",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cerrar",
              style: TextStyle(color: Color.fromARGB(255, 218, 28, 209)),
            ),
          ),
        ],
      ),
    );
  }

  // Widget para construir el contenido principal del sliderDrawer
  Widget _buildMainContent(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff21176e),
      body: SafeArea(
        child: BlocListener<PlayerBloc, PlayState>(
          // El listener no hace nada, pero es un parámetro requerido
          listener: (context, state) {},
          child: Column(
            children: <Widget>[
              Expanded(
                flex: 3,
                // Swiper de la aplicación
                child: Swiper(
                  pageController: pageController!,
                  audioList: audioList,
                  color: wormColor!,
                  bloc: bloc!,
                ),
              ),
              // BlocBuilder para usar estados y Bloc

              BlocBuilder<PlayerBloc, PlayState>(
                builder: (context, state) {
                  if (state is PlayingState) {
                    final index = state.currentIndex;
                    final item = audioList[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      // Mostramos los detalles de la canción reproduciéndose
                      child: Column(
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            item.artist,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.white70,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }
                  return SizedBox.shrink();
                },
              ),

              // Expanded que muestra el circular Slider (Se usa expanded para
              // no romper la armonía de la UI)
              Expanded(
                flex: 2,
                child: CircularProgress(sliderColor: wormColor!),
              ),
              SizedBox(height: 15),
              // De nuevo BlocBuilder para usar el estado para la SeekBar
              BlocBuilder<PlayerBloc, PlayState>(
                builder: (context, state) {
                  return SeekBar(color: wormColor!);
                },
              ),
              SizedBox(height: 10),
              // Botonera de la aplicación (Le pasamos pageController para que
              // Pueda controlar el Swiper también)
              Botonera(pageController: pageController),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Dispose para deshacernos del pageController y ahorrar memoria
  @override
  void dispose() {
    pageController?.dispose();
    super.dispose();
  }
}