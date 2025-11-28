import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sleek_circular_slider/sleek_circular_slider.dart';
import 'package:spooky_bloc/blocs/player_bloc.dart';
import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/states/player_states.dart';

//Widget de CircularSlider
class CircularProgress extends StatelessWidget {
  final Color sliderColor;
  const CircularProgress({super.key, required this.sliderColor});

  //Constructor del Widget
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayState>(
      buildWhen: (prev, curr) {
        return curr is PlayingState &&
            prev is PlayingState &&
            prev.position != curr.position;
      },
      builder: (context, state) {
        if (state is! PlayingState) {
          return Center(
            child: SizedBox(
              height: 250,
              width: 250,
              child: SleekCircularSlider(
                min: 0.0,
                max: 1.0,
                initialValue: 0.0,
                //Modificamos la apariencia
                appearance: CircularSliderAppearance(
                  customColors: CustomSliderColors(
                    progressBarColor: Colors.white,
                    trackColor: Colors.grey.shade800,
                    shadowColor: Colors.grey,
                  ),
                  infoProperties: InfoProperties(
                    mainLabelStyle: TextStyle(fontSize: 20, color: Colors.white),
                    modifier: (double value) {
                      return "00:00";
                    },
                  ),
                ),
              ),
            ),
          );
        }

        //Establecemos variables para los valores de duración, posición, 
        //valor inicial y máximo del slider
        final double duration = state.duration.inSeconds.toDouble();
        final double position = state.position.inSeconds.toDouble();

        final double sliderMax = duration > 0 ? duration : 1.0;
        final double sliderValue = (position <= sliderMax) ? position : sliderMax;

        return Center(
          child: SizedBox(
            height: 250,
            width: 250,
            child: SleekCircularSlider(
              min: 0.0,
              max: sliderMax,
              initialValue: sliderValue,
              onChangeEnd: (newValue) {
                context.read<PlayerBloc>().add(
                      SeekEvent(position: Duration(seconds: newValue.toInt())),
                    );
              },
              appearance: CircularSliderAppearance(
                customColors: CustomSliderColors(
                  progressBarColor: Colors.white,
                  trackColor: Colors.grey.shade800,
                  shadowColor: Colors.grey,
                ),
                infoProperties: InfoProperties(
                  mainLabelStyle: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  modifier: (double value) {
                    //Mostramos los minutos y segundos
                    final mins = (value ~/ 60).toString().padLeft(2, "0");
                    final secs = (value % 60).toStringAsFixed(0).padLeft(2, "0");
                    return "$mins:$secs";
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}