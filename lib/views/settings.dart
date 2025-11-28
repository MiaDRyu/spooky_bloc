import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spooky_bloc/blocs/player_bloc.dart';
import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/states/player_states.dart';

//Widget de Settings que se muestra cuando se pulsa el botón en la AppBar
class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  //Como modificaremos el volumen y pitch agregamos variables temporales que
  //Me permitan almacenar estos datos para cambiarlos luego
  double? _tempVolume;
  double? _tempPitch;

  //Constructor del Widget
  @override
  Widget build(BuildContext context) {
    //Contenedor Principal
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(100),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      //Uso de BlocBuilder para actualizar los estados del volumen y pitch
      child: BlocBuilder<PlayerBloc, PlayState>(
        builder: (context, state) {
          //Volumen y Pitch por defecto
          double volume = 1.0;
          double pitch = 1.0;
          
          if (state is PlayingState) {
            volume = state.volume;
            pitch = state.pitch;
          }
          //Volumen y pitch nuevos, si el volumen o pitch temporal son nulos
          //usamos el volumen y pitch por defecto es decir 1.0
          final displayVolume = _tempVolume ?? volume;
          final displayPitch = _tempPitch ?? pitch;

          //Columna (Contenedor)
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                "Configuración de Audio",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: "DMSerif",
                ),
              ),
              SizedBox(height: 30),

              // Control del pitch
              Row(
                children: [
                  Icon(Icons.speed, color: Colors.white70, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Velocidad de Reproducción",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    //Usamos un Slider para controlar el Pitch
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: Color.fromARGB(255, 218, 28, 209),
                        inactiveTrackColor: Colors.grey.shade700,
                        thumbColor: Color.fromARGB(255, 218, 28, 209),
                        overlayColor: Color.fromARGB(255, 218, 28, 209).withAlpha(80),
                        trackHeight: 4.0,
                        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8.0),
                      ),
                      //Establecemos el valor mínimo como 0.5 y máximo de 2.0
                      child: Slider(
                        min: 0.5,
                        max: 2.0,
                        //El clamp nos sirve para mantener el pitch entre esos valores
                        value: displayPitch.clamp(0.5, 2.0),
                        //Método onChanged que recibe el valor y luego establece 
                        //El estado del pitch temporal como el pitch que le estamos dando
                        onChanged: (v) {
                          setState(() {
                            _tempPitch = v;
                          });
                        },
                        //Cuando termina de cambiarlo ahora sí disparamos el evento
                        //el contexto lee a playerBloc y agrega el evento
                        onChangeEnd: (v) {
                          context.read<PlayerBloc>().add(SetPitchEvent(pitch: v));
                          //Reiniciamos la variable de pitchTemporal
                          setState(() {
                            _tempPitch = null;
                          });
                        },
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Container(
                    width: 50,
                    alignment: Alignment.centerRight,
                    //Mostramos el Pitch
                    child: Text(
                      //To String as fixed sirve para mostrar números decimales
                      //forzosamente, en este caso mostramos siempre dos ceros
                      //después del punto
                      "${displayPitch.toStringAsFixed(2)}x",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30),
              Row(
                children: [
                  Icon(Icons.volume_up, color: Colors.white70, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Volumen",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              //Control del volumen
              SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: Color.fromARGB(255, 218, 28, 209),
                        inactiveTrackColor: Colors.grey.shade700,
                        thumbColor: Color.fromARGB(255, 218, 28, 209),
                        overlayColor: Color.fromARGB(255, 218, 28, 209).withAlpha(80),
                        trackHeight: 4.0,
                        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8.0),
                      ),
                      child: Slider(
                        min: 0.0,
                        max: 1.0,
                        value: displayVolume.clamp(0.0, 1.0),
                        onChanged: (v) {
                          setState(() {
                            _tempVolume = v;
                          });
                        },
                        //Hacemos los mismos cambios que para el Pitch
                        onChangeEnd: (v) {
                          context.read<PlayerBloc>().add(SetVolumeEvent(volume: v));
                          setState(() {
                            _tempVolume = null;
                          });
                        },
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Container(
                    width: 50,
                    alignment: Alignment.centerRight,
                    child: Text(
                      "${(displayVolume * 100).round()}%",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20),

              // Info adicional
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(50),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.white54, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Ajusta la velocidad y el volumen de reproducción según tus preferencias",
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
            ],
          );
        },
      ),
    );
  }
}