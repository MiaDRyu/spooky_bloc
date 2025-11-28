import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spooky_bloc/blocs/player_bloc.dart';
import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/states/player_states.dart';

//Widget de slider
class SeekBar extends StatefulWidget {
  final Color color;
  const SeekBar({super.key, required this.color});

  @override
  State<SeekBar> createState() => _SeekBarState();
}

//Variables para comprobar si se está moviendo y el valor del drag
class _SeekBarState extends State<SeekBar> {
  bool _isDragging = false;
  double _dragValue = 0.0; // in milliseconds

  //Minutos y segundos
  String _format(Duration dur) {
    final mins = dur.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = dur.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    //Usamos BlocBuilder
    return BlocBuilder<PlayerBloc, PlayState>(
      //Solo lo construimos al principio para que no parpadee al cambiar de canción
      buildWhen: (prev, curr) {
        return curr is PlayingState &&
            prev is PlayingState &&
            prev.position != curr.position;
      },
      builder: (context, state) {
        if (state is! PlayingState) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SliderTheme(
                  //Personalizamos el slider
                  data: SliderThemeData(
                    activeTrackColor: widget.color,
                    thumbColor: widget.color,
                    inactiveTrackColor: Colors.grey.shade700,
                    overlayColor: widget.color,
                    trackHeight: 3.0,
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6.0),
                  ),
                  child: Slider(
                    value: 0.0,
                    min: 0.0,
                    max: 1.0,
                    onChanged: (_) {},
                  ),
                ),
                //Añadimos un padding
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('00:00', style: TextStyle(fontSize: 12, color: Colors.white70)),
                      Text('00:00', style: TextStyle(fontSize: 12, color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        //Duración y posición en milisegundos
        final totalMs = state.duration.inMilliseconds;
        final positionMs = state.position.inMilliseconds;

        //Valor del slider en milisegundos según si se arrastra o no
        final double sliderValueMs = _isDragging ? _dragValue : positionMs.toDouble();

        //Valores máximos y mínimos para el slider en milisegundos
        final double maxMs = (totalMs > 0) ? totalMs.toDouble() : 1.0;
        final double valueForSlider = sliderValueMs.clamp(0.0, maxMs);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: widget.color,
                  thumbColor: widget.color,
                  inactiveTrackColor: Colors.grey.shade700,
                  overlayColor: widget.color,
                  trackHeight: 3.0,
                  thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6.0),
                ),
                //Manejo de los cambios con el state del Slider
                child: Slider(
                  value: valueForSlider,
                  min: 0.0,
                  max: maxMs,
                  onChangeStart: (value) {
                    setState(() {
                      _isDragging = true;
                      _dragValue = value;
                    });
                  },
                  onChanged: (value) {
                    setState(() {
                      _dragValue = value;
                    });
                  },
                  onChangeEnd: (value) {
                    setState(() {
                      _isDragging = false;
                      _dragValue = value;
                    });
                    context.read<PlayerBloc>().add(
                          SeekEvent(position: Duration(milliseconds: value.toInt())),
                        );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _format(Duration(milliseconds: valueForSlider.toInt())),
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                    Text(
                      _format(Duration(milliseconds: maxMs.toInt())),
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}