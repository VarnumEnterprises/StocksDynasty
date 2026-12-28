/**
 * The Era 1 counsel line banks (Decisions 84 to 90): the
 * authored words each of Era 1's six confidants speaks when
 * his counsel is dealt, one bank per ask — the market, a
 * company, the firm book. Ported verbatim from the reference
 * build's line banks (assets/text/era1-line-banks.json),
 * where they stand hand-written under Decision 89: the seeded
 * variation engine deals from these banks and composes
 * nothing at runtime beyond the marked slots. Counsel lines
 * are written in each investor voice from the research
 * record, and carry no market fact beyond the company and
 * the lot the dealing fills from real state: the {company}
 * and {shares} slots are the dealing's to fill, and no other
 * slot stands in any line. Mickey Meenan's banks are written
 * as the warnings his inverted counsel gives, under the
 * People Rulings of December 8, 2026 — his lines are the
 * warning itself, and the inversion lives in the following,
 * as the counsel law in the engine carries it. Written
 * without apostrophes throughout, as the file stands.
 *
 * The engine carries the law that reads these banks
 * (src/engine/socialBooks.ts): a member with a bank here is
 * dealt a line from it; a member with none — every later
 * era's people, until banks of their own authoring stand —
 * is dealt the composed form from his register character
 * and topics, as the dealing has always done for them.
 */

import type { CounselAsk } from "../engine/types";

/** One member's counsel banks: his lines for each ask, in the order the reference file deals them. */
export type CounselLineBank = Record<CounselAsk, readonly string[]>;

