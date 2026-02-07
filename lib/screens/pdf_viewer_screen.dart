import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../providers/audio_player_provider.dart';
import '../services/tts_service.dart';

class PDFViewerScreen extends StatefulWidget {
  const PDFViewerScreen({super.key});

  @override
  State<PDFViewerScreen> createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends State<PDFViewerScreen> {
  final PdfViewerController _pdfViewerController = PdfViewerController();
  bool _isControlsExpanded = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AudioPlayerProvider>();
      if (provider.currentPage > 0) {
        _pdfViewerController.jumpToPage(provider.currentPage + 1);
      }
    });
  }

  @override
  void dispose() {
    _pdfViewerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioPlayerProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              provider.pdfName ?? 'PDF Viewer',
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.record_voice_over),
                onPressed: () => _showVoiceSelector(context, provider),
                tooltip: 'Change Voice',
              ),
              IconButton(
                icon: const Icon(Icons.bookmark_add),
                onPressed: () async {
                  await provider.saveBookmark();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Bookmarked page ${provider.currentPage + 1}'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                tooltip: 'Save Bookmark',
              ),
              IconButton(
                icon: Icon(_isControlsExpanded ? Icons.expand_less : Icons.expand_more),
                onPressed: () {
                  setState(() {
                    _isControlsExpanded = !_isControlsExpanded;
                  });
                },
                tooltip: _isControlsExpanded ? 'Hide Controls' : 'Show Controls',
              ),
            ],
          ),
          body: Column(
            children: [
              // PDF Viewer
              Expanded(
                child: provider.pdfPath != null
                    ? SfPdfViewer.file(
                        File(provider.pdfPath!),
                        controller: _pdfViewerController,
                        onPageChanged: (PdfPageChangedDetails details) {
                          provider.setCurrentPage(details.newPageNumber - 1);
                        },
                      )
                    : const Center(child: Text('No PDF loaded')),
              ),
              // Audio Controls Panel
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: _isControlsExpanded ? null : 0,
                child: _isControlsExpanded
                    ? _buildControlsPanel(context, provider)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          // Floating Play Button when controls are collapsed
          floatingActionButton: !_isControlsExpanded
              ? FloatingActionButton(
                  onPressed: () => provider.togglePlayPause(),
                  child: Icon(
                    provider.ttsState == TTSState.playing
                        ? Icons.pause
                        : Icons.play_arrow,
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _buildControlsPanel(BuildContext context, AudioPlayerProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Page Navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.skip_previous),
                  onPressed: provider.currentPage > 0
                      ? () {
                          provider.previousPage();
                          _pdfViewerController.jumpToPage(provider.currentPage + 1);
                        }
                      : null,
                  tooltip: 'Previous Page',
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Page ${provider.currentPage + 1} of ${provider.pageCount}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.skip_next),
                  onPressed: provider.currentPage < provider.pageCount - 1
                      ? () {
                          provider.nextPage();
                          _pdfViewerController.jumpToPage(provider.currentPage + 1);
                        }
                      : null,
                  tooltip: 'Next Page',
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Playback Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Stop Button
                IconButton.filled(
                  icon: const Icon(Icons.stop),
                  onPressed: provider.ttsState != TTSState.stopped
                      ? () => provider.stop()
                      : null,
                  tooltip: 'Stop',
                  style: IconButton.styleFrom(
                    backgroundColor: provider.ttsState != TTSState.stopped
                        ? Colors.red.shade100
                        : null,
                    foregroundColor: provider.ttsState != TTSState.stopped
                        ? Colors.red
                        : null,
                  ),
                ),
                const SizedBox(width: 16),
                // Play/Pause Button
                FloatingActionButton.large(
                  onPressed: () => provider.togglePlayPause(),
                  heroTag: 'playPause',
                  child: Icon(
                    provider.ttsState == TTSState.playing
                        ? Icons.pause
                        : Icons.play_arrow,
                    size: 36,
                  ),
                ),
                const SizedBox(width: 16),
                // Speed indicator
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.secondaryContainer,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _getSpeedLabel(provider.speechRate),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Speed Control
            Row(
              children: [
                const Icon(Icons.slow_motion_video, size: 20),
                Expanded(
                  child: Slider(
                    value: provider.speechRate,
                    min: 0.1,
                    max: 1.0,
                    divisions: 9,
                    label: _getSpeedLabel(provider.speechRate),
                    onChanged: (value) => provider.setSpeechRate(value),
                  ),
                ),
                const Icon(Icons.speed, size: 20),
              ],
            ),
            // Status indicator
            if (provider.ttsState == TTSState.playing)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Reading page ${provider.currentPage + 1}...',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w500,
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

  String _getSpeedLabel(double rate) {
    // Convert 0.1-1.0 range to user-friendly labels
    // 0.5 is normal speed in Android TTS
    if (rate <= 0.2) return '0.5x';
    if (rate <= 0.3) return '0.6x';
    if (rate <= 0.4) return '0.8x';
    if (rate <= 0.5) return '1.0x';
    if (rate <= 0.6) return '1.2x';
    if (rate <= 0.7) return '1.5x';
    if (rate <= 0.8) return '1.8x';
    if (rate <= 0.9) return '2.0x';
    return '2.5x';
  }

  void _showVoiceSelector(BuildContext context, AudioPlayerProvider provider) {
    final voices = provider.availableVoices;

    if (voices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No voices available')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Voice',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: voices.length,
                itemBuilder: (context, index) {
                  final voice = voices[index];
                  final name = voice['name'] ?? 'Unknown';
                  final locale = voice['locale'] ?? '';
                  final isSelected = provider.currentVoice?['name'] == name;

                  return ListTile(
                    leading: Icon(
                      isSelected ? Icons.check_circle : Icons.circle_outlined,
                      color: isSelected ? Theme.of(context).colorScheme.primary : null,
                    ),
                    title: Text(name),
                    subtitle: Text(locale),
                    selected: isSelected,
                    onTap: () {
                      provider.setVoice(voice);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
