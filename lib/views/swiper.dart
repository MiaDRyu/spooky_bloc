import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/states/player_states.dart';

import '../blocs/player_bloc.dart';
import '../models/audio_item.dart';

//Constructor del widget para el Swiper con sus respectivos atributos
class Swiper extends StatefulWidget {
  final PageController pageController;
  final List<AudioItem> audioList;
  final PlayerBloc bloc;
  final Color color;

  const Swiper({
    Key? key,
    required this.pageController,
    required this.audioList,
    required this.color,
    required this.bloc,
  }) : super(key: key);

  @override
  _SwiperState createState() => _SwiperState();
}

class _SwiperState extends State<Swiper> {
  //Usamos variables para validar el scroll y permitir que funcione correctamente
  bool userIsScrolling = false;
  bool wasPlayingBeforeScroll = false;
  //Variable para el índice que se tenía por última vez
  int? lastKnownIndex;

  //InitState
  @override
  void initState() {
    super.initState();
    // Escuchar cambios en el pageController
    widget.pageController.addListener(_onPageChanged);
  }

  //Dispose para deshacerme del Listener y no gastar memoria
  @override
  void dispose() {
    widget.pageController.removeListener(_onPageChanged);
    super.dispose();
  }

  //Método OnPageChanged para manejar cuando se cambie la página
  void _onPageChanged() {
    if (!userIsScrolling) {
      final currentPage = widget.pageController.page?.round();
      if (currentPage != null && currentPage != lastKnownIndex) {
        lastKnownIndex = currentPage;
      }
    }
  }

  //Constructor del Widget
  @override
  Widget build(BuildContext context) {
    //Uso de BlocBuilder
    return BlocBuilder<PlayerBloc, PlayState>(
      builder: (context, state) {
        return Column(
          children: <Widget>[
            SizedBox(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * .3,
              //Notification Listener que me permite manejar cuando se empieza a
              //hacer Scroll y cuando termina
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  //Cuando empiece a hacer scroll...
                  if (notification is ScrollStartNotification) {
                    if (notification.dragDetails != null) {
                      //Le digo que está haciendo scrollin
                      setState(() {
                        userIsScrolling = true;
                        //Si se está reproduciendo entonces lo pauso para que me
                        //Permita mover el swiper
                        if (state is PlayingState) {
                          wasPlayingBeforeScroll = state.isPlaying;
                          if (state.isPlaying) {
                            widget.bloc.add(PlayingPauseEvent());
                          }
                        }
                      });
                    }
                    //Cuando termine de scrollear le digo que ya no se está moviendo
                  } else if (notification is ScrollEndNotification) {
                    setState(() {
                      userIsScrolling = false;
                    });

                    //Obtengo la página actual
                    final currentPage = (widget.pageController.page ?? 0).round();

                    //Obtengo el estado de Bloc
                    final blocState = widget.bloc.state;
                    //Si el estado es PlayingState cargo la canción actual
                    if (blocState is PlayingState && currentPage != blocState.currentIndex) {
                      widget.bloc.add(LoadingEvent(index: currentPage));
                    } else if (wasPlayingBeforeScroll && blocState is PlayingState && !blocState.isPlaying) {
                      // Reanudar reproducción si estaba reproduciéndose antes
                      Future.delayed(Duration(milliseconds: 100), () {
                        widget.bloc.add(PlayingEvent());
                      });
                    }
                  }
                  return false;
                },
                //PageView para mostrar las páginas
                child: PageView.builder(
                  controller: widget.pageController,
                  physics: const BouncingScrollPhysics(),
                  itemCount: widget.audioList.length,
                  itemBuilder: (context, index) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          widget.audioList[index].imagePath,
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 1),
            //SmoothPageIndicator para saber cuántas páginas hay
            SmoothPageIndicator(
              controller: widget.pageController,
              count: widget.audioList.length,
              axisDirection: Axis.horizontal,
              effect: SlideEffect(
                spacing: 8.0,
                radius: 4.0,
                dotWidth: 24.0,
                dotHeight: 16.0,
                paintStyle: PaintingStyle.stroke,
                strokeWidth: 1.5,
                dotColor: Colors.grey,
                activeDotColor: widget.color,
              ),
            ),
          ],
        );
      },
    );
  }
}