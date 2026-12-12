// The firm's posture, in words (Decisions 11 and 18).
//
// The difficulty is seated once, at the founding, in the
// firm's GameConfig, and every mechanic the brief ties to a
// posture reads it there. This file is where the surfaces
// that STATE the posture take their words — the office and
// the assistant's conversation — so both speak from the same
// record and no second figure is ever written down. The
// figures named here are read from the seated difficulty
// itself: its starting capital and its guidance level.

import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'clients.dart';
import 'founding.dart' show formatCents;

/// The posture's own word, as the founding cards name it.
String postureWord(Difficulty difficulty) {
  return switch (difficulty) {
    Difficulty.classroom => 'Classroom',
    Difficulty.standard => 'Standard',
    Difficulty.hardcore => 'Hardcore',
  };
}

/// The assistant's guidance under this posture, in words —
/// read from the same guidance level the tour's offer reads
/// (Decision 12; Small-Calls Ruling 5: the level governs how
/// the walk is offered, never what it contains).
String postureGuidanceWords(Difficulty difficulty) {
  return switch (difficulty.assistantGuidance) {
    AssistantGuidanceLevel.full =>
      'at its fullest — the walk is offered openly, and she '
          'volunteers what she sees',
    AssistantGuidanceLevel.standard =>
      'at its standard measure — the walk is offered, and she '
          'speaks when there is something to say',
    AssistantGuidanceLevel.minimal =>
      'at its quietest — the walk is offered as one quiet '
          'line, and she otherwise keeps her counsel',
  };
}

/// The office's statement of the posture and what it governs:
/// the capital the firm was founded with, the guidance the
/// assistant stands at, and what a failure would leave it —
/// closing on the posture's permanence, the brief being
/// silent on any change of posture in play. No reserve
/// stands in the statement (Decision 102): a failure is
/// judged on insolvency alone, at every posture alike.
String postureOfficeStatement(Difficulty difficulty) {
  return 'The firm stands under the ${postureWord(difficulty)} '
      'posture: it was founded with '
      '${formatCents(difficulty.startingCapitalCents)} of firm '
      'capital, the assistant\u2019s guidance stands '
      '${postureGuidanceWords(difficulty)}, and should the firm '
      'ever fail, insolvency alone judges it — what it owes '
      'against everything it can raise — and it carries on '
      'with what remains of what it raised. '
      'The posture is chosen at the founding and does not change.';
}

/// The founding book's shape under this posture, read from
/// the roster record the seating itself read: the key clients
/// the founding opened with and the pooled households the
/// book began with.
String postureFoundingBookLine(Difficulty difficulty, ClientRoster roster) {
  final int? keyCount = roster.openingCounts[difficulty.rawValue];
  final PooledSeed? seed = roster.pooledSeeds[difficulty.rawValue];
  if (keyCount == null || seed == null) {
    return 'Its book opened on the seating the record keeps '
        'for this posture.';
  }
  final String keyPart = keyCount == 1
      ? '1 key client'
      : '$keyCount key clients';
  final String pooledPart = seed.clientCount == 1
      ? '1 pooled household'
      : '${seed.clientCount} pooled households';
  return 'Its book opened with $keyPart and $pooledPart, on '
      'the seating the record keeps for this posture.';
}
