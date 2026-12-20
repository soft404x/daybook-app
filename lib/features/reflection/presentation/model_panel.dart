import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/daybook.dart';
import '../../../core/security/locked_notes.dart';
import '../../../shared/widgets/journal_ui.dart';
import '../../settings/data/preferences.dart';
import '../data/model_manager.dart';

class ModelPanel extends StatelessWidget {
  const ModelPanel(this.manager, {super.key, this.welcome = false});
  final ModelManager manager;
  final bool welcome;
  @override
  Widget build(BuildContext context) => BlocBuilder<ModelManager, ModelState>(
    bloc: manager,
    builder: (context, state) {
      final s = context.strings;
      final progress = state.status == ModelStatus.downloading;
      final installed = manager.installed;
      final message = switch (state.status) {
        ModelStatus.installed => s.modelReady,
        ModelStatus.memory => s.needSpace,
        ModelStatus.wifi => s.needWifi,
        ModelStatus.permission => s.modelPermission,
        ModelStatus.failed => s.modelError,
        ModelStatus.unsupported => s.modelUnsupported,
        ModelStatus.absent => s.notInstalled,
        _ => '${state.percent}%',
      };
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.modelSize, style: context.type.titleSmall),
          Text(message, style: context.type.bodySmall),
          if (progress || !installed && state.percent > 0)
            LinearProgressIndicator(
              semanticsLabel: s.modelProgress,
              value: state.percent / 100,
            ),
          if (!installed && !welcome)
            MergeSemantics(
              child: Row(
                children: [
                  Expanded(
                    child: Text(s.wifiOnly, style: context.type.bodySmall),
                  ),
                  Switch(
                    value:
                        context.watch<PreferencesCubit>().state['wifiOnly'] !=
                        false,
                    onChanged: progress
                        ? null
                        : (value) async {
                            try {
                              await manager.prefs.update('wifiOnly', value);
                            } catch (_) {
                              if (context.mounted) {
                                context.message(s.writeError);
                              }
                            }
                          },
                  ),
                ],
              ),
            ),
          Wrap(
            children: [
              if (!installed)
                TextButton(
                  onPressed: progress ? manager.pause : () => manager.start(s),
                  child: Text(
                    progress
                        ? s.pauseModel
                        : state.percent > 0 ||
                              state.status == ModelStatus.paused
                        ? s.resumeModel
                        : s.downloadModel,
                  ),
                ),
              if (!welcome && !progress && state.status != ModelStatus.absent)
                TextButton(
                  onPressed: () async {
                    if (!await confirmAction(
                      context,
                      s.delete,
                      s.modelRemove,
                    )) {
                      return;
                    }
                    try {
                      await manager.remove();
                    } catch (_) {
                      if (context.mounted) context.message(s.writeError);
                    }
                  },
                  child: Text(s.delete),
                ),
            ],
          ),
        ],
      );
    },
  );
}
