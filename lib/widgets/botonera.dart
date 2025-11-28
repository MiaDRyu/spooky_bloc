import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spooky_bloc/events/player_events.dart';
import '../blocs/player_bloc.dart';
import '../states/player_states.dart';

class Botonera extends StatelessWidget {
  final PageController? pageController;
  const Botonera({Key? key, this.pageController}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayState>(
      builder: (context, state) {
        final bloc = context.read<PlayerBloc>();
        
        bool isPlaying = false;
        int currentIndex = 0;

        if (state is PlayingState) {
          isPlaying = state.isPlaying;
          currentIndex = state.currentIndex;
        }

        return Container(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Botón Previous
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                ),
                child: IconButton(
                  iconSize: 32,
                  //Botón de previos, con manejo de bloc
                  icon: Icon(Icons.skip_previous, color: Colors.white),
                  onPressed: () async {
                    final prevIndex = (state is PlayingState)
                        ? ((state.currentIndex - 1) < 0 
                            ? bloc.canciones.length - 1 
                            : state.currentIndex - 1)
                        : 0;
                    //Manejo del PageController
                    if (pageController != null && pageController!.hasClients) {
                      // Primero animamos el PageController
                      await pageController!.animateToPage(
                        prevIndex,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                      // Después de completar la animación, disparamos el evento
                      bloc.add(PreviousEvent());
                    } else {
                      bloc.add(PreviousEvent());
                    }
                  },
                ),
              ),
              
              SizedBox(width: 20),
              
              // Botón Play/Pause
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Color.fromARGB(255, 218, 28, 209),
                      Color.fromARGB(255, 180, 20, 170),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromARGB(255, 218, 28, 209),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: IconButton(
                  iconSize: 40,
                  icon: Icon(
                    //Cambiamos ícono según si reproduce o no
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    bloc.add(PlayingPauseEvent());
                  },
                ),
              ),
              
              SizedBox(width: 20),
              
              // Botón Next
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                ),
                child: IconButton(
                  iconSize: 32,
                  icon: Icon(Icons.skip_next, color: Colors.white),
                  onPressed: () {
                    //Manejamos con Bloc
                    final nextIndex = (state is PlayingState)
                        ? (state.currentIndex + 1) % bloc.canciones.length
                        : 0;
                    
                    if (pageController != null && pageController!.hasClients) {
                      pageController!.animateToPage(
                        nextIndex,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                    }
                    
                    bloc.add(NextEvent());
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}