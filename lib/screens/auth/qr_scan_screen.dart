import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/constants/app_colors.dart';
import '../../services/customer_portal_service.dart';
import '../installment/customer_ledger_screen.dart';

/// **Separate, customer-facing entry point** — NOT staff login.
///
/// A branch's customer scans (camera) or uploads (gallery) the QR code
/// printed on their invoice/receipt. That QR encodes a direct link to
/// their own ledger page (e.g.
/// `https://skp.sultan-electronics.com/customer/ledger/<token>`).
///
/// Once a valid link is found, it's saved on-device via
/// [CustomerPortalService] and the ledger opens straight away — the
/// customer never has to log in or scan again on that phone (see
/// [SplashScreen], which checks for a saved link before showing Login).
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

/// Where we are in the camera-permission flow. On a real device the OS
/// won't show the camera preview at all until CAMERA permission is
/// actually granted — without checking/requesting it explicitly, the
/// preview just stays black, which is exactly the symptom this screen
/// used to have on real devices (it worked in the emulator/debug builds
/// where the permission is often already granted from earlier testing).
enum _CameraPermState { checking, granted, denied, permanentlyDenied }

class _QrScanScreenState extends State<QrScanScreen> with WidgetsBindingObserver {
  final MobileScannerController _controller = MobileScannerController();
  bool _isProcessing = false;
  String? _errorMessage;
  _CameraPermState _cameraPermState = _CameraPermState.checking;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkCameraPermission();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // User might grant the permission from device Settings and come
    // back — re-check instead of leaving them stuck on the denied UI.
    if (state == AppLifecycleState.resumed &&
        _cameraPermState != _CameraPermState.granted) {
      _checkCameraPermission();
    }
  }

  Future<void> _checkCameraPermission() async {
    final status = await Permission.camera.status;
    if (!mounted) return;

    if (status.isGranted) {
      setState(() => _cameraPermState = _CameraPermState.granted);
      return;
    }

    // Not granted yet — ask for it (first time this will show the
    // system permission dialog; if it was denied before without
    // "don't ask again", this asks again).
    final requested = await Permission.camera.request();
    if (!mounted) return;

    setState(() {
      _cameraPermState = requested.isGranted
          ? _CameraPermState.granted
          : (requested.isPermanentlyDenied
              ? _CameraPermState.permanentlyDenied
              : _CameraPermState.denied);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleDetection(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final raw = barcodes.first.rawValue;
    if (raw == null || raw.trim().isEmpty) return;

    await _acceptLink(raw.trim());
  }

  Future<void> _pickFromGallery() async {
    // image_picker needs photo-library access on Android 13+ (READ_MEDIA_IMAGES)
    // and on iOS (NSPhotoLibraryUsageDescription). Ask explicitly instead of
    // silently failing if it's not granted yet.
    final photoStatus = await Permission.photos.request();
    if (!photoStatus.isGranted && !photoStatus.isLimited) {
      setState(() {
        _errorMessage = photoStatus.isPermanentlyDenied
            ? "Gallery access band hai. App Settings mein ja kar Photos permission on karein."
            : "Gallery access ki permission nahi mili.";
      });
      return;
    }

    final picker = ImagePicker();
    final XFile? picked;
    try {
      picked = await picker.pickImage(source: ImageSource.gallery);
    } catch (e) {
      setState(() => _errorMessage = "Gallery open nahi ho saki.");
      return;
    }
    if (picked == null) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final result = await _controller.analyzeImage(picked.path);
      final barcodes = result?.barcodes ?? const [];
      if (barcodes.isEmpty || barcodes.first.rawValue == null) {
        setState(() {
          _isProcessing = false;
          _errorMessage = "Is image mein koi QR code nahi mila.";
        });
        return;
      }
      await _acceptLink(barcodes.first.rawValue!.trim());
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _errorMessage = "QR read nahi ho saka. Dobara try karein.";
      });
    }
  }

  Future<void> _acceptLink(String link) async {
    if (!CustomerPortalService.isValidLedgerUrl(link)) {
      setState(() {
        _isProcessing = false;
        _errorMessage = "Ye QR ek valid ledger link nahi hai.";
      });
      return;
    }

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    await _controller.stop();
    await CustomerPortalService.saveLedgerLink(link);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerLedgerScreen(
          url: link,
          isPortalMode: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Scan Your Ledger QR",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.image_outlined),
            tooltip: "Upload from gallery",
            onPressed: _isProcessing ? null : _pickFromGallery,
          ),
          if (_cameraPermState == _CameraPermState.granted)
            ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, state, child) {
                return IconButton(
                  icon: Icon(
                    state.torchState == TorchState.on
                        ? Icons.flash_on_rounded
                        : Icons.flash_off_rounded,
                  ),
                  onPressed: () => _controller.toggleTorch(),
                );
              },
            ),
        ],
      ),
      body: _cameraPermState == _CameraPermState.granted
          ? _scannerBody()
          : _cameraPermissionBody(),
    );
  }

  /// Shown instead of a blank black screen when camera permission isn't
  /// granted yet, so the customer actually understands why nothing is
  /// showing and can fix it in one tap.
  Widget _cameraPermissionBody() {
    if (_cameraPermState == _CameraPermState.checking) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.gold),
      );
    }

    final isPermanent = _cameraPermState == _CameraPermState.permanentlyDenied;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.camera_alt_outlined, color: Colors.white54, size: 56),
            const SizedBox(height: 16),
            Text(
              isPermanent
                  ? "Camera permission band hai. QR scan karne ke liye App Settings mein ja kar Camera permission on karein."
                  : "QR scan karne ke liye camera access chahiye.",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.black,
              ),
              onPressed: isPermanent ? openAppSettings : _checkCameraPermission,
              child: Text(isPermanent ? "Open App Settings" : "Allow Camera"),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _isProcessing ? null : _pickFromGallery,
              child: const Text(
                "Ya gallery se QR image upload karein",
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scannerBody() {
    return Stack(
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _handleDetection,
        ),
        IgnorePointer(child: _scannerOverlay()),
        Positioned(
          left: 24,
          right: 24,
          bottom: 40,
          child: Column(
            children: [
              if (_errorMessage != null) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                "Apni invoice/receipt par diya gaya QR code camera k saamne "
                "rakhein, ya gallery se QR image upload karein.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 12),
              ),
            ],
          ),
        ),
        if (_isProcessing)
          Container(
            color: Colors.black.withOpacity(0.6),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.gold),
            ),
          ),
      ],
    );
  }

  Widget _scannerOverlay() {
    return Center(
      child: Container(
        width: 240,
        height: 240,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.gold, width: 3),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
