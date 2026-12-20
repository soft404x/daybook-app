import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../app/theme/daybook.dart';
import '../../settings/data/preferences.dart';

class Dictation extends StatefulWidget {
  const Dictation({super.key});
  @override
  State<Dictation> createState() => _DictationState();
}

class _DictationState extends State<Dictation> with WidgetsBindingObserver {
  final speech = SpeechToText();
  bool failed = false, started = false, closed = false;
  String words = '';
  Timer? timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) start();
    });
  }

  void problem() {
    if (!mounted || closed || failed) return;
    timer?.cancel();
    setState(() => failed = true);
    unawaited(cancel());
  }

  Future<void> cancel() async {
    try {
      await speech.cancel();
    } catch (_) {
      /* Already stopped. */
    }
  }

  Future<void> start() async {
    final locale = context.strings.localeName == 'km' ? 'km-KH' : 'en-US';
    setState(() {
      failed = false;
      started = false;
    });
    try {
      if (await PreferencesCubit.device.invokeMethod<bool>(
            'offlineSpeech',
            locale,
          ) !=
          true) {
        problem();
        return;
      }
      if (!mounted || closed) return;
      final allowed = await speech.initialize(
        options: [SpeechToText.androidNoBluetooth, SpeechToText.iosNoBluetooth],
        onError: (_) => problem(),
        onStatus: (status) {
          if (mounted && !closed && started && !failed && status == 'done') {
            finish();
          }
        },
      );
      if (!mounted || closed) return;
      if (!allowed ||
          await PreferencesCubit.device.invokeMethod<bool>(
                'offlineSpeech',
                locale,
              ) !=
              true) {
        problem();
        return;
      }
      if (!mounted || closed || failed) return;
      started = true;
      timer = Timer(const Duration(seconds: 45), finish);
      await speech.listen(
        listenOptions: SpeechListenOptions(
          onDevice: true,
          localeId: locale,
          listenMode: ListenMode.dictation,
          cancelOnError: true,
        ),
        onResult: (result) {
          if (!mounted || closed || failed) return;
          setState(() => words = result.recognizedWords.trim());
          if (result.finalResult) finish();
        },
      );
    } catch (_) {
      problem();
    }
  }

  void finish() {
    if (!mounted || closed) return;
    if (words.isEmpty) {
      problem();
      return;
    }
    closed = true;
    Navigator.pop(context, words);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      problem();
    }
  }

  @override
  void dispose() {
    closed = true;
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DaybookTokens.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              failed ? s.voiceProblem : s.listening,
              style: context.type.titleMedium,
            ),
            if (words.isNotEmpty) Text(words),
            const SizedBox(height: DaybookTokens.edge),
            Wrap(
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(s.cancel),
                ),
                FilledButton(
                  onPressed: failed ? start : finish,
                  child: Text(failed ? s.retry : s.stopVoice),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
