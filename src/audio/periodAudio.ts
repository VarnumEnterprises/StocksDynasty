/**
 * Pure Web Audio API synthesized period sound effects for Era 1 (1926–1936).
 * Requires zero external audio assets and respects explicit mute state.
 */

class PeriodAudioEngine {
  private ctx: AudioContext | null = null;
  private muted = false;
  private stormGain: GainNode | null = null;
  private stormSource: AudioBufferSourceNode | null = null;

  public isMuted(): boolean {
    return this.muted;
  }

  public setMuted(muted: boolean): void {
    this.muted = muted;
    if (this.stormGain && this.ctx) {
      this.stormGain.gain.setTargetAtTime(
        muted ? 0 : 0.045,
        this.ctx.currentTime,
        0.15
      );
    }
  }

  private ensureContext(): AudioContext | null {
    if (this.muted) return null;
    if (typeof window === "undefined") return null;
    const Ctor =
      window.AudioContext ||
      (window as unknown as { webkitAudioContext?: typeof AudioContext })
        .webkitAudioContext;
    if (!Ctor) return null;
    if (!this.ctx) {
      this.ctx = new Ctor();
    }
    if (this.ctx.state === "suspended") {
      void this.ctx.resume();
    }
    return this.ctx;
  }

  /** Crisp brass ticker mechanical clatter on week advance */
  public playTickerClatter(urgent = false): void {
    const ctx = this.ensureContext();
    if (!ctx) return;

    const clicks = urgent ? 9 : 5;
    const spacing = urgent ? 0.042 : 0.06;
    const now = ctx.currentTime;

    for (let i = 0; i < clicks; i++) {
      const t = now + i * spacing;
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.type = "triangle";
      osc.frequency.setValueAtTime(
        (urgent ? 1280 : 960) + (i % 3) * 140,
        t
      );
      osc.frequency.exponentialRampToValueAtTime(320, t + 0.025);

      gain.gain.setValueAtTime(0.0001, t);
      gain.gain.linearRampToValueAtTime(urgent ? 0.09 : 0.06, t + 0.004);
      gain.gain.exponentialRampToValueAtTime(0.0001, t + 0.032);

      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start(t);
      osc.stop(t + 0.035);
    }
  }

  /** Calendar sheet tear + subtle brass click */
  public playCalendarTurn(): void {
    const ctx = this.ensureContext();
    if (!ctx) return;
    const now = ctx.currentTime;

    const bufferSize = Math.floor(ctx.sampleRate * 0.14);
    const buffer = ctx.createBuffer(1, bufferSize, ctx.sampleRate);
    const data = buffer.getChannelData(0);
    for (let i = 0; i < bufferSize; i++) {
      const env = Math.sin((i / bufferSize) * Math.PI);
      data[i] = (Math.random() * 2 - 1) * env * 0.45;
    }

    const noise = ctx.createBufferSource();
    noise.buffer = buffer;

    const filter = ctx.createBiquadFilter();
    filter.type = "bandpass";
    filter.frequency.setValueAtTime(2200, now);
    filter.Q.setValueAtTime(1.4, now);

    const gain = ctx.createGain();
    gain.gain.setValueAtTime(0.09, now);
    gain.gain.exponentialRampToValueAtTime(0.001, now + 0.14);

    noise.connect(filter);
    filter.connect(gain);
    gain.connect(ctx.destination);
    noise.start(now);
  }

  /** Newspaper broadsheet rustle */
  public playPaperFold(): void {
    const ctx = this.ensureContext();
    if (!ctx) return;
    const now = ctx.currentTime;

    const bufferSize = Math.floor(ctx.sampleRate * 0.18);
    const buffer = ctx.createBuffer(1, bufferSize, ctx.sampleRate);
    const data = buffer.getChannelData(0);
    for (let i = 0; i < bufferSize; i++) {
      const p = i / bufferSize;
      const env = Math.pow(1 - p, 1.5);
      data[i] = (Math.random() * 2 - 1) * env * 0.38;
    }

    const src = ctx.createBufferSource();
    src.buffer = buffer;

    const filter = ctx.createBiquadFilter();
    filter.type = "highpass";
    filter.frequency.setValueAtTime(1100, now);

    const gain = ctx.createGain();
    gain.gain.setValueAtTime(0.075, now);
    gain.gain.exponentialRampToValueAtTime(0.001, now + 0.18);

    src.connect(filter);
    filter.connect(gain);
    gain.connect(ctx.destination);
    src.start(now);
  }

