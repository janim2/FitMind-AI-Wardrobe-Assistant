import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../painters/clothing_silhouette_painter.dart';

/// Full-screen camera with a category-specific silhouette guide overlay.
/// Returns a [File] via [Navigator.pop] when a photo is captured or selected
/// from the gallery.
class ClothingCameraScreen extends StatefulWidget {
  final String category;

  const ClothingCameraScreen({required this.category, super.key});

  @override
  State<ClothingCameraScreen> createState() => _ClothingCameraScreenState();
}

class _ClothingCameraScreenState extends State<ClothingCameraScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  int _cameraIndex = 0;
  bool _isInitialized = false;
  bool _isCapturing = false;

  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Lock to portrait while the camera screen is open
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _initCamera();
  }

  // ── Camera lifecycle ──────────────────────────────────────────────────────

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
    } catch (_) {
      _cameras = [];
    }

    if (_cameras.isEmpty) {
      if (mounted) _showError('No cameras found on this device.');
      return;
    }

    // Prefer the back camera
    final backIdx = _cameras.indexWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
    );
    _cameraIndex = backIdx >= 0 ? backIdx : 0;
    await _startCamera(_cameraIndex);
  }

  Future<void> _startCamera(int index) async {
    setState(() => _isInitialized = false);
    final prev = _controller;
    _controller = null;
    await prev?.dispose();

    final ctrl = CameraController(
      _cameras[index],
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    _controller = ctrl;

    try {
      await ctrl.initialize();
      if (mounted) setState(() => _isInitialized = true);
    } on CameraException catch (e) {
      if (mounted) _showError('Camera error: ${e.description}');
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2 || _isCapturing) return;
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _startCamera(_cameraIndex);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = _controller;
    if (c == null) return;
    if (state == AppLifecycleState.inactive) {
      c.dispose();
      if (mounted) setState(() => _isInitialized = false);
    } else if (state == AppLifecycleState.resumed) {
      _startCamera(_cameraIndex);
    }
  }

  // ── Capture ───────────────────────────────────────────────────────────────

  Future<void> _capture() async {
    final ctrl = _controller;
    if (ctrl == null || !_isInitialized || _isCapturing) return;

    setState(() => _isCapturing = true);
    try {
      final xFile = await ctrl.takePicture();
      if (mounted) Navigator.pop(context, File(xFile.path));
    } on CameraException catch (e) {
      if (mounted) {
        _showError('Capture failed: ${e.description}');
        setState(() => _isCapturing = false);
      }
    }
  }

  Future<void> _pickFromGallery() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null && mounted) Navigator.pop(context, File(picked.path));
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  // ── Dispose ───────────────────────────────────────────────────────────────

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseCtrl.dispose();
    _controller?.dispose();
    // Restore orientations on exit
    SystemChrome.setPreferredOrientations([]);
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Camera preview ──────────────────────────────────────────────
          if (_isInitialized && _controller != null)
            _CameraFill(controller: _controller!)
          else
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),

          // ── Silhouette overlay ──────────────────────────────────────────
          if (_isInitialized)
            AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, _) => CustomPaint(
                painter: ClothingSilhouettePainter(
                  category: widget.category,
                  pulseValue: _pulseAnim.value,
                ),
              ),
            ),

          // ── Top bar ─────────────────────────────────────────────────────
          _TopBar(category: widget.category),

          // ── Instruction hint ────────────────────────────────────────────
          _InstructionHint(category: widget.category),

          // ── Bottom controls ─────────────────────────────────────────────
          _BottomControls(
            hasMultipleCameras: _cameras.length > 1,
            isCapturing: _isCapturing,
            onCapture: _capture,
            onFlip: _flipCamera,
            onGallery: _pickFromGallery,
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

/// Renders the [CameraPreview] to fill the screen.
///
/// iOS camera textures break when placed inside unbounded layout widgets
/// (OverflowBox with infinity, unconstrained Transform.scale).
/// The fix: give the preview explicit, bounded pixel dimensions derived
/// from the screen size, then clip any overflow. The camera package's
/// internal rotation handles portrait display correctly.
class _CameraFill extends StatelessWidget {
  final CameraController controller;
  const _CameraFill({required this.controller});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenW = constraints.maxWidth;
        final screenH = constraints.maxHeight;

        // aspectRatio is the landscape sensor ratio (e.g. 4/3 = 1.333).
        // CameraPreview rotates this to portrait, so the effective portrait
        // aspect = 1 / landscapeRatio (e.g. 3/4 = 0.75).
        final camRatio = controller.value.aspectRatio;
        final portraitAspect = 1.0 / camRatio;

        // Compute dimensions that cover the full screen (BoxFit.cover logic).
        double previewW, previewH;
        if (portraitAspect > screenW / screenH) {
          // Preview is taller relative to width → fit width, let height overflow
          previewW = screenW;
          previewH = screenW / portraitAspect;
        } else {
          // Preview is wider relative to height → fit height, let width overflow
          previewH = screenH;
          previewW = screenH * portraitAspect;
        }

        // Scale up so the preview exactly covers the screen
        final scale = (previewH < screenH) ? screenH / previewH : screenW / previewW;
        final displayW = previewW * scale;
        final displayH = previewH * scale;

        return ClipRect(
          child: SizedBox(
            width: screenW,
            height: screenH,
            child: OverflowBox(
              maxWidth: displayW,
              maxHeight: displayH,
              child: SizedBox(
                width: displayW,
                height: displayH,
                child: CameraPreview(controller),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  final String category;
  const _TopBar({required this.category});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            _CircleButton(
              icon: Icons.arrow_back,
              onTap: () => Navigator.pop(context),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.checkroom_outlined,
                      color: Colors.white70, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    category,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstructionHint extends StatelessWidget {
  final String category;
  const _InstructionHint({required this.category});

  static String _text(String cat) => switch (cat) {
        'Shoes' =>
          'Lay shoe flat · Point camera directly down · Align within the outline',
        'Accessories' =>
          'Lay item flat · Point camera directly down · Align within the frame',
        'Trousers' || 'Shorts' =>
          'Lay flat · Point camera directly down · Waistband at the top',
        'Dresses' =>
          'Lay flat · Point camera directly down · Neckline toward the top',
        'Coats' || 'Jackets' =>
          'Lay flat · Point camera directly down · Shoulders at the top',
        _ =>
          'Lay flat · Point camera directly down · Align within the outline',
      };

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 178,
      left: 24,
      right: 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // "Point camera down" badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_downward,
                    color: Colors.white70, size: 13),
                const SizedBox(width: 5),
                Text(
                  'Point camera directly down',
                  style: TextStyle(
                    color: Colors.white.withAlpha(200),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Per-category guidance
          Text(
            _text(category),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withAlpha(170),
              fontSize: 12,
              height: 1.5,
              shadows: const [Shadow(blurRadius: 8, color: Colors.black)],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomControls extends StatelessWidget {
  final bool hasMultipleCameras;
  final bool isCapturing;
  final VoidCallback onCapture;
  final VoidCallback onFlip;
  final VoidCallback onGallery;

  const _BottomControls({
    required this.hasMultipleCameras,
    required this.isCapturing,
    required this.onCapture,
    required this.onFlip,
    required this.onGallery,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 28),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Gallery shortcut
              _CircleButton(
                icon: Icons.photo_library_outlined,
                onTap: onGallery,
                size: 52,
              ),

              // Shutter button
              GestureDetector(
                onTap: isCapturing ? null : onCapture,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  width: isCapturing ? 68 : 74,
                  height: isCapturing ? 68 : 74,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    margin: EdgeInsets.all(isCapturing ? 10 : 5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCapturing
                          ? Colors.white54
                          : Colors.white,
                    ),
                    child: isCapturing
                        ? const Padding(
                            padding: EdgeInsets.all(18),
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.black54),
                          )
                        : null,
                  ),
                ),
              ),

              // Flip camera
              _CircleButton(
                icon: Icons.flip_camera_ios_outlined,
                onTap: hasMultipleCameras ? onFlip : null,
                size: 52,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;

  const _CircleButton({required this.icon, this.onTap, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black45,
          border: Border.all(color: Colors.white24),
        ),
        child: Icon(
          icon,
          color: enabled ? Colors.white : Colors.white30,
          size: size * 0.46,
        ),
      ),
    );
  }
}
