import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/presence_record.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({Key? key}) : super(key: key);

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  bool _isTakingPicture = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    await [Permission.camera, Permission.location].request();

    final cameras = await availableCameras();
    final firstCamera = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cameras.first);

    _controller = CameraController(firstCamera, ResolutionPreset.high, enableAudio: false);
    _initializeControllerFuture = _controller?.initialize();

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    if (_controller == null || !_controller!.value.isInitialized || _isTakingPicture) return;

    setState(() => _isTakingPicture = true);

    try {
      final image = await _controller!.takePicture();

      String locationString = "Não disponível";

      final permissionStatus = await Permission.location.status;
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!permissionStatus.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Permissão de localização negada.')));
        }
      } else if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('GPS/Localização está desligado.')));
        }
      } else {
        try {
          final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high, timeLimit: const Duration(seconds: 15));
          
          // Converte coordenadas em endereço
          try {
            List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
            Placemark place = placemarks[0];
            locationString = "${place.street}, ${place.subThoroughfare} - ${place.subLocality}";
          } catch (e) {
            // Se a conversão falhar, usa as coordenadas
            locationString = "${position.latitude}, ${position.longitude}";
          }

        } catch (e) {
          debugPrint("Não foi possível obter a localização: $e");
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro ao obter localização. Tente novamente.')));
          }
        }
      }

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUser = authProvider.currentUser;

      if (currentUser == null) throw Exception("Usuário não está logado!");

      final record = PresenceRecord(
        id: const Uuid().v4(),
        userId: currentUser.email,
        userType: currentUser.userType,
        turma: currentUser.turma,
        timestamp: DateTime.now(),
        photoPath: image.path,
        location: locationString,
      );

      await Provider.of<DataProvider>(context, listen: false).addPresence(record);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Presença marcada com sucesso!')));
        Navigator.of(context).pop();
      }

    } catch (e) {
      debugPrint("Erro ao tirar foto: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao marcar presença: $e')));
      }
    } finally {
      if (mounted) setState(() => _isTakingPicture = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Marcar Presença')),
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done && _controller != null) {
            return Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(_controller!),
                if (_isTakingPicture)
                  Container(
                    color: Colors.black.withOpacity(0.5),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.large(
        onPressed: _isTakingPicture ? null : _takePhoto,
        backgroundColor: Colors.white,
        child: Icon(Icons.camera_alt, color: Theme.of(context).primaryColor, size: 40),
      ),
    );
  }
}
