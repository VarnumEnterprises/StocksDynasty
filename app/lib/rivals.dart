// Stocks Dynasty — the Other Houses page: the rival firms
// that stand against the player's house, as the morning
// could know them (Decisions 23 and 88, the rivals build).
//
// The page states the street from the rivals' own state and
// nothing else: each seated house by its name, what the
// street knows of it, and its repute in the client book's
// standing words — the roster's authored figure, which does
// not move in this build, the deepening's machinery being
// Roadmap 1.3.x and not invented here. Under each house
// stand the inheritances it has taken from this firm, read
// from the ledger the departures themselves wrote: business
// moves to a rival only where the firm's own neglect let it
// go (Decision 88), and the page says so in as many words.
//
// An empty street is stated as plainly as a full one: a firm
// that called for no rivals at its founding reads that none
// stand, and a firm founded before the rivals build — whose
// save carries no street, and whose street was therefore
// seated from the count its standing save carries — reads
// that too, in words that say which standing it is. No house
// is ever drawn that the state does not seat.

import 'package:material_ui/material_ui.dart';
import 'package:stocks_dynasty_engine/stocks_dynasty_engine.dart';

import 'advance.dart';
import 'brand.dart';
import 'client_state.dart' show clientStandingWord;
import 'founding.dart' show formatMonthYear;
import 'rivals_state.dart';
import 'saves.dart';

/// The Other Houses page: one firm's street, stated from its
/// rivals' state.
class RivalsPage extends StatefulWidget {
  const RivalsPage({super.key, required this.session});

  final FirmSession session;

  @override
  State<RivalsPage> createState() => _RivalsPageState();
}

class _RivalsPageState extends State<RivalsPage> {
  FirmSession get _session => widget.session;
  GameDate get _today => _session.engine.clock.currentDate;

  @override
  Widget build(BuildContext context) {
    final RivalsState? rivals = _session.rivals;
    return Scaffold(
      backgroundColor: kPaperCream,
      appBar: AppBar(
        backgroundColor: kBrandNavy,
        foregroundColor: kBrassGold,
        title: Text(
          'The Other Houses',
          style: brandSerif(
            fontSize: 22,
            color: kBrassGold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Semantics(
                      header: true,
                      child: Text(
                        _session.firmName,
                        textAlign: TextAlign.center,
                        style: brandSerif(
                          fontSize: 30,
                          color: kBrandNavy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'In-Game Date • ${formatMonthYear(_today)}',
                      textAlign: TextAlign.center,
                      style: brandSerif(
                        fontSize: 14,
                        color: kInkBrown.withValues(alpha: 0.8),
                        letterSpacing: 2.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'The other houses of the street stand here as '
                      'the morning knows them: their names, their '
                      'lines, and the repute the street holds them '
                      'at. Business goes to them only where this '
                      'firm lets it go — a meeting declined, an '
                      'introduction left waiting, a book left '
                      'unserved — and what they have taken stands '
                      'under their names.',
                      textAlign: TextAlign.center,
                      style: brandSerif(
                        fontSize: 14.5,
                        color: kInkBrown.withValues(alpha: 0.85),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 18),
                    AdvanceControl(
                      session: _session,
                      paperBackLabel: 'Back to the Other Houses',
                      onChanged: () {
                        if (mounted) {
                          setState(() {});
                        }
                      },
                    ),
                    const SizedBox(height: 28),
                    if (rivals == null)
                      _rivalText(
                        'No record of the other houses stands with '
                        'this firm yet.',
                      )
                    else if (!rivals.hasRivals)
                      _rivalText(
                        rivals.seatedFromStandingConfig
                            ? 'No rival houses stand against this '
                                'firm. The firm was founded before '
                                'the street was dealt at a founding, '
                                'and its save carries no rivals, so '
                                'none stand against it.'
                            : 'No rival houses stand against this '
                                'firm. None were called for at the '
                                'founding, and the street stands '
                                'quiet.',
                      )
                    else
                      for (final RivalHouse house in rivals.houses) ...<
                          Widget>[
                        _housePanel(rivals, house),
                        const SizedBox(height: 14),
                      ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// One house's panel: its name, what the street knows of
  /// it, the repute it stands at, and what it has taken from
  /// this firm, from the ledger.
  Widget _housePanel(RivalsState rivals, RivalHouse house) {
    final List<RivalInheritance> taken = rivals.inheritancesFor(house.id);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: kBrassGold, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              house.name,
              style: brandSerif(
                fontSize: 19,
                color: kBrandNavy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 4),
          _rivalText(house.knownFor, size: 15),
          _rivalText(
            'The street holds them at '
            '${clientStandingWord(house.standing)} standing.',
            size: 15,
          ),
          const SizedBox(height: 6),
          if (taken.isEmpty)
            _rivalText(
              'Nothing of this firm\'s has come to them.',
              size: 15,
            )
          else
            for (final RivalInheritance entry in taken)
              _rivalText(_inheritanceLine(entry), size: 15),
        ],
      ),
    );
  }

  /// One inheritance as the page states it: who went, to
  /// this house, in what month, and by which of neglect's
  /// roads — all of it from the ledger entry itself.
  String _inheritanceLine(RivalInheritance entry) {
    final String month = formatMonthYear(entry.date);
    return switch (entry.kind) {
      RivalInheritanceKind.circleDeclined =>
        '${entry.subjectName} came to them in $month, when a '
            'meeting was declined.',
      RivalInheritanceKind.circleMissed =>
        '${entry.subjectName} came to them in $month, when an '
            'introduction was left untaken.',
      RivalInheritanceKind.circleEmptied =>
        '${entry.subjectName} came to them in $month, when his '
            'regard emptied.',
      RivalInheritanceKind.pooledDrift =>
        '${entry.count} of the pooled book\'s clients drifted '
            'to them in $month.',
    };
  }

  Widget _rivalText(String text, {double size = 16}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: brandSerif(fontSize: size, color: kInkBrown, height: 1.5),
      ),
    );
  }
}
