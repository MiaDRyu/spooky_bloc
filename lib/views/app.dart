import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spooky_bloc/blocs/database_bloc.dart';
import 'package:spooky_bloc/database/database_helper.dart';
import 'package:spooky_bloc/views/home.dart';

// App principal
class App extends StatelessWidget {
  const App({Key? key}) : super(key: key);

  // Constructor del Widget
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Proveedor de DatabaseBloc a nivel global
        BlocProvider<DatabaseBloc>(
          create: (context) => DatabaseBloc(
            databaseHelper: DatabaseHelper(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "bloc",
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xff21176e),
          colorScheme: const ColorScheme.dark(
            primary: const Color(0xff1616ac),
            surface: const Color(0xff1e1e2c),
          ),
          // AppBar
          appBarTheme: AppBarTheme(
            backgroundColor: const Color(0xff21176e),
            elevation: 0,
            centerTitle: true,
          ),
          textTheme: const TextTheme(
            titleLarge: TextStyle(
              fontFamily: "DMSerif",
              fontSize: 24,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        home: const Home(),
      ),
    );
  }
}