/** The Era 1 counsel line banks, by investor id. Era 1's six stand here; no later era's investor carries a bank in this record. */
export const ERA1_COUNSEL_BANKS: Readonly<Record<string, CounselLineBank>> = {
  "jesse-livermoor": {
    market: [
      "The tape is the only witness that never lies for a living. {company} is moving the way a true move begins: steady, and on rising business. A position is built in steps, as it proves itself.",
      "I do not argue with the tape. When {company} acts well, I act with it; when it stops acting well, I am done with it, whatever the story says.",
      "Big money is made in the sitting, not in the jumping about. If {company} has begun a true move, the work is to sit and let it prove itself.",
    ],
    company: [
      "You ask about {company}. I ask what the tape says, and the tape says the line of least resistance runs upward. Buy in steps: {shares} shares to open, and more only as it proves itself.",
      "{company} has the look of a stock being accumulated by people who do not talk. {shares} shares is a fair opening. If it proves you wrong, the first loss is the smallest one you will ever take.",
      "I have no opinion about {company} the company. I have an opinion about {company} the tape, and today the tape is friendly. {shares} shares, and a stop in your mind where the proof ends.",
    ],
    book: [
      "Your book carries weight where the tape has stopped helping it. A position that no longer proves itself is a loan you made to your own hopes. Trim what has stopped moving and keep what runs.",
      "You hold too much of what has already happened. The sitting makes the money: sit with the proven names and let the dead ones go at the first proof of error.",
      "A book should read like the tape reads: a few strong lines, plainly held. Yours reads like a crowd. Cut it down to the names that are proving themselves.",
    ],
  },
  "bernard-barook": {
    market: [
      "I made my money by selling too soon, and I commend the habit to you. When every voice at the club calls {company} a certainty, the certainty is the price, and the price is the risk.",
      "Cash is a position. In a market drunk on its own rise, the sober man holds his cash and lets {company} prove it is worth more than safety.",
      "Ask of {company} what it is worth if the world turns. If the answer frightens you, the size is wrong, whatever the tape is doing.",
    ],
    company: [
      "You ask about {company}. It is a sound name, and sound names are the only ones worth a fright. {shares} shares, bought without excitement, is business. More than that is appetite.",
      "{company} will still be there when the weather changes. Buy {shares} shares if you buy at all, keep the rest in reserve, and let no man hurry you.",
      "I have watched {company} through good years and bad. It pays its way. {shares} shares at a quiet size, and the discipline to sell too soon when the crowd arrives.",
    ],
    book: [
      "Your book is heavier in hope than in worth. Sell the names you own for the rise they have promised and keep the ones you would own in a storm.",
      "A firm is judged by what it holds when the weather turns. Ask of each name in your book whether you would buy it again at the price of a panic. Keep those. The rest are ballast.",
      "Preservation is not timidity. It is the whole art. Your cash is thin for the size of your book, and a thin reserve makes cowards of brave men at the wrong hour.",
    ],
  },
  "mickey-meenan": {
    market: [
      "See how {company} runs with no news under it? That is a crowd that was assembled, friend. I know the work because the work was mine. Watch it, learn how it is done, and keep your money out of it.",
      "Volume with no story is a story. {company} is being shown to the crowd the way a barker shows a tent. Enjoy the show from the sidewalk. The seats inside cost more than the ticket says.",
      "When a stock gets suddenly popular with people who cannot name what the company makes, somebody is selling to the applause. {company} has that sound today. A wise house hears it and stands away.",
    ],
    company: [
      "You ask about {company}, and I will tell you a secret of the floor: the livelier it looks, the more carefully it was lit. Radio taught me that. Whatever you do with {company}, do not be the crowd it was lit for.",
      "{company}? I have stood at that post and watched a name get made. The making is beautiful and the made thing is worth half the noise. The counsel of this house guest is to let the other fellow have it.",
      "Every pool needs an audience, and {company} is collecting one. I built audiences for years, so believe the builder: the audience pays for the building. Stand where you can see the exits.",
    ],
    book: [
      "You hold {company}. Fine name. Ask who else has been buying it and why the buying is so loud. Quiet buying is investment. Loud buying is scenery.",
      "Your book has a name or two in it that somebody is making popular. I will not name the maker. I will say the popular ones are the ones to watch at the close, because a made market closes the way it opened: all at once.",
      "A house that promotes its own book should ask how the book looks from the floor. From the floor, yours looks honest, mostly. Keep it that way: the day it looks exciting is the day to worry.",
    ],
  },
  "billy-durand": {
    market: [
      "Weakness in a growing country is a gift with a ribbon on it. {company} builds what America needs more of every year. Buy the weakness, in size, and stand by it.",
      "Cash sitting idle is a factory standing idle. Put it to work in {company} and in the future of the automobile age, which has barely begun.",
      "The bears have been right for a week at a time and wrong for a generation. {company} on a falling tape is the chance the timid pray for and then refuse.",
    ],
    company: [
      "You ask about {company}. I built an industry by believing before the proof arrived. {shares} shares is a beginning; a man who believes buys his full line while the price still argues with him.",
      "{company} is the kind of name the future is made of. {shares} shares now, and stand by it in the falling weeks the way you stand by a friend: louder, not quieter.",
      "Never sell a growing company to buy a cheap one. {company} grows. {shares} shares, and add on the dips the frightened will give you.",
    ],
    book: [
      "Your book is too timid for the country it lives in. Sell the dull safety at the back of it and put the money where the growth is: motors, roads, and the machines that build both.",
      "You hold cash like an apology. A builder holds tools. Turn the reserve into positions in companies that are making the future, and let the future pay the interest.",
      "Standing by your companies in a panic is not stubbornness. It is the whole of honor and most of profit. When the next fall comes, buy: the fall is the sale price of courage.",
    ],
  },
  "joe-kenneday": {
    market: [
      "Never mind the story. Show me the syndicate. In {company}, ask who else is at the table and what the insiders hold, and you will know more than the tape tells in a month.",
      "Every market is a negotiation among people who know more than you. In {company} the question is not the price. The question is where the door stands if the room fills with smoke.",
      "I buy when I know the table: the players, the stakes, and the way out. {company} has a table worth reading. Read it before you admire the company.",
    ],
    company: [
      "{company}: the name is sound and the syndicate behind it is sounder. {shares} shares, with the exit counted before the entrance. A man who cannot say how he leaves should not enter.",
      "You ask about {company}. The insiders are buying, quietly, the way insiders do when the answer is good. {shares} shares puts you on the right side of the table.",
      "{company} has no angle in it, which is itself information: plain businesses bore the operators and reward the patient. {shares} shares if your patience is real.",
    ],
    book: [
      "Your book tells me you buy stories. Buy tables instead: positions where you know who holds the rest and what would make them sell. The story is the last thing to arrive and the first to leave.",
      "Count your exits. A book with no doors is a trap with good furniture. In each name you hold, know the buyer who takes you out, or admit you are the buyer of last resort.",
      "You are long on hope and short on information. Get closer to the companies you own \u2014 what the insiders hold, what the syndicate plans \u2014 or own less of them.",
    ],
  },
  "art-cotton": {
    market: [
      "Wheat first. The crop makes the rails busy and the rails make the country. {company} rides on the crop whether it knows it or not. The crop says hold your nerve.",
      "I watch the warehouse stocks and the weather, not the tape. This year the bins and the sky argue for patience. {company} will keep.",
      "Men talk. Grain does not. When the talk is all one way and the grain is quiet, believe the grain.",
    ],
    company: [
      "{company} hauls the crop or feeds on it. That is enough for me. {shares} shares, held quiet, the way a position should be held: in silence, at size, without talk.",
      "You ask about {company}. It stands close to the land, and the land is honest this year. {shares} shares. Say nothing about it to anyone.",
      "I know {company} by its sidings and its elevators, not by its advertisements. The sidings are busy. {shares} shares, and patience.",
    ],
    book: [
      "Your book talks too much. Cut the names you own for excitement and keep the ones tied to the soil and the roads that serve it. Then say nothing, and hold.",
      "Size is a risk all by itself; I learned that from men with clipboards. Keep your positions where one bad season cannot bury the house, whatever the season promises.",
      "Hold what the crop holds up. Sell what only talk holds up. That is the whole of my system, and it has outlasted richer men than either of us who laughed at it.",
    ],
  },
};
