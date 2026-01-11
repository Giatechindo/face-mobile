import 'dart:async';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/providers/auth_provider.dart';

/// Camera screen for face capture - used for both registration and verification
class FaceCaptureScreen extends ConsumerStatefulWidget {
  final String mode; // 'register', 'verify', 'clock-in', 'clock-out'
  final String? employeeId; // Required for registration

  const FaceCaptureScreen({
    super.key,
    required this.mode,
    this.employeeId,
  });

  @override
  ConsumerState<FaceCaptureScreen> createState() => _FaceCaptureScreenState();
}

class _FaceCaptureScreenState extends ConsumerState<FaceCaptureScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isProcessing = false;
  String _statusMessage = 'Initializing camera...';
  String? _resultMessage;
  bool _isSuccess = false;
  
  // Face detection state
  bool _faceDetected = false;
  int _countdown = 0;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        setState(() {
          _statusMessage = 'No camera found';
        });
        return;
      }

      // Use front camera for face capture
      final frontCamera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras!.first,
      );

      _controller = CameraController(
        frontCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _statusMessage = _getInstructionText();
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Camera error: $e';
      });
    }
  }

  String _getInstructionText() {
    switch (widget.mode) {
      case 'register':
        return 'Position your face in the circle\nand tap capture';
      case 'verify':
        return 'Look at the camera for verification';
      case 'clock-in':
        return 'Please SMILE at the camera to clock in! 😊';
      case 'clock-out':
        return 'Look at the camera to clock out';
      default:
        return 'Position your face in the frame';
    }
  }

  String _getModeTitle() {
    switch (widget.mode) {
      case 'register':
        return 'Register Face';
      case 'verify':
        return 'Verify Face';
      case 'clock-in':
        return 'Clock In';
      case 'clock-out':
        return 'Clock Out';
      default:
        return 'Face Capture';
    }
  }

  Future<void> _captureAndProcess() async {
    if (_controller == null || _isProcessing) return;

    setState(() {
      _isProcessing = true;
      _statusMessage = 'Processing...';
    });

    try {
      // Capture image
      final XFile imageFile = await _controller!.takePicture();
      final Uint8List imageBytes = await imageFile.readAsBytes();

      // Process based on mode
      switch (widget.mode) {
        case 'register':
          await _registerFace(imageBytes);
          break;
        case 'verify':
          await _verifyFace(imageBytes);
          break;
        case 'clock-in':
          await _clockIn(imageBytes);
          break;
        case 'clock-out':
          await _clockOut(imageBytes);
          break;
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error: $e';
        _isProcessing = false;
      });
    }
  }

  Future<void> _registerFace(Uint8List imageBytes) async {
    if (widget.employeeId == null) {
      setState(() {
        _statusMessage = 'Employee ID is required';
        _isProcessing = false;
      });
      return;
    }

    final result = await faceLockApi.registerFace(
      employeeId: widget.employeeId!,
      imageBytes: imageBytes,
    );

    setState(() {
      _isProcessing = false;
      _isSuccess = result.success;
      _resultMessage = result.message;
      _statusMessage = result.success 
          ? '✓ Face registered successfully!' 
          : '✗ ${result.message}';
    });

    if (result.success) {
      // Wait a moment then go back
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        context.pop(true); // Return success
      }
    }
  }

  Future<void> _verifyFace(Uint8List imageBytes) async {
    final result = await faceLockApi.verifyFace(
      imageBytes: imageBytes,
      employeeId: widget.employeeId,
    );

    setState(() {
      _isProcessing = false;
      _isSuccess = result.verified;
      _resultMessage = result.message;
      
      if (result.verified) {
        _statusMessage = '✓ Face verified!\n${result.employeeName}\nConfidence: ${(result.confidence * 100).toStringAsFixed(1)}%';
      } else {
        _statusMessage = '✗ ${result.message}';
      }
    });

    // If verification successful, set auth state and navigate to home
    if (result.verified && result.employeeId != null && result.employeeName != null) {
      ref.read(authProvider.notifier).setEmployeeFromClockIn(
        result.employeeId!,
        result.employeeName!,
      );
      
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        context.go('/home');
      }
    }
  }

  Future<void> _clockIn(Uint8List imageBytes) async {
    // Try to get location (non-blocking, optional)
    final position = await locationService.getCurrentPosition();
    
    final result = await faceLockApi.clockIn(
      imageBytes: imageBytes,
      requireSmile: true, // Enable active liveness check
      latitude: position?.latitude,
      longitude: position?.longitude,
    );

    setState(() {
      _isProcessing = false;
      _isSuccess = result.success;
      _resultMessage = result.message;
      
      if (result.success) {
        _statusMessage = '✓ Clock-in successful!\n${result.employeeName}\n${result.clockInTime?.toString().substring(11, 16) ?? ''}';
        if (result.isLate) {
          _statusMessage += '\n(Late)';
        }
        if (position != null) {
          _statusMessage += '\n📍 Location recorded';
        }
      } else {
        _statusMessage = '✗ ${result.message}';
      }
    });

    if (result.success && result.employeeId != null && result.employeeName != null) {
      // Set auth state with employee info
      ref.read(authProvider.notifier).setEmployeeFromClockIn(
        result.employeeId!,
        result.employeeName!,
      );
      
      // Update check-in time and persist
      ref.read(checkInTimeProvider.notifier).state = result.clockInTime;
      await persistCheckInTime(result.clockInTime);
      
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        context.go('/home');
      }
    }
  }

  Future<void> _clockOut(Uint8List imageBytes) async {
    // Try to get location (non-blocking, optional)
    final position = await locationService.getCurrentPosition();
    
    final result = await faceLockApi.clockOut(
      imageBytes: imageBytes,
      latitude: position?.latitude,
      longitude: position?.longitude,
    );

    setState(() {
      _isProcessing = false;
      _isSuccess = result.success;
      _resultMessage = result.message;
      
      if (result.success) {
        _statusMessage = '✓ Clock-out successful!\n${result.employeeName}\n${result.clockOutTime?.toString().substring(11, 16) ?? ''}';
        if (position != null) {
          _statusMessage += '\n📍 Location recorded';
        }
      } else {
        _statusMessage = '✗ ${result.message}';
      }
    });

    if (result.success) {
      // Update check-out time and reset check-in time
      ref.read(checkOutTimeProvider.notifier).state = result.clockOutTime ?? DateTime.now();
      ref.read(checkInTimeProvider.notifier).state = null; // Reset for next day
      
      // Persist to storage
      await persistCheckOutTime(result.clockOutTime);
      
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        context.go('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _getModeTitle(),
          style: const TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Camera preview
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Camera preview
                  if (_isInitialized && _controller != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: AspectRatio(
                        aspectRatio: 3 / 4,
                        child: CameraPreview(_controller!),
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF6366F1),
                        ),
                      ),
                    ),

                  // Face overlay guide
                  if (_isInitialized)
                    CustomPaint(
                      size: const Size(280, 350),
                      painter: FaceOverlayPainter(
                        isProcessing: _isProcessing,
                        isSuccess: _isSuccess && _resultMessage != null,
                        isFailed: !_isSuccess && _resultMessage != null,
                      ),
                    ),

                  // Processing overlay
                  if (_isProcessing)
                    Container(
                      color: Colors.black54,
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: Color(0xFF6366F1),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Processing...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Status and controls
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Status message
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: _resultMessage != null
                          ? (_isSuccess
                              ? const Color(0xFF10B981).withOpacity(0.1)
                              : const Color(0xFFEF4444).withOpacity(0.1))
                          : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _resultMessage != null
                            ? (_isSuccess
                                ? const Color(0xFF10B981).withOpacity(0.3)
                                : const Color(0xFFEF4444).withOpacity(0.3))
                            : Colors.white.withOpacity(0.1),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _resultMessage != null
                              ? (_isSuccess
                                  ? Icons.check_circle
                                  : Icons.error)
                              : Icons.info_outline,
                          color: _resultMessage != null
                              ? (_isSuccess
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444))
                              : Colors.white70,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _statusMessage,
                            style: TextStyle(
                              color: _resultMessage != null
                                  ? (_isSuccess
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFEF4444))
                                  : Colors.white70,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Capture button
                  if (!_isProcessing && _resultMessage == null)
                    GestureDetector(
                      onTap: _isInitialized ? _captureAndProcess : null,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: _isInitialized
                                ? [
                                    const Color(0xFF6366F1),
                                    const Color(0xFF8B5CF6),
                                  ]
                                : [Colors.grey, Colors.grey.shade700],
                          ),
                          boxShadow: _isInitialized
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF6366F1).withOpacity(0.4),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ),

                  // Retry button
                  if (_resultMessage != null && !_isSuccess)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _resultMessage = null;
                              _statusMessage = _getInstructionText();
                            });
                          },
                          icon: const Icon(Icons.refresh, color: Colors.white70),
                          label: const Text(
                            'Try Again',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      ],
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

