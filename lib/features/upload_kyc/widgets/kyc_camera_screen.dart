// import 'dart:io';

// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_camera_overlay/flutter_camera_overlay.dart';
// import 'package:flutter_camera_overlay/model.dart';

// class KycCameraScreen extends StatelessWidget {
//   final OverlayFormat overlayFormat;
//   final String label;
//   final String info;

//   const KycCameraScreen({
//     super.key,
//     required this.overlayFormat,
//     required this.label,
//     required this.info,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder<List<CameraDescription>>(
//         future: availableCameras(),
//         builder: (context, snapshot) {
//           if (snapshot.hasError) {
//             return Center(child: Text('Lỗi camera: ${snapshot.error}'));
//           }

//           if (snapshot.connectionState == ConnectionState.done) {
//             final cameras = snapshot.data;
//             if (cameras == null || cameras.isEmpty) {
//               return const Center(child: Text('Không tìm thấy camera'));
//             }

//             return CameraOverlay(
//               cameras.first,
//               CardOverlay.byFormat(overlayFormat),
//               (XFile file) => Navigator.pop(context, File(file.path)),
//               // info: info,
//               label: label,
//             );
//           }

//           return const Center(child: CircularProgressIndicator());
//         });
//   }
// }
