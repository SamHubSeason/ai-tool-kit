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
  FlutterSoundPlayer? _audioPlayer;
  bool _isRecording = false;
  bool _isPaused = false;
  String? _audioPath;
  Duration _duration = Duration.zero;
  Timer? _timer;
  bool _isInitialized = false;
  
  // Playback state
  bool _isPlaying = false;
  bool _isPlaybackPaused = false;
  Duration _playbackPosition = Duration.zero;
  Duration _playbackDuration = Duration.zero;
  StreamSubscription<PlaybackDisposition>? _playbackSubscription;

  @override
  void initState() {
    super.initState();
    _initializeRecorder();
  }

  Future<void> _initializeRecorder() async {
    try {
      _audioRecorder = FlutterSoundRecorder();
      await _audioRecorder!.openRecorder();
      
      _audioPlayer = FlutterSoundPlayer();
      await _audioPlayer!.openPlayer();
      
      // Enable progress updates for playback
      await _audioPlayer!.setSubscriptionDuration(const Duration(milliseconds: 100));
      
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
    _playbackSubscription?.cancel();
    _audioRecorder?.closeRecorder();
    _audioRecorder = null;
    _audioPlayer?.closePlayer();
    _audioPlayer = null;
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
    // Stop playback if playing
    if (_isPlaying) {
      await _stopPlayback();
    }
    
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
      _playbackPosition = Duration.zero;
      _playbackDuration = Duration.zero;
    });
  }

  Future<void> _startPlayback() async {
    if (_audioPath == null || _audioPlayer == null) return;
    
    try {
      // Cancel existing subscription if any
      await _playbackSubscription?.cancel();
      
      // Start listening to progress updates
      _playbackSubscription = _audioPlayer!.onProgress!.listen((PlaybackDisposition disposition) {
        if (mounted) {
          setState(() {
            _playbackPosition = disposition.position;
            if (disposition.duration != null) {
              _playbackDuration = disposition.duration!;
            }
          });
        }
      });
      
      await _audioPlayer!.startPlayer(
        fromURI: _audioPath,
        codec: Codec.aacADTS,
        whenFinished: () {
          if (mounted) {
            setState(() {
              _isPlaying = false;
              _isPlaybackPaused = false;
              _playbackPosition = Duration.zero;
            });
          }
        },
      );
      
      setState(() {
        _isPlaying = true;
        _isPlaybackPaused = false;
        _playbackPosition = Duration.zero;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij afspelen: $e'),
          ),
        );
      }
    }
  }

  Future<void> _pausePlayback() async {
    if (_audioPlayer == null) return;
    
    try {
      await _audioPlayer!.pausePlayer();
      setState(() {
        _isPlaybackPaused = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij pauzeren afspelen: $e'),
          ),
        );
      }
    }
  }

  Future<void> _resumePlayback() async {
    if (_audioPlayer == null) return;
    
    try {
      await _audioPlayer!.resumePlayer();
      setState(() {
        _isPlaybackPaused = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij hervatten afspelen: $e'),
          ),
        );
      }
    }
  }

  Future<void> _stopPlayback() async {
    if (_audioPlayer == null) return;
    
    try {
      await _playbackSubscription?.cancel();
      await _audioPlayer!.stopPlayer();
      setState(() {
        _isPlaying = false;
        _isPlaybackPaused = false;
        _playbackPosition = Duration.zero;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij stoppen afspelen: $e'),
          ),
        );
      }
    }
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
              
              // Playback section (only show when there's a recording and not currently recording)
              if (!_isRecording && _audioPath != null) ...[
                const Divider(),
                const SizedBox(height: 24),
                const Text(
                  'Terugluisteren',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Playback progress
                if (_playbackDuration.inMilliseconds > 0) ...[
                  Slider(
                    value: _playbackPosition.inMilliseconds.toDouble().clamp(
                      0.0,
                      _playbackDuration.inMilliseconds.toDouble(),
                    ),
                    min: 0.0,
                    max: _playbackDuration.inMilliseconds.toDouble(),
                    onChanged: (value) async {
                      if (_audioPlayer != null) {
                        await _audioPlayer!.seekToPlayer(Duration(milliseconds: value.toInt()));
                        setState(() {
                          _playbackPosition = Duration(milliseconds: value.toInt());
                        });
                      }
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDuration(_playbackPosition),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          _formatDuration(_playbackDuration),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                
                // Playback controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!_isPlaying)
                      IconButton(
                        onPressed: _startPlayback,
                        icon: const Icon(Icons.play_arrow),
                        iconSize: 48,
                        color: Colors.green,
                        tooltip: 'Afspelen',
                      )
                    else if (_isPlaybackPaused)
                      IconButton(
                        onPressed: _resumePlayback,
                        icon: const Icon(Icons.play_arrow),
                        iconSize: 48,
                        color: Colors.green,
                        tooltip: 'Hervatten',
                      )
                    else
                      IconButton(
                        onPressed: _pausePlayback,
                        icon: const Icon(Icons.pause),
                        iconSize: 48,
                        color: Colors.orange,
                        tooltip: 'Pauzeren',
                      ),
                    const SizedBox(width: 16),
                    if (_isPlaying)
                      IconButton(
                        onPressed: _stopPlayback,
                        icon: const Icon(Icons.stop),
                        iconSize: 48,
                        color: Colors.red,
                        tooltip: 'Stoppen',
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 24),
              ],
              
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
                                _stopPlayback();
                                _deleteRecording();
                                _startRecording();
                              },
                              icon: const Icon(Icons.refresh),
                              iconSize: 32,
                              tooltip: 'Nieuwe opname',
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              onPressed: () {
                                _stopPlayback();
                                _deleteRecording();
                              },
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
