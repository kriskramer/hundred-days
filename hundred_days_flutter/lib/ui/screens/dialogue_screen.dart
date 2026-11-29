import 'package:flutter/material.dart';

import '../../data/game_data.dart';
import '../../engine/dialogue_engine.dart';
import '../../engine/models.dart';
import '../../engine/turn_engine.dart';
import '../../state/game_controller.dart';
import '../dialogue_art.dart';
import '../theme.dart';
import '../widgets/common.dart';

class DialogueScreen extends StatefulWidget {
  const DialogueScreen({super.key, required this.controller, required this.scene});
  final GameController controller;
  final DialogueInteraction scene;

  @override
  State<DialogueScreen> createState() => _DialogueScreenState();
}

class _DialogueScreenState extends State<DialogueScreen> {
  bool _typed = false;
  bool _skip = false;
  String? _nodeId;

  GameController get c => widget.controller;
  DialogueSession get s => widget.scene.session;

  void _next(VoidCallback step) {
    _typed = false;
    _skip = false;
    step();
  }

  @override
  Widget build(BuildContext context) {
    final node = s.node;
    if (node == null) {
      return Center(
        child: TextButton(onPressed: c.finishDialogue, child: const Text('Continue')),
      );
    }
    if (_nodeId != node.id) {
      _nodeId = node.id;
      _typed = false;
      _skip = false;
    }
    final narrator = node.speakerName == 'Narrator';
    final ready = _typed || s.isComplete;
    final g = c.game;
    final art = dialogueArtPath(s.dialogue.id);

    return ColoredBox(
      color: AppColors.parchment,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.scene.companionId != null ? 'COMPANION' : 'ENCOUNTER',
                        style: AppText.display(10, color: AppColors.mist, spacing: 1.5),
                      ),
                      Text(
                        Dialogues.displayName(s.dialogue.id),
                        style: AppText.display(18, bold: true),
                      ),
                    ],
                  ),
                ),
                if (widget.scene.canLeave && !s.isComplete)
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.line),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
                    ),
                    onPressed: c.leaveDialogue,
                    child: Text('LEAVE', style: AppText.display(11, bold: true, spacing: 1.2)),
                  ),
              ],
            ),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: ready ? null : () => setState(() => _skip = true),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (art != null) _art(art),
                    Text(
                      'Location ${g.locationId}  ·  Day ${g.dayNumber}',
                      style: AppText.display(10, color: AppColors.mist, spacing: 1.5),
                    ),
                    const SizedBox(height: 14),
                    if (s.lastOutcomeText != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: const BoxDecoration(
                          color: AppColors.parchDark,
                          border: Border(left: BorderSide(color: AppColors.gold, width: 3)),
                        ),
                        child: Text(
                          s.lastOutcomeText!,
                          style: AppText.body(14, color: AppColors.inkLight, italic: true),
                        ),
                      ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _speech(node, narrator),
                    ),
                    const SizedBox(height: 16),
                    if (s.isComplete)
                      _outcome()
                    else if (ready) ...[
                      if (s.choices.isNotEmpty) ...[
                        Text(
                          'YOUR RESPONSE',
                          style: AppText.display(10, color: AppColors.mist, spacing: 1.5),
                        ),
                        const SizedBox(height: 10),
                        for (final choice in s.choices) _choice(choice),
                      ],
                      if (s.canContinue) _wideButton('CONTINUE', () => _next(c.advanceDialogue)),
                      if (widget.scene.canSteal) _steal(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The scene's picture, shown above the text for the whole conversation.
  Widget _art(String path) => Padding(
    key: const ValueKey('dialogue-art'),
    padding: const EdgeInsets.only(bottom: 14),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 260),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.parchDeep),
            borderRadius: BorderRadius.circular(3),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Image.asset(path, fit: BoxFit.cover, alignment: dialogueArtFocus),
          ),
        ),
      ),
    ),
  );

  Widget _speech(DialogueNode node, bool narrator) => Row(
    key: ValueKey(node.id),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CircleAvatar(
        radius: 24,
        backgroundColor: narrator ? const Color(0x33B8860B) : AppColors.inkLight,
        child: narrator
            ? const Icon(Icons.auto_stories, color: AppColors.gold, size: 20)
            : Text(
                node.speakerName.characters.take(2).toString().toUpperCase(),
                style: AppText.display(14, bold: true, color: AppColors.parchment),
              ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: narrator ? AppColors.parchment : AppColors.parchDark,
            border: Border.all(color: narrator ? AppColors.gold : AppColors.parchDeep),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(8),
              bottomLeft: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                node.speakerName.toUpperCase(),
                style: AppText.display(10, color: AppColors.mist, spacing: 1.2),
              ),
              const SizedBox(height: 6),
              TypewriterText(
                node.text,
                style: AppText.body(16, italic: narrator, height: 1.55),
                msPerChar: c.settings.textSpeed.msPerChar,
                instant: _skip || s.isComplete,
                onDone: () => setState(() => _typed = true),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _choice(VisibleChoice v) {
    final tone = v.choice.tone;
    final color = Color(tone.color);
    final rep = v.choice.outcome.reputationDelta;
    final hint =
        v.blockedReason ??
        '${tone.label}${rep > 0
            ? '  +Rep'
            : rep < 0
            ? '  −Rep'
            : ''}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Opacity(
        opacity: v.enabled ? 1 : 0.45,
        child: Material(
          color: AppColors.parchDark,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: AppColors.parchDeep),
            borderRadius: BorderRadius.circular(2),
          ),
          child: InkWell(
            onTap: v.enabled ? () => _next(() => c.chooseDialogue(v.choice)) : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: color, width: 4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.choice.text, style: AppText.body(15)),
                  const SizedBox(height: 2),
                  Text(hint, style: AppText.display(10, color: color, spacing: 0.8)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _outcome() {
    final o = s.outcome;
    final recruits = o.companionEffects
        .where((e) => e.type == CompanionEffectType.recruit)
        .toList();
    final stats = o.statLines;
    return Column(
      children: [
        if (recruits.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0x22B8860B),
              border: Border.all(color: AppColors.gold, width: 2),
            ),
            child: Column(
              children: [
                Text(
                  'Companion Joined!',
                  style: AppText.display(14, color: AppColors.gold, bold: true, spacing: 1.5),
                ),
                for (final r in recruits)
                  Text(
                    GameData.instance.companion(r.companionId)?.name ?? titleCase(r.companionId),
                    style: AppText.body(18, italic: true),
                  ),
              ],
            ),
          ),
        if (stats.isNotEmpty) ...[
          ParchmentCard(
            child: Column(
              children: [
                Text(
                  'CONVERSATION RESULTS',
                  style: AppText.display(11, color: AppColors.mist, spacing: 1.2),
                ),
                const Divider(color: AppColors.parchDeep),
                for (final (label, v) in stats)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(label, style: AppText.display(13)),
                      Text(
                        '${v > 0 ? '+' : ''}${fmtNum(v)}',
                        style: AppText.display(
                          13,
                          bold: true,
                          color: (v > 0) == (label != 'Days') ? AppColors.green : AppColors.blood,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        _wideButton('DONE', c.finishDialogue),
      ],
    );
  }

  Widget _steal() => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: SizedBox(
      width: double.infinity,
      child: ActionTile(
        label: 'STEAL',
        sub: 'Try your luck instead of talking · spends the day',
        background: AppColors.blood,
        border: AppColors.bloodLight,
        onTap: () => c.submit(TurnAction.steal),
      ),
    ),
  );

  Widget _wideButton(String label, VoidCallback onTap) => SizedBox(
    width: double.infinity,
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.gold),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      ),
      onPressed: onTap,
      child: Text(
        label,
        style: AppText.display(12, color: AppColors.parchment, bold: true, spacing: 1.5),
      ),
    ),
  );
}
