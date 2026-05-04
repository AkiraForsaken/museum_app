import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/floating_scaffold.dart';
import '../../data/mock_museum_data.dart';
import '../quest/widgets/mission_guide_card.dart';
import 'widgets/manual_entry_sheet.dart';
import 'widgets/scan_overlay.dart';

bool get _isMobileLike =>
    kIsWeb ||
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.android;

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _flashEnabled = false;
  bool _handlingScan = false;

  static final RegExp _roomPattern = RegExp(r'^room:(.+)$');
  static final RegExp _artifactPattern = RegExp(r'^artifact:(.+)$');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FloatingScaffold(
      activeTab: NavTab.scan,
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildCameraLayer(),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.35),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.55),
                  ],
                  stops: const [0, 0.4, 1],
                ),
              ),
            ),
          ),
          const ScanOverlay(),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _OverlayButton(
                          icon: Icons.arrow_back_rounded,
                          onTap: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/home');
                            }
                          },
                        ),
                        const Spacer(),
                        _OverlayButton(
                          icon: _flashEnabled
                              ? Icons.flash_on_rounded
                              : Icons.flash_off_rounded,
                          onTap: _toggleFlash,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const MissionGuideCard(
                      variant: MissionGuideVariant.dark,
                      showAbandon: true,
                      compact: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: _isMobileLike ? 128 : 160,
            child: OutlinedButton(
              onPressed: _openManualEntry,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.7)),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                backgroundColor: Colors.black.withValues(alpha: 0.2),
              ),
              child: Text(
                'Manual code entry',
                style: AppText.button.copyWith(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (!_isMobileLike)
            Positioned(
              left: 16,
              right: 16,
              bottom: 146,
              child: Row(
                children: [
                  Expanded(
                    child: _DevButton(
                      label: 'Simulate UNIV',
                      onTap: () => _handleRawPayload('room:UNIV'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DevButton(
                      label: 'Simulate COMP',
                      onTap: () => _handleRawPayload('artifact:COMP'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCameraLayer() {
    if (!_isMobileLike && !kIsWeb) {
      return Container(
        color: const Color(0xFF111827),
        alignment: Alignment.center,
        child: const Icon(
          Icons.qr_code_scanner_rounded,
          size: 88,
          color: Colors.white30,
        ),
      );
    }

    return MobileScanner(
      controller: _controller,
      onDetect: (capture) {
        if (_handlingScan) return;
        final raw = capture.barcodes.isEmpty
            ? null
            : capture.barcodes.first.rawValue;
        if (raw == null || raw.isEmpty) return;
        _handleRawPayload(raw);
      },
    );
  }

  Future<void> _toggleFlash() async {
    await _controller.toggleTorch();
    if (!mounted) return;
    setState(() => _flashEnabled = !_flashEnabled);
  }

  void _openManualEntry() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => ManualEntrySheet(onSubmit: _handleRawPayload),
    );
  }

  void _handleRawPayload(String raw) {
    if (_handlingScan) return;
    _handlingScan = true;

    final roomMatch = _roomPattern.firstMatch(raw);
    final artifactMatch = _artifactPattern.firstMatch(raw);

    if (roomMatch != null) {
      final code = roomMatch.group(1)?.trim().toUpperCase();
      final roomId = code == null
          ? null
          : (MockMuseumData.roomCodeMap[code] ?? code);
      if (roomId != null && roomId.isNotEmpty) {
        context.push('/scan/room/$roomId');
        _resetHandling();
        return;
      }
    }

    if (artifactMatch != null) {
      final code = artifactMatch.group(1)?.trim().toUpperCase();
      final artifactId = code == null
          ? null
          : (MockMuseumData.artifactCodeMap[code] ?? code);
      if (artifactId != null && artifactId.isNotEmpty) {
        context.push('/scan/artifact/$artifactId');
        _resetHandling();
        return;
      }
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Invalid code')));
    _resetHandling();
  }

  Future<void> _resetHandling() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _handlingScan = false;
  }
}

class _OverlayButton extends StatelessWidget {
  const _OverlayButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.75),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: AppColors.ink, size: 20),
        ),
      ),
    );
  }
}

class _DevButton extends StatelessWidget {
  const _DevButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.black.withValues(alpha: 0.55),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.button.copyWith(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

