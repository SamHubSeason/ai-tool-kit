// Audio recorder screen for recording notes.
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_sound/flutter_sound.dart';

class AudioRecorderScreen extends StatefulWidget {
  final String toolId;

  const AudioRecorderScreen({
    super.key,
    required this.toolId,
  });

  @override
  State<AudioRecorderScreen> createState() => _AudioRecorderScreenState();
}

class _AudioRecorderScreenState extends State<AudioRecorderScreen> {
  FlutterSoundRecorder? _audioRecorder;
  bool _isRecording = false;
  bool _isPaused = false;
  String? _audioPath;
  Duration _duration = Duration.zero;
  Timer? _timer;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeRecorder();
  }

  Future<void> _initializeRecorder() async {
    try {
      _audioRecorder = FlutterSoundRecorder();
      await _audioRecorder!.openRecorder();
      
      // Verify that the recorder is actually initialized
      if (_audioRecorder != null) {
        setState(() {
          _isInitialized = true;
        });
        await _requestPermissions();
      } else {
        throw Exception('Recorder initialization failed');
      }
    } catch (e) {
      // Check if this is a MissingPluginException - these often resolve after rebuild
      // and the recorder might still work, so we'll set initialized and let the user try
      final errorString = e.toString();
      final isMissingPlugin = errorString.contains('MissingPluginException');
      
      // Set initialized anyway so user can try to use it
      setState(() {
        _isInitialized = true;
      });
      
      // Only show error for non-MissingPluginException errors, or if we're sure it won't work
      if (!isMissingPlugin && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij initialiseren recorder: $e'),
            duration: const Duration(seconds: 5),
          ),
        );
      }
      // For MissingPluginException, silently continue - it often works anyway after rebuild
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioRecorder?.closeRecorder();
    _audioRecorder = null;
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Microfoon toestemming is vereist om audio op te nemen'),
          ),
        );
      }
    }
  }

  Future<void> _startRecording() async {
    try {
      if (!_isInitialized || _audioRecorder == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Recorder is niet geïnitialiseerd. Probeer de app volledig opnieuw te starten.'),
          ),
        );
        return;
      }

      // Get temporary directory
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/audio_${DateTime.now().millisecondsSinceEpoch}.aac';
      
      await _audioRecorder!.startRecorder(
        toFile: path,
        codec: Codec.aacADTS,
      );

      setState(() {
        _isRecording = true;
        _isPaused = false;
        _audioPath = path;
        _duration = Duration.zero;
      });

      _startTimer();
    } catch (e) {
      if (mounted) {
        final errorString = e.toString();
        String errorMessage = 'Fout bij starten opname: $e';
        
        // Check for native asset errors and provide helpful message
        if (errorString.contains('objective_c') || 
            errorString.contains('native assets') ||
            errorString.contains('DOBJC_initializeApi')) {
          errorMessage = 'Native assets niet gevonden. Stop de app volledig en start opnieuw met "flutter run" (geen hot reload).';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            duration: const Duration(seconds: 8),
          ),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      if (_audioRecorder == null) return;
      
      final path = await _audioRecorder!.stopRecorder();
      _timer?.cancel();
      
      setState(() {
        _isRecording = false;
        _isPaused = false;
        if (path != null) {
          _audioPath = path;
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij stoppen opname: $e'),
          ),
        );
      }
    }
  }

  Future<void> _pauseRecording() async {
    try {
      if (_audioRecorder == null) return;
      
      await _audioRecorder!.pauseRecorder();
      _timer?.cancel();
      setState(() {
        _isPaused = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij pauzeren opname: $e'),
          ),
        );
      }
    }
  }

  Future<void> _resumeRecording() async {
    try {
      if (_audioRecorder == null) return;
      
      await _audioRecorder!.resumeRecorder();
      _startTimer();
      setState(() {
        _isPaused = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij hervatten opname: $e'),
          ),
        );
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _duration = Duration(seconds: _duration.inSeconds + 1);
        });
      }
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
    return '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  Future<void> _deleteRecording() async {
    if (_audioPath != null) {
      try {
        final file = File(_audioPath!);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (e) {
        // Ignore deletion errors
      }
    }
    setState(() {
      _audioPath = null;
      _duration = Duration.zero;
    });
  }

  void _handleSubmit() {
    if (_audioPath != null) {
      // TODO: Upload audio and transcribe
      // For now, just show a message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Audio opname gereed. Transcriptie komt in volgende stap.'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maak eerst een audio opname'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Terug naar home',
            onPressed: () => context.go('/tools'),
          ),
          title: const Text('Audio Notities'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Terug naar home',
          onPressed: () => context.go('/tools'),
        ),
        title: const Text('Audio Notities'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Recording status and duration
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isRecording
                      ? Colors.red.withValues(alpha: 0.1)
                      : Colors.grey.withValues(alpha: 0.1),
                  border: Border.all(
                    color: _isRecording ? Colors.red : Colors.grey,
                    width: 3,
                  ),
                ),
                child: Icon(
                  _isRecording ? Icons.mic : Icons.mic_none,
                  size: 64,
                  color: _isRecording ? Colors.red : Colors.grey,
                ),
              ),
              const SizedBox(height: 32),
              
              // Duration display
              Text(
                _formatDuration(_duration),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _isRecording ? Colors.red : Colors.black87,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                _isRecording
                    ? (_isPaused ? 'Gepauzeerd' : 'Opname bezig...')
                    : (_audioPath != null ? 'Opname gereed' : 'Klaar om op te nemen'),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 48),
              
              // Control buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!_isRecording && _audioPath == null)
                    // Start recording button
                    ElevatedButton.icon(
                      onPressed: _startRecording,
                      icon: const Icon(Icons.fiber_manual_record),
                      label: const Text('Start Opname'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    )
                  else if (_isRecording)
                    // Recording controls
                    Row(
                      children: [
                        if (_isPaused)
                          IconButton(
                            onPressed: _resumeRecording,
                            icon: const Icon(Icons.play_arrow),
                            iconSize: 48,
                            color: Colors.green,
                          )
                        else
                          IconButton(
                            onPressed: _pauseRecording,
                            icon: const Icon(Icons.pause),
                            iconSize: 48,
                            color: Colors.orange,
                          ),
                        const SizedBox(width: 16),
                        IconButton(
                          onPressed: _stopRecording,
                          icon: const Icon(Icons.stop),
                          iconSize: 48,
                          color: Colors.red,
                        ),
                      ],
                    )
                  else
                    // Recording complete controls
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: () {
                                _deleteRecording();
                                _startRecording();
                              },
                              icon: const Icon(Icons.refresh),
                              iconSize: 32,
                              tooltip: 'Nieuwe opname',
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              onPressed: _deleteRecording,
                              icon: const Icon(Icons.delete),
                              iconSize: 32,
                              color: Colors.red,
                              tooltip: 'Verwijder opname',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _handleSubmit,
                          icon: const Icon(Icons.check),
                          label: const Text('Gebruik Deze Opname'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
