// lib/screens/app_lock_screen.dart
// note: Biometric + 4-6 digit PIN lock gate with auto-lock timeout, persisted cooldown, and PIN setup flow.
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/app_lock_service.dart';
import '../l10n/app_localizations.dart';
import '../utils/service_localizations.dart';
import '../theme/app_theme.dart';
import '../utils/haptics.dart';
import '../widgets/fintech_components.dart';

class AppLockGate extends StatefulWidget {
  final Widget child;
  const AppLockGate({super.key, required this.child});

  /// Tracks whether the app lock overlay is currently blocking the UI.
  static final ValueNotifier<bool> lockNotifier = ValueNotifier<bool>(false);
  static bool get isLocked => lockNotifier.value;

  static final List<VoidCallback> _pendingUnlockActions = [];

  /// Executes [action] immediately if unlocked, otherwise queues it to run
  /// immediately after the user unlocks the app.
  static void runWhenUnlocked(VoidCallback action) {
    if (!isLocked) {
      action();
      return;
    }
    _pendingUnlockActions.add(action);
  }

  static void _flushPendingUnlockActions() {
    if (_pendingUnlockActions.isEmpty) return;
    final actions = List<VoidCallback>.from(_pendingUnlockActions);
    _pendingUnlockActions.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final action in actions) {
        action();
      }
    });
  }

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  bool _locked = false;
  bool _showPrivacyCurtain = false;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final app = context.read<AppProvider>();
    if (app.settings.appLockEnabled) {
      _locked = true;
    }
    AppLockGate.lockNotifier.value = _locked;
    AppLockService().setSecureFlag(
      app.settings.appLockEnabled && app.settings.privacyScreenEnabled,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _setLocked(bool value) {
    if (_locked == value && AppLockGate.lockNotifier.value == value) return;
    setState(() => _locked = value);
    AppLockGate.lockNotifier.value = value;
    if (!value) {
      AppLockGate._flushPendingUnlockActions();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final app = context.read<AppProvider>();
    if (!app.settings.appLockEnabled) {
      if (_showPrivacyCurtain) {
        setState(() => _showPrivacyCurtain = false);
      }
      if (_locked) _setLocked(false);
      return;
    }

    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      if (app.settings.privacyScreenEnabled && !_showPrivacyCurtain) {
        setState(() => _showPrivacyCurtain = true);
      }
      _pausedAt ??= DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      if (_showPrivacyCurtain) {
        setState(() => _showPrivacyCurtain = false);
      }
      final paused = _pausedAt;
      _pausedAt = null;
      if (paused != null && !_locked) {
        final elapsed = DateTime.now().difference(paused).inSeconds;
        if (elapsed < 0 || elapsed >= app.settings.appLockTimeoutSeconds) {
          _setLocked(true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = context.select<AppProvider, bool>(
      (a) => a.settings.appLockEnabled,
    );
    final privacy = context.select<AppProvider, bool>(
      (a) => a.settings.privacyScreenEnabled,
    );
    final effectivelyLocked = enabled && _locked;
    if (AppLockGate.lockNotifier.value != effectivelyLocked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        AppLockGate.lockNotifier.value = effectivelyLocked;
        if (!effectivelyLocked) {
          AppLockGate._flushPendingUnlockActions();
        }
      });
    }
    final showCurtain = enabled && privacy && _showPrivacyCurtain;
    final obscured = effectivelyLocked || showCurtain;

    final cs = Theme.of(context).colorScheme;
    final amoled = isAmoledSurface(cs);

    return Stack(
      children: [
        ExcludeFocus(
          excluding: obscured,
          child: ExcludeSemantics(
            excluding: obscured,
            child: widget.child,
          ),
        ),
        if (effectivelyLocked)
          Positioned.fill(
            child: _AppLockOverlay(
              onUnlocked: () {
                if (mounted) _setLocked(false);
              },
            ),
          ),
        if (showCurtain)
          Positioned.fill(
            child: ColoredBox(
              color: amoled ? Colors.black : cs.surface,
              child: Center(
                child: Icon(
                  Icons.lock_rounded,
                  size: 48,
                  color: cs.primary.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AppLockOverlay extends StatefulWidget {
  final VoidCallback onUnlocked;
  const _AppLockOverlay({required this.onUnlocked});

  @override
  State<_AppLockOverlay> createState() => _AppLockOverlayState();
}

class _AppLockOverlayState extends State<_AppLockOverlay> {
  final _lockService = AppLockService();
  String _pin = '';
  bool _canBio = false;
  bool _error = false;
  bool _verifying = false;
  int _failedAttempts = 0;
  int _lockoutSeconds = 0;
  Timer? _cooldownTimer;

  /// Localizations for this overlay; falls back to the service-level
  /// localizations if the overlay is ever mounted above `Localizations`.
  AppLocalizations get _l10n =>
      AppLocalizations.of(context) ?? ServiceLocalizations.current;

  @override
  void initState() {
    super.initState();
    _initStateAsync();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _initStateAsync() async {
    final attempts = await _lockService.getFailedAttempts();
    final remaining = await _lockService.getLockoutRemainingSeconds();
    if (!mounted) return;
    setState(() {
      _failedAttempts = attempts;
      _lockoutSeconds = remaining;
      _error = attempts > 0 && remaining > 0;
    });
    if (remaining > 0) {
      _startCooldownTimer();
    }
    await _initBio();
  }

  void _startCooldownTimer() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      final rem = await _lockService.getLockoutRemainingSeconds();
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (rem <= 0) {
        timer.cancel();
        setState(() {
          _lockoutSeconds = 0;
          _error = false;
        });
      } else {
        setState(() => _lockoutSeconds = rem);
      }
    });
  }

  Future<void> _initBio() async {
    final app = context.read<AppProvider>();
    if (!app.settings.biometricUnlockEnabled) return;
    final can = await _lockService.canUseBiometrics();
    if (!mounted) return;
    setState(() => _canBio = can);
    if (can && _lockoutSeconds <= 0) {
      _tryBiometric();
    }
  }

  Future<void> _tryBiometric() async {
    if (_verifying || _lockoutSeconds > 0) return;
    final l10n = _l10n;
    final ok = await _lockService.authenticateBiometric(
      title: l10n.appLock_unlockTitle,
      subtitle: l10n.appLock_biometricSubtitle,
      cancelLabel: l10n.appLock_usePin,
    );
    if (ok && mounted) {
      await _lockService.resetFailedAttempts();
      if (!mounted) return;
      AppHaptics.tap(context, HapticStrength.medium);
      widget.onUnlocked();
    }
  }

  void _onDigit(String d) {
    if (_verifying || _lockoutSeconds > 0 || _pin.length >= 6) return;
    AppHaptics.tap(context, HapticStrength.light);
    setState(() {
      _error = false;
      _pin += d;
    });
    if (_pin.length >= 4) {
      _autoCheckPin();
    }
  }

  Future<void> _autoCheckPin() async {
    if (_verifying || _lockoutSeconds > 0) return;
    final candidate = _pin;
    setState(() => _verifying = true);
    bool ok = false;
    try {
      ok = await _lockService.verifyPin(candidate);
    } finally {
      if (mounted) {
        setState(() => _verifying = false);
      }
    }
    if (!mounted || _pin != candidate) return;
    if (ok) {
      await _lockService.resetFailedAttempts();
      if (!mounted) return;
      AppHaptics.tap(context, HapticStrength.medium);
      widget.onUnlocked();
    } else if (candidate.length == 6) {
      await _recordFailure();
    }
  }

  Future<void> _submitPin() async {
    if (_verifying || _lockoutSeconds > 0 || _pin.length < 4) return;
    final candidate = _pin;
    setState(() => _verifying = true);
    bool ok = false;
    try {
      ok = await _lockService.verifyPin(candidate);
    } finally {
      if (mounted) {
        setState(() => _verifying = false);
      }
    }
    if (!mounted) return;
    if (ok) {
      await _lockService.resetFailedAttempts();
      if (!mounted) return;
      AppHaptics.tap(context, HapticStrength.medium);
      widget.onUnlocked();
    } else {
      await _recordFailure();
    }
  }

  Future<void> _recordFailure() async {
    final remaining = await _lockService.recordFailedAttempt();
    final attempts = await _lockService.getFailedAttempts();
    if (!mounted) return;
    AppHaptics.tap(context, HapticStrength.heavy);
    setState(() {
      _error = true;
      _failedAttempts = attempts;
      _lockoutSeconds = remaining;
      _pin = '';
    });
    if (remaining > 0) {
      _startCooldownTimer();
    }
  }

  void _onBackspace() {
    if (_verifying || _lockoutSeconds > 0 || _pin.isEmpty) return;
    AppHaptics.tap(context, HapticStrength.light);
    setState(() {
      _error = false;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final amoled = isAmoledSurface(cs);
    final danger = dangerColor(cs.brightness);
    final lockedOut = _lockoutSeconds > 0;
    final canSubmit = _pin.length >= 4 && !lockedOut && !_verifying;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: amoled ? Colors.black : cs.surface,
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.lock_rounded, size: 34, color: cs.primary),
              ),
              const SizedBox(height: 18),
              Text(
                _l10n.appLock_lockedTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  lockedOut
                      ? _l10n.appLock_tooManyAttempts(_lockoutSeconds)
                      : (_error
                          ? _l10n.appLock_incorrectPinAttempts(_failedAttempts)
                          : _l10n.appLock_enterPinToContinue),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: (lockedOut || _error)
                        ? danger
                        : cs.onSurface.withValues(alpha: 0.6),
                    fontWeight:
                        (lockedOut || _error) ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(6, (i) {
                  final filled = i < _pin.length;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: filled ? 15 : 13,
                    height: filled ? 15 : 13,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled
                          ? (_error ? danger : cs.primary)
                          : Colors.transparent,
                      border: Border.all(
                        color: (lockedOut || _error)
                            ? danger
                            : (filled
                                ? cs.primary
                                : cs.onSurface.withValues(alpha: 0.3)),
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
              if (_canBio) ...[
                const SizedBox(height: 20),
                TextButton.icon(
                  onPressed: (lockedOut || _verifying) ? null : _tryBiometric,
                  icon: const Icon(Icons.fingerprint_rounded, size: 20),
                  label: Text(_l10n.appLock_useBiometrics),
                ),
              ],
              const Spacer(flex: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: Column(
                  children: [
                    _pinRow(['1', '2', '3'], disabled: lockedOut || _verifying),
                    const SizedBox(height: 14),
                    _pinRow(['4', '5', '6'], disabled: lockedOut || _verifying),
                    const SizedBox(height: 14),
                    _pinRow(['7', '8', '9'], disabled: lockedOut || _verifying),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _actionKey(
                          icon: Icons.check_rounded,
                          semanticLabel: _l10n.appLock_submitPin,
                          onTap: canSubmit ? _submitPin : null,
                          color: canSubmit
                              ? cs.primary
                              : cs.onSurface.withValues(alpha: 0.25),
                        ),
                        _digitKey('0', disabled: lockedOut || _verifying),
                        _actionKey(
                          icon: Icons.backspace_outlined,
                          semanticLabel: _l10n.appLock_deleteLastDigit,
                          onTap: (lockedOut || _verifying || _pin.isEmpty)
                              ? null
                              : _onBackspace,
                          color: (lockedOut || _verifying || _pin.isEmpty)
                              ? cs.onSurface.withValues(alpha: 0.25)
                              : cs.onSurface,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pinRow(List<String> digits, {required bool disabled}) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: digits.map((d) => _digitKey(d, disabled: disabled)).toList(),
      );

  Widget _digitKey(String d, {required bool disabled}) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: !disabled,
      label: d,
      child: Material(
        color: cs.surfaceContainerHigh.withValues(
          alpha: isAmoledSurface(cs) ? 0.55 : 0.75,
        ),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: disabled ? null : () => _onDigit(d),
          child: SizedBox(
            width: 72,
            height: 72,
            child: Center(
              child: Text(
                d,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: disabled
                      ? cs.onSurface.withValues(alpha: 0.35)
                      : cs.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionKey({
    required IconData icon,
    required String semanticLabel,
    required VoidCallback? onTap,
    Color? color,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 72,
            height: 72,
            child: Center(
              child: Icon(icon, size: 28, color: color ?? cs.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}

/// Prompts user to create & confirm a 4–6 digit PIN.
Future<String?> showSetupPinDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context) ?? ServiceLocalizations.current;
  final ctrl1 = TextEditingController();
  final ctrl2 = TextEditingController();
  String? error;
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        return FintechDialog(
          title: l10n.appLock_setPinTitle,
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl1,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: l10n.appLock_newPinLabel,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl2,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: l10n.appLock_confirmPinLabel,
                  counterText: '',
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.settings_cancel),
            ),
            FilledButton(
              onPressed: () {
                final p1 = ctrl1.text.trim();
                final p2 = ctrl2.text.trim();
                if (!RegExp(r'^\d{4,6}$').hasMatch(p1)) {
                  setState(() => error = l10n.appLock_pinLengthError);
                  return;
                }
                if (p1 != p2) {
                  setState(() => error = l10n.appLock_pinMismatchError);
                  return;
                }
                Navigator.pop(ctx, p1);
              },
              child: Text(l10n.appLock_savePin),
            ),
          ],
        );
      },
    ),
  );
  ctrl1.dispose();
  ctrl2.dispose();
  return result;
}
