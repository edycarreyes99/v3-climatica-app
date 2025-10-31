 
import 'package:flutter/material.dart';
import 'package:v3_climatica_app/presentation/main_screen.dart';
 

class SyncScreen extends StatefulWidget {
  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  @override
  void initState() {
    super.initState();
    _startSync();
  }

  Future<void> _startSync() async {
    try {
      // Obtener el provider desde GetIt

      // final syncProvider = GetIt.I<SyncProvider>();

      // await syncProvider.startSync();

      // Cargar las estaciones desde Room
    

      // Redirigir al MainScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => MainScreen()),
      );
    } catch (e) {
      print('Error durante la sincronización: $e');
      // Aquí podrías mostrar un diálogo de error si lo deseas
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('Data synchronization...'),
          ],
        ),
      ),
    );
  }
}
