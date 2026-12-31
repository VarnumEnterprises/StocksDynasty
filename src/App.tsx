import React, { useCallback, useEffect, useRef, useState } from "react";
import { periodAudio } from "./audio/periodAudio";
import { FoundingScreen } from "./components/FoundingScreen";
import { FirmsScreen } from "./components/FirmsScreen";
import { OfficeScreen } from "./components/OfficeScreen";
import { SettingsModal } from "./components/SettingsModal";
import { TitleScreen } from "./components/TitleScreen";
import { DeskTrayModal } from "./components/modals/DeskTrayModal";
import { EraReviewModal } from "./components/modals/EraReviewModal";
import { ClientBookModal } from "./components/modals/ClientBookModal";
import { InnerCircleModal } from "./components/modals/InnerCircleModal";
import { RivalsModal } from "./components/modals/RivalsModal";
import { LedgerModal } from "./components/modals/LedgerModal";
import { MorningPaperModal } from "./components/modals/MorningPaperModal";
import {
  NewIssuesVentureModal,
  type SyndicateDeskTab,
} from "./components/modals/NewIssuesVentureModal";
import { StockTickerModal } from "./components/modals/StockTickerModal";
import { TickerCatalogModal } from "./components/modals/TickerCatalogModal";
import { TradeModal } from "./components/modals/TradeModal";
import { AssistantDrawer } from "./components/overlays/AssistantDrawer";
import { CharacterLifeModal } from "./components/overlays/CharacterLifeModal";
import { EncyclopediaDrawer } from "./components/overlays/EncyclopediaDrawer";
import { TourPlaque } from "./components/overlays/TourPlaque";
import {
  noteTourBuyFilled,
  noteTourCompanyChosen,
  noteTourFloorOpened,
  noteTourPortfolioOpened,
  noteTourPortfolioReturned,
  noteTourQuantitySet,
  noteTourWeekAdvanced,
} from "./engine/characters";
import {
  loadEncyclopediaForesightMode,
  mergeEncyclopediaBook,
  parseEncyclopediaBook,
  setStandingEncyclopediaDate,
  setStandingEncyclopediaForesightMode,
  standEncyclopediaBook,
  type EncyclopediaEntryRecord,
  type EncyclopediaForesightMode,
} from "./engine/encyclopedia";
import { computeLegacyReport } from "./engine/eraClose";
import { formatDateMedium } from "./engine/formatting";
import {
  advanceByStepMode,
  createNewGame,
  decideNewIssue,
  applyBeginAgain,
  applyCarryOn,
  checkPackSequence,
  electCapitalStandard,
  decideVentureCircular,
  decideVentureElection,
  askCircleCounsel,
  declineCircleInvestor,
  ensureFullGameBooks,
  executeAllocatedOrder,
  executeFirmTrade,
  executeKeyClientPendingOrder,
  getNetWorthCents,
  indexCenturyData,
  isCrashPeriod,
  meetCircleInvestor,
  placeCircleMemberTrade,
  placeKeyClientTrade,
  previewFirmTrade,
  seatCircleMemberBroker,
  workCircleCounsel,
  type InstrumentResult,
} from "./engine/marketEngine";
import {
  cancelStandingInstruction,
  setStandingInstruction,
  type OrderRoute,
} from "./engine/routingLine";
import {
  loadAutosaveMode,
  loadLinkOpenMode,
  loadSoundMuted,
  saveAutosaveMode,
  saveLinkOpenMode,
  saveSoundMuted,
  type AutosaveMode,
  type LinkOpenMode,
} from "./engine/preferences";
import { standLinkOpenMode } from "./engine/links";
import {
  SAVE_FAILURE_NOTICE,
  deleteFirmRecord,
  importFirmSave,
  listFirmBook,
  newFirmId,
  saveFailureStanding,
  writeFirmRecord,
  type FirmBook,
  type SaveFailureStanding,
  type SavedFirmRecord,
} from "./engine/saves";
import {
  hireBroker,
  seatKeyClient,
  seatPooledBook,
  setBrokerFirmBookAssignment,
} from "./engine/staffing";
import {
  meetBrokerDemand,
  refuseBrokerDemand,
  trainBroker,
} from "./engine/staffMarket";
import { returnTechNode, takeTechNode } from "./engine/techTree";
import { postBookkeepingCorrection } from "./engine/bookkeeping";
import type {
  AssistantId,
  BrokerAppearance,
  CharacterCustomization,
  CompanyDescriptionsFile,
  CounselAsk,
  DataSetId,
  GameState,
  LoadedEraData,
  StartingTier,
  StepMode,
} from "./engine/types";

type ScreenName = "title" | "founding" | "firms" | "office";

type ActiveFolio =
  | null
  | { kind: "ledger" }
  | { kind: "trade"; companyID: string | null }
  | { kind: "clients" }
  | { kind: "circle" }
  | { kind: "rivals" }
  | { kind: "newIssues"; tab: SyndicateDeskTab }
  | { kind: "ticker" }
  | { kind: "catalog" }
  | { kind: "eraReview" }
  | { kind: "characters" };

type ActiveDrawer =
  | null
  | { kind: "tray" }
  | { kind: "assistant" }
  | { kind: "encyclopedia"; term: string | null };

