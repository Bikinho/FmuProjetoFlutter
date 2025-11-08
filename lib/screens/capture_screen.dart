import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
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
    final firstCamera = cameras.firstWhere(
            (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first);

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

      Position? position;
      final permissionStatus = await Permission.location.status;
      if (permissionStatus.isGranted) {
        try {
          position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
        } catch (e) {
          debugPrint("Não foi possível obter a localização: $e");
        }
      }

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUser = authProvider.currentUser;

      if (currentUser == null) throw Exception("Usuário não está logado!");
      
      final record = PresenceRecord(
        id: const Uuid().v4(),
        userId: currentUser.email,
        userType: currentUser.userType,
        turma: currentUser.turma, // CAMPO ADICIONADO AQUI
        timestamp: DateTime.now(),
        photoPath: image.path,
        location: position != null ? "${position.latitude}, ${position.longitude}" : "Não disponível",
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