  /** Crisp ink-stamp + brass confirmation chime on trade settlement */
  public playTradeStamp(): void {
    const ctx = this.ensureContext();
    if (!ctx) return;
    const now = ctx.currentTime;

    // Low wooden stamp thud
    const thud = ctx.createOscillator();
    const thudGain = ctx.createGain();
    thud.type = "sine";
    thud.frequency.setValueAtTime(185, now);
    thud.frequency.exponentialRampToValueAtTime(68, now + 0.07);
    thudGain.gain.setValueAtTime(0.14, now);
    thudGain.gain.exponentialRampToValueAtTime(0.001, now + 0.08);
    thud.connect(thudGain);
    thudGain.connect(ctx.destination);
    thud.start(now);
    thud.stop(now + 0.09);

    // Subtle brass harmonic ding
    const ding = ctx.createOscillator();
    const dingGain = ctx.createGain();
    ding.type = "sine";
    ding.frequency.setValueAtTime(880, now + 0.04);
    dingGain.gain.setValueAtTime(0.045, now + 0.04);
    dingGain.gain.exponentialRampToValueAtTime(0.0005, now + 0.28);
    ding.connect(dingGain);
    dingGain.connect(ctx.destination);
    ding.start(now + 0.04);
    ding.stop(now + 0.3);
  }

  /** Urgent exchange bell struck during October–November 1929 Panic */
  public playPanicBell(): void {
    const ctx = this.ensureContext();
    if (!ctx) return;
    const now = ctx.currentTime;

    for (let strike = 0; strike < 3; strike++) {
      const t = now + strike * 0.22;
      const osc1 = ctx.createOscillator();
      const osc2 = ctx.createOscillator();
      const gain = ctx.createGain();
      osc1.type = "sine";
      osc2.type = "triangle";
      osc1.frequency.setValueAtTime(740, t);
      osc2.frequency.setValueAtTime(1485, t);
      gain.gain.setValueAtTime(0.09, t);
      gain.gain.exponentialRampToValueAtTime(0.0008, t + 0.35);

      osc1.connect(gain);
      osc2.connect(gain);
      gain.connect(ctx.destination);
      osc1.start(t);
      osc2.start(t);
      osc1.stop(t + 0.36);
      osc2.stop(t + 0.36);
    }
  }

  /** Soft distant rain ambience during the October–November 1929 Crash */
  public setCrashStormAmbience(active: boolean): void {
    if (!active) {
      if (this.stormSource) {
        try {
          this.stormSource.stop();
        } catch {
          // Already stopped
        }
        this.stormSource.disconnect();
        this.stormSource = null;
      }
      if (this.stormGain) {
        this.stormGain.disconnect();
        this.stormGain = null;
      }
      return;
    }

    if (this.stormSource) return;
    const ctx = this.ensureContext();
    if (!ctx) return;

    const seconds = 2;
    const bufferSize = ctx.sampleRate * seconds;
    const buffer = ctx.createBuffer(1, bufferSize, ctx.sampleRate);
    const data = buffer.getChannelData(0);
    let last = 0;
    for (let i = 0; i < bufferSize; i++) {
      const white = Math.random() * 2 - 1;
      last = (last + 0.04 * white) / 1.04;
      data[i] = last * 2.2;
    }

    const src = ctx.createBufferSource();
    src.buffer = buffer;
    src.loop = true;

    const filter = ctx.createBiquadFilter();
    filter.type = "lowpass";
    filter.frequency.setValueAtTime(680, ctx.currentTime);

    const gain = ctx.createGain();
    gain.gain.setValueAtTime(this.muted ? 0 : 0.04, ctx.currentTime);

    src.connect(filter);
    filter.connect(gain);
    gain.connect(ctx.destination);
    src.start();

    this.stormSource = src;
    this.stormGain = gain;
  }
}

export const periodAudio = new PeriodAudioEngine();
