import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/app_state.dart';
import '../services/security_service.dart';
import '../widgets/luna_motion.dart';

class LunaLockScreen extends StatefulWidget {
  const LunaLockScreen({super.key, required this.state});
  final AppState state;

  @override
  State<LunaLockScreen> createState() => _LunaLockScreenState();
}

class _LunaLockScreenState extends State<LunaLockScreen> {
  String _entered = '';
  String? _error;
  bool _checkingBio = false;

  @override
  void initState() {
    super.initState();
    if (widget.state.profile.biometricEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
    }
  }

  Future<void> _tryBiometric() async {
    if (_checkingBio) return;
    setState(() => _checkingBio = true);
    final ok = await widget.state.security.authenticateBiometric();
    if (!mounted) return;
    setState(() => _checkingBio = false);
    if (ok) {
      widget.state.unlock();
    }
  }

  void _onDigit(String d) {
    if (_entered.length >= 4) return;
    HapticFeedback.selectionClick();
    setState(() {
      _entered += d;
      _error = null;
    });
    if (_entered.length == 4) {
      _verify();
    }
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    setState(() {
      _entered = _entered.substring(0, _entered.length - 1);
      _error = null;
    });
  }

  void _verify() {
    final p = widget.state.profile;
    if (!p.hasPin || p.pinSalt == null) {
      widget.state.unlock();
      return;
    }
    final valid = SecurityService.verifyPin(
      pin: _entered,
      salt: p.pinSalt!,
      expectedHash: p.pinHash!,
    );
    if (valid) {
      HapticFeedback.mediumImpact();
      widget.state.unlock();
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _entered = '';
        _error = 'Incorrect PIN. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.state.palette;
    final hasBio = widget.state.profile.biometricEnabled;
    final hasPin = widget.state.profile.hasPin;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: palette.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.lock_rounded, color: palette.primary, size: 32),
              ),
              const SizedBox(height: 18),
              Text(
                'Rosava is locked',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                hasPin
                    ? 'Enter your 4-digit PIN to continue'
                    : 'Use biometrics to unlock your private data',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              if (hasPin) ...[
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (i) {
                    final filled = i < _entered.length;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled ? palette.primary : Colors.transparent,
                        border: Border.all(
                          color: _error != null ? const Color(0xFFD94A5A) : palette.primary,
                          width: 2,
                        ),
                      ),
                    );
                  }),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFFD94A5A), fontSize: 13),
                  ),
                ],
                const SizedBox(height: 30),
                for (final row in const [
                  ['1', '2', '3'],
                  ['4', '5', '6'],
                  ['7', '8', '9'],
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: row
                          .map((d) => _PinKey(
                                label: d,
                                color: palette.surface,
                                textColor: palette.textPrimary,
                                borderColor: palette.border,
                                onTap: () => _onDigit(d),
                              ))
                          .toList(),
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SizedBox(
                      width: 72,
                      height: 72,
                      child: hasBio
                          ? IconButton(
                              onPressed: _tryBiometric,
                              icon: Icon(Icons.fingerprint_rounded, size: 34, color: palette.primary),
                            )
                          : null,
                    ),
                    _PinKey(
                      label: '0',
                      color: palette.surface,
                      textColor: palette.textPrimary,
                      borderColor: palette.border,
                      onTap: () => _onDigit('0'),
                    ),
                    SizedBox(
                      width: 72,
                      height: 72,
                      child: IconButton(
                        onPressed: _onBackspace,
                        icon: Icon(Icons.backspace_outlined, size: 24, color: palette.textSecondary),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 32),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  ),
                  onPressed: _tryBiometric,
                  icon: const Icon(Icons.fingerprint_rounded),
                  label: const Text('Unlock with Biometrics'),
                ),
              ],
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({
    required this.label,
    required this.color,
    required this.textColor,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final Color color;
  final Color textColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SquishTap(
      pressedScale: 0.88,
      selectionHaptic: true,
      onTap: onTap,
      child: Container(
        width: 74,
        height: 74,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