export const App: React.FC = () => {
  const [data, setData] = useState<LoadedEraData | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [screen, setScreen] = useState<ScreenName>("title");
  // The firm book (Step 12 — Saves and Settings; register row
  // R39): every saved firm, read from the store and refreshed
  // after every write this layer makes. The title's Continue
  // and strip read its first firm — the most recently saved.
  const [book, setBook] = useState<FirmBook>(() => listFirmBook());
  // The open firm's record id: the identity its saves write
  // under, minted at its founding and carried from its record
  // at its opening. A firm with no id stands open unsaved —
  // a state the founding and restore paths never leave behind.
  const [activeFirmId, setActiveFirmId] = useState<string | null>(null);
  const [gameState, setGameState] = useState<GameState | null>(null);
  // The Settings standings (Step 12; register row R40): the
  // autosave cadence (Decision 80) and the link destination
  // (Decision 57), preferences persisted beside the book.
  const [autosaveMode, setAutosaveMode] = useState<AutosaveMode>(() =>
    loadAutosaveMode()
  );
  const [linkOpenMode, setLinkOpenMode] = useState<LinkOpenMode>(() =>
    loadLinkOpenMode()
  );
  const [settingsOpen, setSettingsOpen] = useState(false);
  const [activeFolio, setActiveFolio] = useState<ActiveFolio>(null);
  const [activeDrawer, setActiveDrawer] = useState<ActiveDrawer>(null);
  // The tour's visit marker (Step 13 — Character Life): a return
  // visit to a saved firm offers the walk's resume once; the
  // marker counts firm openings in this session, and the plaque
  // reads it against the visit it stands on.
  const [returnVisit, setReturnVisit] = useState(false);
  // The changeover last presented (Step 13): a standing
  // changeover opens its celebration once per era turn.
  const [presentedChangeoverEra, setPresentedChangeoverEra] =
    useState<number | null>(null);
  const [paperOpen, setPaperOpen] = useState(false);
  const [toast, setToast] = useState<string | null>(null);
  const [pulseTick, setPulseTick] = useState(0);
  // The encyclopedia's standing choice (Step 11; Decision 247):
  // a preference persisted beside the save, Timed until the
  // player chooses All at Once. The book pack's entries stand
  // beside it: the book loads as a rider and the founding never
  // waits on it — a pack that cannot be read leaves the book
  // empty, never invented entries in its place.
  const [foresightMode, setForesightMode] =
    useState<EncyclopediaForesightMode>(() => loadEncyclopediaForesightMode());
  const [bookPackEntries, setBookPackEntries] = useState<
    EncyclopediaEntryRecord[] | null
  >(null);
  const [bookLoadFailed, setBookLoadFailed] = useState(false);
  // The sound standing (Step 12's preferences, completed by
  // the bug sweep of Dec 28, 2026): the player's persisted
  // choice, seated at the visit's opening like the cadence
  // and the link destination beside it.
  const [muted, setMuted] = useState<boolean>(() => loadSoundMuted());
  const [reducedMotion, setReducedMotion] = useState<boolean>(() => {
    if (typeof window === "undefined") return false;
    return window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  });

  // Reduce Motion is the device's setting and the game honors
  // it (Decision 106): the standing above reads the device's
  // own switch, and this wiring follows the switch as it
  // changes, so the honoring is live for the whole visit. The
  // game holds no motion control of its own — the office
  // rail's visit-level toggle stood removed at Step 14, the
  // reconciliation Step 12's judgment call 6 named for the
  // accessibility settlements: a duplicate in-game switch
  // would be a second source of truth beside the device's.
  useEffect(() => {
    if (typeof window === "undefined") return;
    const query = window.matchMedia("(prefers-reduced-motion: reduce)");
    const followDevice = () => setReducedMotion(query.matches);
    followDevice();
    query.addEventListener("change", followDevice);
    return () => query.removeEventListener("change", followDevice);
  }, []);

  // The persisted sound standing seats the audio engine at
  // the visit's opening, before the first note can sound.
  useEffect(() => {
    periodAudio.setMuted(loadSoundMuted());
  }, []);

  // The latest standing state, for the Every 15 Minutes
  // cadence timer to write what the firm stands at when its
  // moment comes (Step 12; Decision 80).
  const latestStateRef = useRef<GameState | null>(null);

  // The save-failure standing (Step 12's pair, part two): the
  // office speaks a failed write in plain words while it
  // stands. Every write the session makes is followed by a
  // book refresh, so the refresh reads the standing too — a
  // failure raises the word once, at the moment it happens,
  // and the standing line in the office carries it until a
  // write lands and clears it. No stale warning stands.
  const [saveFailure, setSaveFailure] = useState<SaveFailureStanding | null>(
    null
  );

  const refreshBook = useCallback(() => {
    setBook(listFirmBook());
    setSaveFailure(saveFailureStanding());
  }, []);

  const showToast = useCallback((message: string) => {
    setToast(message);
  }, []);

  useEffect(() => {
    if (!toast) return;
    const id = window.setTimeout(() => setToast(null), 4200);
    return () => window.clearTimeout(id);
  }, [toast]);

  // The moment a save failure first stands, the word is spoken
  // once through the office's standing toast; the standing line
  // (below, beside the toast) carries it from there until a
  // write lands. A failure already standing does not re-speak
  // on every turn's write.
  const saveFailureSpokenRef = useRef(false);
  useEffect(() => {
    if (saveFailure && !saveFailureSpokenRef.current) {
      showToast(SAVE_FAILURE_NOTICE);
    }
    saveFailureSpokenRef.current = saveFailure !== null;
  }, [saveFailure, showToast]);

  // Load the nine Invented Century era packs and chain them
  // (Step 4 — Era Progression; Decision 253). The loader takes
  // the packs, their news decks, and their client rosters in era
  // order, with the one company-descriptions file the set carries.
  useEffect(() => {
    let active = true;
    const loadPacks = async () => {
      try {
        const eraNumbers = [1, 2, 3, 4, 5, 6, 7, 8, 9];
        const [descRes, ...eraResults] = await Promise.all([
          fetch("./data/company-descriptions-trial.json"),
          ...eraNumbers.map(async (era) => {
            const [
              packRes,
              newsRes,
              clientsRes,
              circleRes,
              rivalsRes,
              venturesRes,
            ] = await Promise.all([
              fetch(`./data/pack-trial-era${era}.json`),
              fetch(`./data/news-deck-trial-era${era}.json`),
              fetch(`./data/era${era}-clients.json`),
              fetch(`./data/era${era}-circle.json`),
              fetch(`./data/era${era}-rivals.json`),
              fetch(`./data/era${era}-ventures.json`),
            ]);
            if (
              !packRes.ok ||
              !newsRes.ok ||
              !clientsRes.ok ||
              !circleRes.ok ||
              !rivalsRes.ok ||
              !venturesRes.ok
            ) {
              throw new Error(
                `One or more Era ${era} data files could not be loaded.`
              );
            }
            const [
              pack,
              news,
              clientRoster,
              circleRoster,
              rivalsRoster,
              ventureCatalog,
            ] = await Promise.all([
              packRes.json(),
              newsRes.json(),
              clientsRes.json(),
              circleRes.json(),
              rivalsRes.json(),
              venturesRes.json(),
            ]);
            return {
              pack,
              news,
              clientRoster,
              circleRoster,
              rivalsRoster,
              ventureCatalog,
            };
          }),
        ]);
        if (!descRes.ok) {
          throw new Error("The company descriptions file could not be loaded.");
        }
        const descriptions = (await descRes.json()) as CompanyDescriptionsFile;

        if (!active) return;
        setData(indexCenturyData(eraResults, descriptions));
      } catch (err) {
        if (!active) return;
        setLoadError(
          err instanceof Error
            ? err.message
            : "Unable to load the century market data."
        );
      }
    };
    void loadPacks();
    return () => {
      active = false;
    };
  }, []);

  // Load the encyclopedia's own content pack (Step 11;
  // Decision 242) as a rider beside the century load: the
  // founding never waits on the book, and a pack that cannot
  // be read leaves the book empty with the failure standing on
  // the record for the contents surface to state.
  useEffect(() => {
    let active = true;
    const loadBook = async () => {
      try {
        const res = await fetch("./data/encyclopedia-book.json");
        if (!res.ok) throw new Error("The encyclopedia book could not be loaded.");
        const pack = parseEncyclopediaBook(await res.json());
        if (!active) return;
        setBookPackEntries(pack.entries);
        setBookLoadFailed(false);
      } catch {
        if (!active) return;
        setBookPackEntries([]);
        setBookLoadFailed(true);
      }
    };
    void loadBook();
    return () => {
      active = false;
    };
  }, []);

  // Stand the one book every encyclopedia surface reads: the
  // book pack's entries, with the loaded packs' own entries
  // standing over them by term (Decision 242's second carrier).
  useEffect(() => {
    if (bookPackEntries === null) return;
    try {
      standEncyclopediaBook(
        mergeEncyclopediaBook(bookPackEntries, data?.encyclopediaBook ?? []),
        bookLoadFailed
      );
    } catch {
      standEncyclopediaBook([], true);
    }
  }, [bookPackEntries, data, bookLoadFailed]);

  // The standing choice and the standing morning, read by
  // every encyclopedia surface and every dotted link.
  useEffect(() => {
    setStandingEncyclopediaForesightMode(foresightMode);
  }, [foresightMode]);

  // The standing link choice (Step 12's pair, part one;
  // Decision 57): stood from the player's persisted preference
  // at the load and at every change, so every citation surface
  // opens its links the same way.
  useEffect(() => {
    standLinkOpenMode(linkOpenMode);
  }, [linkOpenMode]);

  useEffect(() => {
    if (gameState) setStandingEncyclopediaDate(gameState.currentDate);
  }, [gameState]);

  // The changeover's celebration (Step 13 — Character Life;
  // Decision 47): where a changeover stands unconfirmed, its
  // folio opens once per era turn, over the office, when no
  // other surface stands in front of it. Confirming seats the
  // page's people and clears the standing; the folio can be
  // reopened from the assistant's desk until it is confirmed.
  const pendingChangeover = gameState?.characters?.pendingChangeover ?? null;
  useEffect(() => {
    if (!pendingChangeover) return;
    if (presentedChangeoverEra === pendingChangeover.openedEra) return;
    if (screen !== "office" || activeFolio !== null || paperOpen) return;
    setPresentedChangeoverEra(pendingChangeover.openedEra);
    setActiveFolio({ kind: "characters" });
  }, [pendingChangeover, presentedChangeoverEra, screen, activeFolio, paperOpen]);

  // The autosave cadence at work (Step 12; Decision 80), in
  // the reference session's form: under Each Turn — the
  // standard the game ships with — every turn's standing is
  // written as it lands, a filled trade and a step alike, as
  // every change of the state in office play is one of those.
  // Under the other cadences this effect writes nothing: the
  // timer below carries Every 15 Minutes, and Never writes
  // only at the founding and at the Save and Quit door.
  useEffect(() => {
    latestStateRef.current = gameState;
    if (
      screen === "office" &&
      gameState &&
      activeFirmId &&
      autosaveMode === "eachTurn"
    ) {
      writeFirmRecord(activeFirmId, gameState);
      refreshBook();
    }
  }, [gameState, screen, activeFirmId, autosaveMode, refreshBook]);

  // Every 15 Minutes: a timer writes the firm's standing on
  // that cadence while the firm stands open.
  useEffect(() => {
    if (screen !== "office" || autosaveMode !== "every15Minutes") return;
    if (!activeFirmId) return;
    const firmId = activeFirmId;
    const id = window.setInterval(
      () => {
        const standing = latestStateRef.current;
        if (standing) {
          writeFirmRecord(firmId, standing);
          refreshBook();
        }
      },
      15 * 60 * 1000
    );
    return () => window.clearInterval(id);
  }, [screen, autosaveMode, activeFirmId, refreshBook]);

  // Manage October–November 1929 storm ambience cleanly
  useEffect(() => {
    const active =
      screen === "office" &&
      gameState !== null &&
      isCrashPeriod(gameState.currentDate);
    periodAudio.setCrashStormAmbience(active);
    return () => {
      periodAudio.setCrashStormAmbience(false);
    };
  }, [screen, gameState]);

  // Layered Escape closing, topmost first: Settings -> Tier 1
  // Drawer -> Focused Paper -> Tier 2 Folio. (Settings joined
  // the layering at the bug sweep of Dec 28, 2026: it formerly
  // closed by its ✕ alone, and Escape fell through to the
  // surface beneath it. The Link Destination view hears its
  // own Escape in CitationLink, standing topmost of all.)
  useEffect(() => {
    if (screen !== "office") return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key !== "Escape") return;
      if (settingsOpen) {
        e.preventDefault();
        setSettingsOpen(false);
      } else if (activeDrawer !== null) {
        e.preventDefault();
        setActiveDrawer(null);
      } else if (paperOpen) {
        e.preventDefault();
        setPaperOpen(false);
      } else if (activeFolio !== null) {
        e.preventDefault();
        setActiveFolio(null);
      }
    };
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [screen, settingsOpen, activeDrawer, paperOpen, activeFolio]);

  const closeAllOverlays = () => {
    setActiveDrawer(null);
    setActiveFolio(null);
    setPaperOpen(false);
  };

  const handleFoundFirm = (config: {
    firmName: string;
    tier: StartingTier;
    broker: BrokerAppearance;
    assistantId: AssistantId;
    dataSetId: DataSetId;
    rivalCount: number;
    headBroker: CharacterCustomization;
    assistant: CharacterCustomization;
  }) => {
    if (!data) return;
    const fresh = createNewGame(data, config);
    // The founding write (Step 12; the reference session's
    // opening write): the firm stands in the book from its
    // first morning, under every cadence — Each Turn, Every
    // 15 Minutes, and Never alike.
    const firmId = newFirmId();
    writeFirmRecord(firmId, fresh);
    refreshBook();
    setActiveFirmId(firmId);
    setGameState(fresh);
    setReturnVisit(false);
    setPresentedChangeoverEra(null);
    closeAllOverlays();
    setScreen("office");
    periodAudio.playTickerClatter(false);
    showToast(
      `${fresh.firmName} opened for business on Saturday, January 2, 1926.`
    );
  };

  // Opens one firm from the book: its save passes the save
  // door, as every load has since the door stood, and the
  // session takes the record's own id — a restored firm opens
  // with no opening write, its record already carrying its
  // standing.
  const openFirm = (record: SavedFirmRecord) => {
    if (!data) return;
    // The restore's pack-sequence check (Decision 253, its
    // letter; Gregory's ruling, Dec 28, 2026): the save's
    // carried sequence is read against the standing chain
    // before the door seats anything, and a save whose
    // sequence disagrees is refused in the open — the firm
    // does not open, and nothing is read against the wrong
    // packs. A save carrying no sequence passes, and gains
    // its own at the door.
    const sequenceCheck = checkPackSequence(data, record.state);
    if (!sequenceCheck.ok) {
      showToast(sequenceCheck.message);
      return;
    }
    const hydrated = ensureFullGameBooks(data, record.state);
    setActiveFirmId(record.id);
    setGameState(hydrated);
    // The book and the save-failure standing are re-read at
    // the opening, as at every write (bug sweep, Dec 28,
    // 2026): the standing the office speaks is this firm's
    // own, never another firm's failure carried across.
    refreshBook();
    // A return visit (Step 13): the tour's resume offer stands
    // on this visit, once, where the walk stands unfinished.
    setReturnVisit(true);
    setPresentedChangeoverEra(null);
    closeAllOverlays();
    setScreen("office");
    periodAudio.playPaperFold();
    showToast(
      `Reopened ${hydrated.firmName} on ${formatDateMedium(hydrated.currentDate)}.`
    );
  };

  const handleContinueSaved = () => {
    const mostRecent = book.firms[0];
    if (!mostRecent) return;
    openFirm(mostRecent);
  };

  const handleRemoveFirm = (id: string) => {
    const record = book.firms.find((firm) => firm.id === id);
    deleteFirmRecord(id);
    refreshBook();
    showToast(
      record
        ? `${record.state.firmName} was removed from the book.`
        : "The firm was removed from the book."
    );
  };

  const handleImportText = (text: string) => {
    const result = importFirmSave(text);
    if (result.ok) {
      refreshBook();
      showToast(
        `${result.record.state.firmName} stands in the book, as imported.`
      );
    } else {
      showToast(result.message);
    }
  };

  // The Save and Quit door (the Exit Door Ruling): the write
  // lands now, under every cadence — under Every 15 Minutes
  // and Never it is the closing write the reference session
  // takes as the office closes, so leaving a firm cleanly
  // never strands it at an older standing than the player
  // last saw.
  const handleSaveAndQuit = () => {
    if (gameState && activeFirmId) {
      writeFirmRecord(activeFirmId, gameState);
      refreshBook();
    }
    closeAllOverlays();
    setScreen("title");
  };

  // The Quit Without Saving door (the Exit Door Ruling): the
  // session writes nothing more, from this moment. What
  // stands in the book is the last save the player could see
  // — the founding write and whatever the cadence has written
  // since — exactly as the choice states.
  const handleQuitWithoutSaving = () => {
    closeAllOverlays();
    setGameState(null);
    setActiveFirmId(null);
    setScreen("title");
  };

  const handleChangeAutosaveMode = (mode: AutosaveMode) => {
    setAutosaveMode(mode);
    saveAutosaveMode(mode);
    showToast(
      mode === "eachTurn"
        ? "Autosave set to Each Turn: the firm is recorded after every turn."
        : mode === "every15Minutes"
          ? "Autosave set to Every 15 Minutes: the firm is recorded on that cadence while its office stands open."
          : "Autosave set to Never: the firm is recorded at its founding and at the Save and Quit door."
    );
  };

  const handleChangeLinkOpenMode = (mode: LinkOpenMode) => {
    setLinkOpenMode(mode);
    saveLinkOpenMode(mode);
    showToast(
      mode === "defaultBrowser"
        ? "Links set to open in the Default Browser."
        : "Links set to open in the In-Game Viewer."
    );
  };

  const handleAdvanceCalendar = () => {
    if (!data || !gameState) return;
    const result = advanceByStepMode(data, gameState);
    // The tour reads the turning week (Step 13): the walk's
    // advance step completes as the calendar moves.
    const landed =
      result.weeksStepped > 0
        ? noteTourWeekAdvanced(result.state)
        : result.state;
    setGameState(landed);
    setPulseTick((n) => n + 1);

    const crashNow = isCrashPeriod(result.state.currentDate);
    periodAudio.playCalendarTurn();
    periodAudio.playTickerClatter(crashNow || result.pausedByEvent !== null);

    if (result.pausedByEvent) {
      periodAudio.playPanicBell();
      setActiveDrawer(null);
      setPaperOpen(true);
      showToast(
        `Special Edition — ${result.pausedByEvent.title} (${formatDateMedium(result.state.currentDate)}).`
      );
    } else if (
      result.closedEraRecord &&
      !result.state.bankruptcy.pendingJudgment
    ) {
      // An era closed on this step (Step 5 — Era Close): its
      // Report Card stands frozen, and the Era Review opens on
      // it. At the century's close the Legacy Report stands in
      // the same folio. A judgment standing on the same step
      // takes the surface first — the Ledger branch below — and
      // the card waits in the record.
      setPaperOpen(false);
      setActiveFolio({ kind: "eraReview" });
      showToast(
        computeLegacyReport(data, result.state)
          ? "The Century Is Complete — the Legacy Report stands in the Era Review."
          : `Era ${result.closedEraRecord.era} Has Closed — its Report Card stands in the Era Review.`
      );
    } else if (result.state.eraComplete) {
      setPaperOpen(false);
      setActiveFolio({ kind: "ledger" });
      showToast("The Century Is Complete — December 26, 2026.");
    } else if (result.enteredEra !== null) {
      showToast(
        `Era ${result.enteredEra} Opens — ${formatDateMedium(result.state.currentDate)}. The house book carries across entire.`
      );
    } else if (result.state.bankruptcy.pendingJudgment) {
      setPaperOpen(false);
      setActiveFolio({ kind: "ledger" });
      showToast(
        result.state.bankruptcy.closed
          ? "The Firm Is Closed — the judgment found nothing left to settle with."
          : "The Firm Cannot Meet Its Obligations — the choice of roads stands in the Ledger."
      );
    } else if (result.weeksStepped > 1) {
      showToast(
        `Stepped ${result.weeksStepped} Saturdays to ${formatDateMedium(result.state.currentDate)}.`
      );
    }
  };

  // The house's capital-standard election (Decision 109;
  // Gregory's ruling, Dec 28, 2026): taken in the Ledger,
  // standing on the bankruptcy record until the house changes
  // it, and read by each January's computation as it stands.
  const handleElectCapitalStandard = (
    election: "basic" | "alternative"
  ) => {
    if (!gameState) return;
    const next = electCapitalStandard(gameState, election);
    if (next === gameState) return;
    setGameState(next);
    showToast(
      election === "alternative"
        ? "The house elects the alternative standard: from the next annual computation, its net capital is read against the greater of $100,000 or the rule's percentage of aggregate debit items — which stand at none while the firm carries no margin book, so the standard stands at $100,000 itself."
        : "The house stands under the rule's own standard: from the next annual computation, its indebtedness and its net capital are read on the basic standard."
    );
  };

  // The posting of a bookkeeping correction (the Bookkeeping
  // Machines remedy; Gregory's ruling, Dec 29, 2026): the
  // assistant prepares the correction when her figuring finds
  // an entry posted in error, and the posting is the house's
  // own act, taken in the Ledger's Summary (Decision 97 — she
  // prepares and flags; she does not fix).
  const handlePostBookkeepingCorrection = () => {
    if (!gameState) return;
    const res = postBookkeepingCorrection(gameState);
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleCarryOn = () => {
    if (!data || !gameState) return;
    const res = applyCarryOn(data, gameState);
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleBeginAgain = () => {
    if (!data || !gameState) return;
    const fresh = applyBeginAgain(data, gameState);
    if (!fresh) return;
    // The new book is a new firm (Step 12; the reference
    // restart's treatment): the closed firm's record leaves
    // the book, and the new firm takes a fresh id and its own
    // founding write — the old book's record never stands
    // under the new firm's name.
    const closedFirmId = activeFirmId;
    const firmId = newFirmId();
    if (closedFirmId) deleteFirmRecord(closedFirmId);
    writeFirmRecord(firmId, fresh);
    refreshBook();
    setActiveFirmId(firmId);
    setGameState(fresh);
    setActiveFolio(null);
    setActiveDrawer(null);
    setPaperOpen(true);
    showToast(
      `A new book opens under the name ${fresh.firmName} — ${formatDateMedium(fresh.currentDate)}.`
    );
  };

  const handleExecuteTrade = (
    companyID: string,
    side: "buy" | "sell",
    shares: number,
    route?: OrderRoute
  ) => {
    if (!data || !gameState) return;
    // The tour's fill facts are read before the trade lands
    // (Step 13): the walk speaks the actual fill — company,
    // shares, and the commission the ticket showed.
    const preview = previewFirmTrade(
      data,
      gameState,
      companyID,
      side,
      shares,
      route ?? "floor"
    );
    const res = executeFirmTrade(
      data,
      gameState,
      companyID,
      side,
      shares,
      route ?? "floor"
    );
    if (res.ok) {
      setGameState(
        side === "buy"
          ? noteTourBuyFilled(res.state, {
              companyName:
                data.companiesById[companyID]?.name ?? companyID,
              shares,
              commissionCents: preview.commissionCents,
            })
          : res.state
      );
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  // The tour's remaining hooks (Step 13 — Character Life): each
  // is a pure note on the standing state, and a note that does
  // not apply leaves the state standing exactly as it was.
  const handleTourFloorOpened = useCallback(() => {
    setGameState((current) =>
      current ? noteTourFloorOpened(current) : current
    );
  }, []);
  const handleTourCompanyChosen = useCallback(
    (companyID: string) => {
      if (!data) return;
      const name = data.companiesById[companyID]?.name ?? companyID;
      setGameState((current) =>
        current ? noteTourCompanyChosen(current, name) : current
      );
    },
    [data]
  );
  const handleTourQuantitySet = useCallback(() => {
    setGameState((current) =>
      current ? noteTourQuantitySet(current) : current
    );
  }, []);
  const handleTourPortfolioOpened = useCallback(() => {
    setGameState((current) =>
      current ? noteTourPortfolioOpened(current) : current
    );
  }, []);

  // Step 10 — Instruments: every desk working (the options
  // desks, the funds, the index fund window, and the wire)
  // returns its ending in the one InstrumentResult form, and
  // lands through this one door.
  const handleInstrumentCall = (
    call: (d: LoadedEraData, s: GameState) => InstrumentResult
  ) => {
    if (!data || !gameState) return;
    const res = call(data, gameState);
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleExecuteKeyClientPendingOrder = (clientId: string) => {
    if (!data || !gameState) return;
    const res = executeKeyClientPendingOrder(data, gameState, clientId);
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handlePlaceKeyClientTrade = (
    clientId: string,
    companyID: string,
    side: "buy" | "sell",
    shares: number,
    route?: OrderRoute
  ) => {
    if (!data || !gameState) return;
    const res = placeKeyClientTrade(
      data,
      gameState,
      clientId,
      companyID,
      side,
      shares,
      false,
      route ?? "floor"
    );
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  // Family 8 — the Routing Line: the Order Management System's
  // allocated order, and the house machine's standing
  // instructions. Each is the player's own act at its own door;
  // the door's answer — a settled order, a refusal with its
  // reason on its face — is what the toast carries.
  const handleAllocateClientOrder = (
    companyID: string,
    side: "buy" | "sell",
    totalShares: number,
    clientIds: string[]
  ) => {
    if (!data || !gameState) return;
    const res = executeAllocatedOrder(
      data,
      gameState,
      companyID,
      side,
      totalShares,
      clientIds
    );
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleSetStandingInstruction = (
    companyID: string,
    kind: "accumulate" | "distribute",
    targetShares: number
  ) => {
    if (!data || !gameState) return;
    const res = setStandingInstruction(
      gameState,
      companyID,
      kind,
      targetShares
    );
    if (res.ok) {
      setGameState(res.state);
    }
    showToast(res.message);
  };

  const handleCancelStandingInstruction = (instructionId: string) => {
    if (!data || !gameState) return;
    const res = cancelStandingInstruction(gameState, instructionId);
    if (res.ok) {
      setGameState(res.state);
    }
    showToast(res.message);
  };

  const handleDecideOffering = (
    offeringID: string,
    bookKey: string,
    take: boolean,
    requestedShares?: number
  ) => {
    if (!data || !gameState) return;
    const res = decideNewIssue(
      data,
      gameState,
      offeringID,
      bookKey,
      take,
      requestedShares
    );
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleDecideVentureCircular = (ventureID: string, accept: boolean) => {
    if (!data || !gameState) return;
    const res = decideVentureCircular(data, gameState, ventureID, accept);
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleDecideVentureElection = (ventureID: string, take: boolean) => {
    if (!data || !gameState) return;
    const res = decideVentureElection(data, gameState, ventureID, take);
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleTakeTechNode = (nodeId: string) => {
    if (!data || !gameState) return;
    const res = takeTechNode(
      gameState,
      nodeId,
      getNetWorthCents(data, gameState)
    );
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
      if (nodeId === "trans-lux") {
        periodAudio.playTickerClatter(false);
      }
    }
    showToast(res.message);
  };

  const handleReturnTechNode = (nodeId: string) => {
    if (!gameState) return;
    const res = returnTechNode(gameState, nodeId);
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleHireBroker = (candidateId: string) => {
    if (!gameState) return;
    const res = hireBroker(gameState, candidateId);
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleMeetBrokerDemand = (brokerId: string) => {
    if (!gameState) return;
    const res = meetBrokerDemand(gameState, brokerId);
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleRefuseBrokerDemand = (brokerId: string) => {
    if (!data || !gameState) return;
    const res = refuseBrokerDemand(data, gameState, brokerId);
    if (res.ok) {
      setGameState(res.state);
    }
    showToast(res.message);
  };

  const handleTrainBroker = (brokerId: string) => {
    if (!gameState) return;
    const res = trainBroker(gameState, brokerId);
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleSeatKeyClient = (clientId: string, brokerId: string) => {
    if (!gameState) return;
    const res = seatKeyClient(gameState, clientId, brokerId);
    if (res.ok) {
      setGameState(res.state);
    }
    showToast(res.message);
  };

  const handleSeatPooled = (brokerId: string) => {
    if (!gameState) return;
    const res = seatPooledBook(gameState, brokerId);
    if (res.ok) {
      setGameState(res.state);
    }
    showToast(res.message);
  };

  const handleSetBrokerFirmBookAssignment = (
    brokerId: string,
    assigned: boolean
  ) => {
    if (!gameState) return;
    const res = setBrokerFirmBookAssignment(gameState, brokerId, assigned);
    if (res.ok) {
      setGameState(res.state);
    }
    showToast(res.message);
  };

  const handleMeetCircleInvestor = (investorId: string) => {
    if (!data || !gameState) return;
    const res = meetCircleInvestor(data, gameState, investorId);
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleDeclineCircleInvestor = (investorId: string) => {
    if (!data || !gameState) return;
    const res = declineCircleInvestor(data, gameState, investorId);
    if (res.ok) {
      setGameState(res.state);
    }
    showToast(res.message);
  };

  const handlePlaceCircleMemberTrade = (
    investorId: string,
    companyID: string,
    side: "buy" | "sell",
    shares: number,
    route?: OrderRoute
  ) => {
    if (!data || !gameState) return;
    const res = placeCircleMemberTrade(
      data,
      gameState,
      investorId,
      companyID,
      side,
      shares,
      route ?? "floor"
    );
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleAskCircleCounsel = (
    investorId: string,
    ask: CounselAsk,
    companyID?: string
  ) => {
    if (!data || !gameState) return;
    const res = askCircleCounsel(data, gameState, investorId, ask, companyID);
    if (res.ok) {
      setGameState(res.state);
    }
    showToast(res.message);
  };

  const handleWorkCircleCounsel = (investorId: string) => {
    if (!data || !gameState) return;
    const res = workCircleCounsel(data, gameState, investorId);
    if (res.ok) {
      setGameState(res.state);
      periodAudio.playTradeStamp();
    }
    showToast(res.message);
  };

  const handleSeatCircleMember = (
    investorId: string,
    brokerId: string | null
  ) => {
    if (!gameState) return;
    const res = seatCircleMemberBroker(gameState, investorId, brokerId);
    if (res.ok) {
      setGameState(res.state);
    }
    showToast(res.message);
  };

  const handleOpenCircle = () => {
    periodAudio.playPaperFold();
    setPaperOpen(false);
    setActiveFolio({ kind: "circle" });
  };

  const handleOpenRivals = () => {
    periodAudio.playPaperFold();
    setPaperOpen(false);
    setActiveFolio({ kind: "rivals" });
  };

  const handleOpenPaper = () => {
    periodAudio.playPaperFold();
    setPaperOpen(true);
    if (gameState) {
      setGameState({ ...gameState, lastPaperReadDate: gameState.currentDate });
    }
  };

  const handleOpenLedger = () => {
    periodAudio.playPaperFold();
    setPaperOpen(false);
    setActiveFolio({ kind: "ledger" });
  };

  // Closing the ledger is the walk's step back from the
  // portfolio to the office (Step 13): the note applies only
  // where the walk stands at the portfolio step.
  const handleCloseLedger = () => {
    setGameState((current) =>
      current ? noteTourPortfolioReturned(current) : current
    );
    setActiveFolio(null);
  };

  const handleOpenTrade = (companyID?: string) => {
    periodAudio.playPaperFold();
    setPaperOpen(false);
    handleTourFloorOpened();
    setActiveFolio({ kind: "trade", companyID: companyID ?? null });
  };

  const handleOpenClients = () => {
    periodAudio.playPaperFold();
    setPaperOpen(false);
    setActiveFolio({ kind: "clients" });
  };

  const handleOpenNewIssues = (tab: SyndicateDeskTab = "newIssues") => {
    periodAudio.playPaperFold();
    setPaperOpen(false);
    setActiveFolio({ kind: "newIssues", tab });
  };

  const handleOpenTicker = () => {
    periodAudio.playTickerClatter(false);
    setPaperOpen(false);
    setActiveFolio({ kind: "ticker" });
  };

  const handleOpenCatalog = () => {
    periodAudio.playPaperFold();
    setPaperOpen(false);
    setActiveFolio({ kind: "catalog" });
  };

  const handleOpenTray = () => {
    periodAudio.playPaperFold();
    setActiveDrawer({ kind: "tray" });
  };

  const handleOpenAssistant = () => {
    periodAudio.playPaperFold();
    setActiveDrawer({ kind: "assistant" });
  };

  const handleOpenEncyclopedia = (term?: string) => {
    periodAudio.playPaperFold();
    setActiveDrawer({ kind: "encyclopedia", term: term ?? null });
  };

  const handleChangeForesightMode = (mode: EncyclopediaForesightMode) => {
    setForesightMode(mode);
    showToast(
      mode === "timed"
        ? "Encyclopedia standing set to Timed: advantage-bearing entries appear at their era."
        : "Encyclopedia standing set to All at Once: every entry stands open from the start."
    );
  };

  const handleChangeStepMode = (mode: StepMode) => {
    if (!gameState) return;
    setGameState({ ...gameState, stepMode: mode });
    showToast(
      mode === "weekly"
        ? "Calendar set to Weekly pace (one Saturday per step)."
        : "Calendar set to Monthly pace (steps every intermediate Saturday and pauses on market events)."
    );
  };

  const handleToggleMute = () => {
    const next = !muted;
    setMuted(next);
    periodAudio.setMuted(next);
    saveSoundMuted(next);
  };

  if (loadError) {
    return (
      <main className="title-screen">
        <section className="title-card">
          <h1 className="title-heading">Stocks Dynasty</h1>
          <p className="title-subcopy" role="alert">
            {loadError}
          </p>
        </section>
      </main>
    );
  }

  if (!data) {
    return (
      <main className="title-screen">
        <section className="title-card">
          <img
            src="./art/logo-crown.png"
            alt="Stocks Dynasty Crown"
            className="title-logo"
          />
          <h1 className="title-heading">Stocks Dynasty</h1>
          <p className="title-tagline">Opening The Century Ledger...</p>
        </section>
      </main>
    );
  }

  // The Settings surface stands over the title, the book,
  // and the office alike (Step 12; the reference page's two
  // doors — the title screen's and the office drawer's).
  const settingsSurface = settingsOpen ? (
    <SettingsModal
      autosaveMode={autosaveMode}
      onChooseAutosaveMode={handleChangeAutosaveMode}
      linkOpenMode={linkOpenMode}
      onChooseLinkOpenMode={handleChangeLinkOpenMode}
      foresightMode={foresightMode}
      onChangeForesightMode={handleChangeForesightMode}
      muted={muted}
      onToggleMute={handleToggleMute}
      onClose={() => setSettingsOpen(false)}
    />
  ) : null;

  if (screen === "title") {
    return (
      <>
        <TitleScreen
          savedGame={book.firms[0]?.state ?? null}
          // The save failure's standing line stands on the
          // title too (Decisions Sweep, Dec 30, 2026): the
          // Save and Quit road writes, refreshes the book —
          // reading the standing with it — and lands here, so
          // a failed closing write meets the player at the
          // door in the store's own words, until a later write
          // lands and clears the standing. The office keys its
          // line to the firm on screen; no firm stands on the
          // title, so the title's line follows the standing
          // itself.
          saveFailureMessage={saveFailure ? SAVE_FAILURE_NOTICE : null}
          saturdayCount={data.dates.length}
          onStartNew={() => setScreen("founding")}
          onContinueSaved={handleContinueSaved}
          onOpenFirms={() => setScreen("firms")}
          onOpenSettings={() => setSettingsOpen(true)}
        />
        {settingsSurface}
      </>
    );
  }

  if (screen === "founding") {
    return (
      <FoundingScreen
        onBack={() => setScreen("title")}
        onFoundFirm={handleFoundFirm}
      />
    );
  }

  if (screen === "firms") {
    return (
      <>
        <FirmsScreen
          data={data}
          book={book}
          onBack={() => setScreen("title")}
          onContinueFirm={openFirm}
          onRemoveFirm={handleRemoveFirm}
          onFoundNew={() => setScreen("founding")}
          onImportText={handleImportText}
        />
        {settingsSurface}
      </>
    );
  }

  if (!gameState) {
    return null;
  }

  // Settings stands among the overlays for the office's
  // keyboard: while the Settings page stands open, the
  // office's shortcuts do not fire beneath it (bug sweep,
  // Dec 28, 2026 — Space formerly advanced the calendar a
  // week under the open Settings page).
  const hasActiveOverlay =
    activeFolio !== null ||
    activeDrawer !== null ||
    paperOpen ||
    settingsOpen;
  const hasOpenFolioOrPaper = activeFolio !== null || paperOpen;
  const drawerOpen = activeDrawer !== null;

  return (
    <>
      <OfficeScreen
        data={data}
        state={gameState}
        muted={muted}
        reducedMotion={reducedMotion}
        toastMessage={toast}
        saveFailureMessage={
          saveFailure && saveFailure.firmId === activeFirmId
            ? SAVE_FAILURE_NOTICE
            : null
        }
        pulseTick={pulseTick}
        hasActiveOverlay={hasActiveOverlay}
        onAdvanceCalendar={handleAdvanceCalendar}
        onChangeStepMode={handleChangeStepMode}
        onToggleMute={handleToggleMute}
        onOpenPaper={handleOpenPaper}
        onOpenLedger={handleOpenLedger}
        onOpenEraReview={() => setActiveFolio({ kind: "eraReview" })}
        onOpenTrade={handleOpenTrade}
        onOpenClients={handleOpenClients}
        onOpenCircle={handleOpenCircle}
        onOpenRivals={handleOpenRivals}
        onOpenNewIssues={handleOpenNewIssues}
        onOpenTray={handleOpenTray}
        onOpenTicker={handleOpenTicker}
        onOpenCatalog={handleOpenCatalog}
        onOpenAssistant={handleOpenAssistant}
        onOpenEncyclopedia={handleOpenEncyclopedia}
        onOpenSettings={() => setSettingsOpen(true)}
        onSaveAndQuit={handleSaveAndQuit}
        onQuitWithoutSaving={handleQuitWithoutSaving}
      />

      {settingsSurface}

      {/* Tier 2 Framed Desk Folios */}
      {activeFolio?.kind === "ledger" && (
        <LedgerModal
          data={data}
          state={gameState}
          drawerOpen={drawerOpen}
          onTradeCompany={(companyID) =>
            setActiveFolio({ kind: "trade", companyID })
          }
          onAdvanceCalendar={handleAdvanceCalendar}
          onChangeStepMode={handleChangeStepMode}
          onOpenEncyclopedia={handleOpenEncyclopedia}
          onOpenEraReview={() => setActiveFolio({ kind: "eraReview" })}
          onCarryOn={handleCarryOn}
          onBeginAgain={handleBeginAgain}
          onElectCapitalStandard={handleElectCapitalStandard}
          onHireBroker={handleHireBroker}
          onMeetBrokerDemand={handleMeetBrokerDemand}
          onRefuseBrokerDemand={handleRefuseBrokerDemand}
          onTrainBroker={handleTrainBroker}
          onSeatKeyClient={handleSeatKeyClient}
          onSeatPooled={handleSeatPooled}
          onSetBrokerFirmBookAssignment={handleSetBrokerFirmBookAssignment}
          onPostBookkeepingCorrection={handlePostBookkeepingCorrection}
          onOpenCircle={handleOpenCircle}
          onOpenRivals={handleOpenRivals}
          onTourPortfolioOpened={handleTourPortfolioOpened}
          onClose={handleCloseLedger}
        />
      )}

      {activeFolio?.kind === "eraReview" && (
        <EraReviewModal
          data={data}
          state={gameState}
          drawerOpen={drawerOpen}
          onAdvanceCalendar={handleAdvanceCalendar}
          onChangeStepMode={handleChangeStepMode}
          onOpenEncyclopedia={handleOpenEncyclopedia}
          onClose={() => setActiveFolio(null)}
        />
      )}

      {activeFolio?.kind === "characters" && gameState.characters && (
        <CharacterLifeModal
          state={gameState}
          onConfirm={(next) => {
            setGameState(next);
            setActiveFolio(null);
            showToast("The new people of the house stand seated.");
          }}
          onClose={() => setActiveFolio(null)}
        />
      )}

      {/* The assistant's tutorial plaque (Step 13 — Character
          Life): the office placement stands over the office; the
          floor and portfolio placements stand over their folios.
          The resume offer stands on a return visit — a visit
          after the firm's first in this session. */}
      {!hasActiveOverlay && (
        <div className="pointer-events-none fixed bottom-24 left-4 z-40">
          <TourPlaque
            data={data}
            state={gameState}
            placement="office"
            resumeOfferVisit={returnVisit}
            onState={setGameState}
          />
        </div>
      )}
      {activeFolio?.kind === "trade" && (
        <div className="pointer-events-none fixed bottom-24 left-4 z-40">
          <TourPlaque
            data={data}
            state={gameState}
            placement="floor"
            resumeOfferVisit={false}
            onState={setGameState}
          />
        </div>
      )}
      {activeFolio?.kind === "ledger" && (
        <div className="pointer-events-none fixed bottom-24 left-4 z-40">
          <TourPlaque
            data={data}
            state={gameState}
            placement="portfolio"
            resumeOfferVisit={false}
            onState={setGameState}
          />
        </div>
      )}

      {activeFolio?.kind === "clients" && (
        <ClientBookModal
          data={data}
          state={gameState}
          drawerOpen={drawerOpen}
          onExecutePendingOrder={handleExecuteKeyClientPendingOrder}
          onPlaceClientTrade={handlePlaceKeyClientTrade}
          onAllocateClientOrder={handleAllocateClientOrder}
          onInstrumentCall={handleInstrumentCall}
          onOpenCircle={handleOpenCircle}
          onTradeCompany={(companyID) =>
            setActiveFolio({ kind: "trade", companyID })
          }
          onAdvanceCalendar={handleAdvanceCalendar}
          onChangeStepMode={handleChangeStepMode}
          onOpenEncyclopedia={handleOpenEncyclopedia}
          onClose={() => setActiveFolio(null)}
        />
      )}

      {activeFolio?.kind === "circle" && (
        <InnerCircleModal
          data={data}
          state={gameState}
          drawerOpen={drawerOpen}
          onMeetInvestor={handleMeetCircleInvestor}
          onDeclineInvestor={handleDeclineCircleInvestor}
          onPlaceMemberTrade={handlePlaceCircleMemberTrade}
          onAskCounsel={handleAskCircleCounsel}
          onWorkCounsel={handleWorkCircleCounsel}
          onSeatMember={handleSeatCircleMember}
          onAdvanceCalendar={handleAdvanceCalendar}
          onChangeStepMode={handleChangeStepMode}
          onOpenEncyclopedia={handleOpenEncyclopedia}
          onClose={() => setActiveFolio(null)}
        />
      )}

      {activeFolio?.kind === "rivals" && (
        <RivalsModal
          data={data}
          state={gameState}
          drawerOpen={drawerOpen}
          onAdvanceCalendar={handleAdvanceCalendar}
          onChangeStepMode={handleChangeStepMode}
          onOpenEncyclopedia={handleOpenEncyclopedia}
          onClose={() => setActiveFolio(null)}
        />
      )}

      {activeFolio?.kind === "newIssues" && (
        <NewIssuesVentureModal
          data={data}
          state={gameState}
          initialTab={activeFolio.tab}
          drawerOpen={drawerOpen}
          onDecideOffering={handleDecideOffering}
          onDecideVentureCircular={handleDecideVentureCircular}
          onDecideVentureElection={handleDecideVentureElection}
          onAdvanceCalendar={handleAdvanceCalendar}
          onChangeStepMode={handleChangeStepMode}
          onOpenEncyclopedia={handleOpenEncyclopedia}
          onClose={() => setActiveFolio(null)}
        />
      )}

      {activeFolio?.kind === "trade" && (
        <TradeModal
          data={data}
          state={gameState}
          initialCompanyId={activeFolio.companyID}
          drawerOpen={drawerOpen}
          onExecuteTrade={handleExecuteTrade}
          onSetStandingInstruction={handleSetStandingInstruction}
          onCancelStandingInstruction={handleCancelStandingInstruction}
          onInstrumentCall={handleInstrumentCall}
          onAdvanceCalendar={handleAdvanceCalendar}
          onChangeStepMode={handleChangeStepMode}
          onOpenEncyclopedia={handleOpenEncyclopedia}
          onTourCompanyChosen={handleTourCompanyChosen}
          onTourQuantitySet={handleTourQuantitySet}
          onClose={() => setActiveFolio(null)}
        />
      )}

      {activeFolio?.kind === "ticker" && (
        <StockTickerModal
          data={data}
          state={gameState}
          drawerOpen={drawerOpen}
          onTradeCompany={(companyID) =>
            setActiveFolio({ kind: "trade", companyID })
          }
          onOpenCatalog={() => setActiveFolio({ kind: "catalog" })}
          onAdvanceCalendar={handleAdvanceCalendar}
          onChangeStepMode={handleChangeStepMode}
          onOpenEncyclopedia={handleOpenEncyclopedia}
          onClose={() => setActiveFolio(null)}
        />
      )}

      {activeFolio?.kind === "catalog" && (
        <TickerCatalogModal
          data={data}
          state={gameState}
          drawerOpen={drawerOpen}
          onTakeTechNode={handleTakeTechNode}
          onReturnTechNode={handleReturnTechNode}
          onOpenTicker={() => setActiveFolio({ kind: "ticker" })}
          onAdvanceCalendar={handleAdvanceCalendar}
          onChangeStepMode={handleChangeStepMode}
          onOpenEncyclopedia={handleOpenEncyclopedia}
          onClose={() => setActiveFolio(null)}
        />
      )}

      {/* Focused Reader Modal: The Morning Paper */}
      {paperOpen && (
        <MorningPaperModal
          data={data}
          state={gameState}
          drawerOpen={drawerOpen}
          onOpenEncyclopedia={handleOpenEncyclopedia}
          onClose={() => setPaperOpen(false)}
        />
      )}

      {/* Tier 1 Contextual Side Drawers (can sit side-by-side beside any Tier 2 Folio) */}
      {activeDrawer?.kind === "tray" && (
        <DeskTrayModal
          data={data}
          state={gameState}
          hasOpenFolio={hasOpenFolioOrPaper}
          onOpenClientBook={() => {
            setActiveDrawer(null);
            handleOpenClients();
          }}
          onOpenCircle={() => {
            setActiveDrawer(null);
            handleOpenCircle();
          }}
          onOpenNewIssuesDesk={() => {
            setActiveDrawer(null);
            handleOpenNewIssues("newIssues");
          }}
          onOpenConcept={(term) => handleOpenEncyclopedia(term)}
          onClose={() => setActiveDrawer(null)}
        />
      )}

      {activeDrawer?.kind === "assistant" && (
        <AssistantDrawer
          data={data}
          state={gameState}
          hasOpenFolio={hasOpenFolioOrPaper}
          onOpenTrade={() => {
            setActiveDrawer(null);
            handleOpenTrade();
          }}
          onOpenLedger={() => {
            setActiveDrawer(null);
            handleOpenLedger();
          }}
          onOpenTray={handleOpenTray}
          onOpenCatalog={() => {
            setActiveDrawer(null);
            handleOpenCatalog();
          }}
          onOpenPaper={() => {
            setActiveDrawer(null);
            handleOpenPaper();
          }}
          onOpenCircle={() => {
            setActiveDrawer(null);
            handleOpenCircle();
          }}
          onOpenRivals={() => {
            setActiveDrawer(null);
            handleOpenRivals();
          }}
          onOpenCharacters={() => {
            setActiveDrawer(null);
            setActiveFolio({ kind: "characters" });
          }}
          onOpenConcept={(term) => handleOpenEncyclopedia(term)}
          onClose={() => setActiveDrawer(null)}
        />
      )}

      {activeDrawer?.kind === "encyclopedia" && (
        <EncyclopediaDrawer
          selectedTerm={activeDrawer.term}
          foresightMode={foresightMode}
          hasOpenFolio={hasOpenFolioOrPaper}
          onSelectTerm={(term) =>
            setActiveDrawer({ kind: "encyclopedia", term })
          }
          onClose={() => setActiveDrawer(null)}
        />
      )}
    </>
  );
};
