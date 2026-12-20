import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/daybook.dart';
import '../../features/settings/data/preferences.dart';
import '../../shared/models/note.dart';
import '../../shared/widgets/controls.dart';
import '../../shared/widgets/journal_ui.dart';
import 'protection.dart';

enum PinMode { verify, setup, change }

Future<bool> authenticate(BuildContext context, {bool change = false}) async {
  final prefs = context.read<PreferencesCubit>();
  final mode = !prefs.protected
      ? PinMode.setup
      : change
      ? PinMode.change
      : PinMode.verify;
  return await Navigator.of(context, rootNavigator: true).push<bool>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (ctx) => PinPage(
            mode: mode,
            success: () => Navigator.pop(ctx, true),
            cancel: () => Navigator.pop(ctx, false),
          ),
        ),
      ) ??
      false;
}

class PinPage extends StatefulWidget {
  const PinPage({
    super.key,
    required this.mode,
    required this.success,
    this.cancel,
  });
  final PinMode mode;
  final VoidCallback success;
  final VoidCallback? cancel;
  @override
  State<PinPage> createState() => _PinPageState();
}

class _PinPageState extends State<PinPage> {
  late bool setup = widget.mode == PinMode.setup;
  String digits = '';
  String? first, error;
  bool busy = false, bioReady = false;

  @override
  void initState() {
    super.initState();
    _probeBiometrics();
  }

  // Only offer biometrics when the OS says the sensor works and is enrolled.
  // A broken or disabled Face ID camera reports no available biometrics.
  Future<void> _probeBiometrics() async {
    try {
      final auth = LocalAuthentication();
      final ready =
          await auth.isDeviceSupported() &&
          (await auth.getAvailableBiometrics()).isNotEmpty;
      if (mounted) setState(() => bioReady = ready);
    } catch (_) {
      if (mounted) setState(() => bioReady = false);
    }
  }

  Future<void> _verify({bool bio = false}) async {
    if (busy) return;
    final prefs = context.read<PreferencesCubit>();
    final s = context.strings;
    final input = digits;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (setup) {
        if (first == null) {
          first = input;
          return;
        }
        if (first != input) {
          first = null;
          error = s.mismatch;
          return;
        }
        await prefs.setPin(input);
      } else {
        final verified = bio
            ? await LocalAuthentication().authenticate(
                localizedReason: s.unlockReason,
                biometricOnly: true,
              )
            : await prefs.security.verify(input);
        if (!verified) {
          error = bio ? s.bioUnavailable : s.incorrect;
          return;
        }
        if (widget.mode == PinMode.change) {
          setup = true;
          return;
        }
      }
      if (mounted) widget.success();
    } on PinDelay {
      error = s.waitPin;
    } on LocalAuthException catch (e) {
      final dismissed =
          e.code == LocalAuthExceptionCode.userCanceled ||
          e.code == LocalAuthExceptionCode.systemCanceled;
      if (bio && !dismissed) {
        error = s.bioUnavailable;
        if (e.code == LocalAuthExceptionCode.noBiometricHardware ||
            e.code == LocalAuthExceptionCode.noBiometricsEnrolled ||
            e.code == LocalAuthExceptionCode.biometricLockout) {
          bioReady = false;
        }
      }
    } catch (_) {
      error = bio ? s.bioUnavailable : s.securityError;
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          digits = '';
        });
      }
    }
  }

  void tap(int code) {
    if (code == -1) {
      _verify(bio: true);
      return;
    }
    setState(() {
      error = null;
      if (code == -2) {
        if (digits.isNotEmpty) digits = digits.substring(0, digits.length - 1);
      } else {
        digits += '$code';
      }
    });
    if (digits.length == 4) _verify();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                children: [
                  if (widget.cancel != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: JournalAction(
                        'close',
                        s.cancel,
                        busy ? null : widget.cancel,
                      ),
                    )
                  else
                    const SizedBox(height: T.xl),
                  const Spacer(),
                  Container(
                    width: T.lockHero,
                    height: T.lockHero,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: T.papers[NoteColor.yellow]!.$1,
                      borderRadius: BorderRadius.circular(T.lg),
                    ),
                    child: const DaybookIcon('pinLock', color: T.black),
                  ),
                  const SizedBox(height: T.edge),
                  Text(
                    setup
                        ? (first == null ? s.createPin : s.confirmPin)
                        : s.welcomeBack,
                    textAlign: TextAlign.center,
                    style: context.type.titleLarge,
                  ),
                  Text(
                    setup ? s.fourDigits : s.unlockReason,
                    textAlign: TextAlign.center,
                    style: context.type.bodyMedium!.copyWith(
                      color: context.tokens.muted,
                    ),
                  ),
                  const SizedBox(height: T.lg),
                  Semantics(
                    liveRegion: true,
                    label: s.pinProgress(digits.length),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: T.edge,
                      children: [
                        for (int i = 0; i < 4; i++)
                          Container(
                            width: T.edge,
                            height: T.edge,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < digits.length
                                  ? context.tokens.ink
                                  : null,
                              border: Border.all(
                                width: T.stroke,
                                color: i < digits.length
                                    ? context.tokens.ink
                                    : context.tokens.muted,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: T.md),
                  if (error != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        error!,
                        textAlign: TextAlign.center,
                        style: context.type.bodySmall!.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  if (busy) const LinearProgressIndicator(),
                  const Spacer(flex: 3),
                  const SizedBox(height: T.edge),
                  ..._keypad(context),
                  const SizedBox(height: T.md),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _keypad(BuildContext context) {
    final s = context.strings;
    return [
      for (final row in [
        [1, 2, 3],
        [4, 5, 6],
        [7, 8, 9],
        [-1, 0, -2],
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: T.note),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: T.card,
            children: [for (final code in row) _key(context, code)],
          ),
        ),
      if (!setup && bioReady)
        TextButton(
          onPressed: busy ? null : () => _verify(bio: true),
          child: Text(s.biometrics),
        ),
    ];
  }

  Widget _key(BuildContext context, int code) {
    final s = context.strings;
    if (code < 0) {
      return SizedBox.square(
        dimension: T.keySize,
        child: code == -1 && (setup || !bioReady)
            ? null
            : JournalAction(
                code == -1 ? 'biometric' : 'erase',
                code == -1 ? s.biometrics : s.eraseDigit,
                busy ? null : () => tap(code),
              ),
      );
    }
    return SizedBox.square(
      dimension: T.keySize,
      child: Material(
        shape: const CircleBorder(),
        color: context.tokens.surface,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: busy ? null : () => tap(code),
          child: Center(
            child: Text('$code', style: context.type.headlineMedium),
          ),
        ),
      ),
    );
  }
}