/// Custom painter for face overlay guide
class FaceOverlayPainter extends CustomPainter {
  final bool isProcessing;
  final bool isSuccess;
  final bool isFailed;

  FaceOverlayPainter({
    this.isProcessing = false,
    this.isSuccess = false,
    this.isFailed = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    if (isSuccess) {
      paint.color = const Color(0xFF10B981);
    } else if (isFailed) {
      paint.color = const Color(0xFFEF4444);
    } else if (isProcessing) {
      paint.color = const Color(0xFFF59E0B);
    } else {
      paint.color = const Color(0xFF6366F1);
    }

    // Draw oval face guide
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width * 0.85,
      height: size.height * 0.9,
    );
    
    canvas.drawOval(rect, paint);

    // Draw corner accents
    final accentPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = paint.color;

    const cornerLength = 30.0;
    
    // Top left
    canvas.drawLine(
      Offset(rect.left + cornerLength, rect.top),
      Offset(rect.left, rect.top),
      accentPaint,
    );
    
    // Top right
    canvas.drawLine(
      Offset(rect.right - cornerLength, rect.top),
      Offset(rect.right, rect.top),
      accentPaint,
    );
    
    // Bottom left
    canvas.drawLine(
      Offset(rect.left + cornerLength, rect.bottom),
      Offset(rect.left, rect.bottom),
      accentPaint,
    );
    
    // Bottom right
    canvas.drawLine(
      Offset(rect.right - cornerLength, rect.bottom),
      Offset(rect.right, rect.bottom),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant FaceOverlayPainter oldDelegate) {
    return isProcessing != oldDelegate.isProcessing ||
        isSuccess != oldDelegate.isSuccess ||
        isFailed != oldDelegate.isFailed;
  }
}
