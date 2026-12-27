import React, { useEffect, useRef } from "react";
import {
  Application,
  Assets,
  Container,
  Graphics,
  Sprite,
  Text,
  TextStyle,
} from "pixi.js";
import {
  ERA1_ROOM_LAYOUT,
  getHotspotById,
  type OfficeHotspotId,
  type RoomLayoutConfig,
} from "../config/roomLayouts";
import type { AssistantId } from "../engine/types";

export type { OfficeHotspotId };

interface PixiOfficeSceneProps {
  layout?: RoomLayoutConfig;
  assistantId: AssistantId;
  dateIndex: number;
  crashActive: boolean;
  transLuxOwned: boolean;
  tickerRibbonText: string;
  reducedMotion: boolean;
  hoveredHotspot: OfficeHotspotId;
  pulseTick: number;
}

interface DustMote {
  gfx: Graphics;
  x: number;
  y: number;
  vx: number;
  vy: number;
  phase: number;
  radius: number;
}

interface RainStreak {
  gfx: Graphics;
  x: number;
  y: number;
  speed: number;
  length: number;
}

export const PixiOfficeScene: React.FC<PixiOfficeSceneProps> = ({
  layout = ERA1_ROOM_LAYOUT,
  assistantId,
  dateIndex,
  crashActive,
  transLuxOwned,
  tickerRibbonText,
  reducedMotion,
  hoveredHotspot,
  pulseTick,
}) => {
  const hostRef = useRef<HTMLDivElement | null>(null);
  const stateRef = useRef({
    layout,
    assistantId,
    dateIndex,
    crashActive,
    transLuxOwned,
    tickerRibbonText,
    reducedMotion,
    hoveredHotspot,
    pulseEnergy: 0,
  });

  useEffect(() => {
    stateRef.current.layout = layout;
    stateRef.current.assistantId = assistantId;
    stateRef.current.dateIndex = dateIndex;
    stateRef.current.crashActive = crashActive;
    stateRef.current.transLuxOwned = transLuxOwned;
    stateRef.current.tickerRibbonText = tickerRibbonText;
    stateRef.current.reducedMotion = reducedMotion;
    stateRef.current.hoveredHotspot = hoveredHotspot;
  }, [
    layout,
    assistantId,
    dateIndex,
    crashActive,
    transLuxOwned,
    tickerRibbonText,
    reducedMotion,
    hoveredHotspot,
  ]);

  useEffect(() => {
    if (pulseTick > 0) {
      stateRef.current.pulseEnergy = 1;
    }
  }, [pulseTick]);

  useEffect(() => {
    const host = hostRef.current;
    if (!host) return;

    const STAGE_W = layout.stageWidth;
    const STAGE_H = layout.stageHeight;

    let destroyed = false;
    let app: Application | null = null;

    const boot = async () => {
      const pixiApp = new Application();
      await pixiApp.init({
        width: STAGE_W,
        height: STAGE_H,
        backgroundColor: 0x1c1410,
        antialias: true,
        autoDensity: true,
        resolution: Math.min(window.devicePixelRatio || 1, 2),
      });

      if (destroyed) {
        pixiApp.destroy(true, { children: true });
        return;
      }

      app = pixiApp;
      host.innerHTML = "";
      host.appendChild(pixiApp.canvas);

      // L1: Base straight-on painted office backdrop (character-free)
      const bgLayer = new Container();
      pixiApp.stage.addChild(bgLayer);

      try {
        const texture = await Assets.load(layout.basePaintingPattern);
        if (!destroyed && texture) {
          const sprite = new Sprite(texture);
          sprite.width = STAGE_W;
          sprite.height = STAGE_H;
          bgLayer.addChild(sprite);
        }
      } catch {
        const fallback = new Graphics();
        fallback.rect(0, 0, STAGE_W, STAGE_H).fill(0x1b2152);
        bgLayer.addChild(fallback);
      }

      // L0 / Storm Rain Overlay: Strictly masked to the right multi-pane Wall Street window
      const stormLayer = new Container();
      stormLayer.visible = stateRef.current.crashActive;
      pixiApp.stage.addChild(stormLayer);

      const winX = Math.round(layout.windowBounds.x * STAGE_W);
      const winY = Math.round(layout.windowBounds.y * STAGE_H);
      const winW = Math.round(layout.windowBounds.w * STAGE_W);
      const winH = Math.round(layout.windowBounds.h * STAGE_H);

      const windowStormTint = new Graphics();
      windowStormTint
        .rect(winX, winY, winW, winH)
        .fill({ color: 0x0c162e, alpha: 0.45 });
      stormLayer.addChild(windowStormTint);

      const rainMask = new Graphics();
      rainMask.rect(winX, winY, winW, winH).fill(0xffffff);
      stormLayer.addChild(rainMask);

      const rainContainer = new Container();
      rainContainer.mask = rainMask;
      stormLayer.addChild(rainContainer);

      const rainStreaks: RainStreak[] = [];
      for (let i = 0; i < 34; i++) {
        const len = 18 + (i % 4) * 7;
        const g = new Graphics();
        g.moveTo(0, 0)
          .lineTo(-5, len)
          .stroke({ color: 0xd4e4ff, width: 1.4, alpha: 0.48 });
        const x = winX + ((i * 29) % (winW + 14));
        const y = winY - 24 + ((i * 43) % (winH + 24));
        g.position.set(x, y);
        rainContainer.addChild(g);
        rainStreaks.push({
          gfx: g,
          x,
          y,
          speed: 7.0 + (i % 5) * 1.4,
          length: len,
        });
      }

      // L2: Live Brass Clock Hands on the Roman IIII wall clock
      const clockLayer = new Container();
      pixiApp.stage.addChild(clockLayer);

      const clkX = layout.clockCenter.x * STAGE_W;
      const clkY = layout.clockCenter.y * STAGE_H;
      const clkR = layout.clockCenter.radius * STAGE_W;

      const clockHands = new Graphics();
      clockLayer.addChild(clockHands);

      const drawClockHands = (minutesAngle: number, hoursAngle: number) => {
        clockHands.clear();
        // Subtle translucent cream disc over painted hands only near center hub
        clockHands
          .circle(clkX, clkY, clkR * 0.1)
          .fill({ color: 0x261d15, alpha: 0.9 });
        // Minute hand (brass-gold sweep)
        clockHands
          .moveTo(clkX, clkY)
          .lineTo(
            clkX + Math.sin(minutesAngle) * clkR * 0.56,
            clkY - Math.cos(minutesAngle) * clkR * 0.56
          )
          .stroke({ color: 0xc89a2c, width: 1.6, alpha: 0.85 });
        // Second/pulse hand
        clockHands
          .moveTo(clkX, clkY)
          .lineTo(
            clkX + Math.sin(hoursAngle) * clkR * 0.36,
            clkY - Math.cos(hoursAngle) * clkR * 0.36
          )
          .stroke({ color: 0x9e3b25, width: 1.2, alpha: 0.72 });
      };

      // L2: 1927 Trans-Lux Daylight Ticker Projector (100% invisible until purchased in 1927)
      const transLuxLayer = new Container();
      transLuxLayer.visible = stateRef.current.transLuxOwned;
      pixiApp.stage.addChild(transLuxLayer);

      const tlX = Math.round(layout.transLuxBounds.x * STAGE_W);
      const tlY = Math.round(layout.transLuxBounds.y * STAGE_H);
      const tlW = Math.round(layout.transLuxBounds.w * STAGE_W);
      const tlH = Math.round(layout.transLuxBounds.h * STAGE_H);
      const domeX = Math.round(layout.tickerDomeCenter.x * STAGE_W);
      const domeY = Math.round(layout.tickerDomeCenter.y * STAGE_H);

      const beam = new Graphics();
      beam
        .poly([
          domeX - 12,
          domeY - 34,
          domeX + 18,
          domeY - 34,
          tlX + tlW - 14,
          tlY + tlH - 4,
          tlX + 10,
          tlY + tlH - 4,
        ])
        .fill({ color: 0xf0be4f, alpha: 0.08 });
      transLuxLayer.addChild(beam);

      const screenFrame = new Graphics();
      screenFrame
        .roundRect(tlX, tlY, tlW, tlH, 6)
        .fill({ color: 0x261a10, alpha: 0.96 })
        .stroke({ color: 0xd2a636, width: 2.5 });
      screenFrame
        .roundRect(tlX + 7, tlY + 7, tlW - 14, tlH - 14, 4)
        .fill({ color: 0x3b280e, alpha: 0.96 })
        .stroke({ color: 0xf4cf6b, width: 1.2, alpha: 0.65 });
      transLuxLayer.addChild(screenFrame);

      const screenBadge = new Text({
        text: "TRANS-LUX DAYLIGHT TICKER",
        style: new TextStyle({
          fontFamily: "Source Serif 4, Georgia, serif",
          fontSize: 10,
          fontWeight: "700",
          letterSpacing: 1.6,
          fill: 0xf4cf6b,
        }),
      });
      screenBadge.position.set(tlX + 14, tlY + 10);
      transLuxLayer.addChild(screenBadge);

      const tapeMask = new Graphics();
      tapeMask.rect(tlX + 12, tlY + 25, tlW - 24, tlH - 34).fill(0xffffff);
      transLuxLayer.addChild(tapeMask);

      const tapeTextStyle = new TextStyle({
        fontFamily: "Source Serif 4, Georgia, serif",
        fontSize: 19,
        fontWeight: "700",
        fill: 0xffdf88,
        letterSpacing: 0.6,
      });

      const tapeTextA = new Text({
        text: stateRef.current.tickerRibbonText,
        style: tapeTextStyle,
      });
      tapeTextA.position.set(tlX + 18, tlY + 30);
      tapeTextA.mask = tapeMask;
      transLuxLayer.addChild(tapeTextA);

      const tapeTextB = new Text({
        text: stateRef.current.tickerRibbonText,
        style: tapeTextStyle,
      });
      tapeTextB.position.set(tlX + 18 + tapeTextA.width + 48, tlY + 30);
      tapeTextB.mask = tapeMask;
      transLuxLayer.addChild(tapeTextB);

      let lastTapeContent = stateRef.current.tickerRibbonText;

      // L3: Dynamic Standing Assistant Sprite (never baked into base room — Decision 260)
      const assistantLayer = new Container();
      pixiApp.stage.addChild(assistantLayer);

      // Clip cleanly at the top edge of the mahogany desk so the Assistant stands naturally behind it
      const deskMask = new Graphics();
      deskMask
        .rect(0, 0, STAGE_W, Math.round(layout.deskHorizonY * STAGE_H))
        .fill(0xffffff);
      assistantLayer.addChild(deskMask);

      const assistantHolder = new Container();
      assistantHolder.mask = deskMask;
      assistantLayer.addChild(assistantHolder);

      let assistantSprite: Sprite | null = null;
      const baseAssistantX = layout.assistantAnchor.x * STAGE_W;
      const baseAssistantY = layout.assistantAnchor.y * STAGE_H;
      const targetAssistantH = layout.assistantAnchor.height * STAGE_H;

      try {
        const assistTex = await Assets.load(
          `./art/assistant-${assistantId}.png`
        );
        if (!destroyed && assistTex) {
          const sp = new Sprite(assistTex);
          sp.anchor.set(0.5, 1.0);
          const scale = targetAssistantH / assistTex.height;
          sp.scale.set(scale);
          sp.position.set(baseAssistantX, baseAssistantY);
          assistantHolder.addChild(sp);
          assistantSprite = sp;
        }
      } catch {
        // Gracefully skip if sprite fails to load
      }

      // L4: Ambient lighting (Green banker's lamp + Edison ticker mechanical pulse + sunlit dust motes)
      const glowLayer = new Container();
      pixiApp.stage.addChild(glowLayer);

      const lampX = layout.lampCenter.x * STAGE_W;
      const lampY = layout.lampCenter.y * STAGE_H;
      const greenLampGlow = new Graphics();
      greenLampGlow.circle(lampX, lampY, 92).fill({ color: 0x45d393, alpha: 0.14 });
      greenLampGlow.circle(lampX, lampY, 44).fill({ color: 0xbfffdc, alpha: 0.12 });
      glowLayer.addChild(greenLampGlow);

      const tickerPulseGlow = new Graphics();
      tickerPulseGlow
        .circle(domeX, domeY, 48)
        .fill({ color: 0xf4cf6b, alpha: 0.28 });
      tickerPulseGlow.alpha = 0;
      glowLayer.addChild(tickerPulseGlow);

      // Sunlit dust motes drifting gently from the right Wall Street window
      const moteLayer = new Container();
      pixiApp.stage.addChild(moteLayer);
      const motes: DustMote[] = [];
      for (let i = 0; i < 20; i++) {
        const radius = 1.1 + (i % 3) * 0.6;
        const gfx = new Graphics();
        gfx.circle(0, 0, radius).fill({ color: 0xfae6ad, alpha: 0.34 });
        const x = 440 + ((i * 173) % 780);
        const y = 70 + ((i * 127) % 390);
        gfx.position.set(x, y);
        moteLayer.addChild(gfx);
        motes.push({
          gfx,
          x,
          y,
          vx: -0.14 - (i % 3) * 0.05,
          vy: 0.04 + (i % 3) * 0.03,
          phase: i * 0.8,
          radius,
        });
      }

      // Room-wide overcast & panic rim during Oct–Nov 1929 crash
      const crashWashLayer = new Container();
      crashWashLayer.visible = stateRef.current.crashActive;
      pixiApp.stage.addChild(crashWashLayer);

      const stormWash = new Graphics();
      stormWash
        .rect(0, 0, STAGE_W, STAGE_H)
        .fill({ color: 0x0b1228, alpha: 0.26 });
      crashWashLayer.addChild(stormWash);

      const panicRim = new Graphics();
      panicRim
        .rect(0, 0, STAGE_W, STAGE_H)
        .stroke({ color: 0x9e3b25, width: 12, alpha: 0.44 });
      crashWashLayer.addChild(panicRim);

      // L5: Warm brass hover/focus highlight over the active normalized hotspot rect
      const hoverLayer = new Graphics();
      pixiApp.stage.addChild(hoverLayer);

      let elapsed = 0;

      pixiApp.ticker.add((ticker) => {
        if (destroyed) return;
        const dt = ticker.deltaTime;
        const st = stateRef.current;
        elapsed += dt * 0.02;

        // Banker's lamp warm pulse
        if (st.reducedMotion) {
          greenLampGlow.alpha = 0.85;
        } else {
          const stormFlicker = st.crashActive
            ? Math.sin(elapsed * 19) * 0.09
            : 0;
          greenLampGlow.alpha =
            0.82 + Math.sin(elapsed * 1.7) * 0.14 + stormFlicker;
        }

        // Ticker mechanical dome pulse on calendar advance
        if (st.pulseEnergy > 0.01) {
          tickerPulseGlow.alpha = st.pulseEnergy * 0.88;
          st.pulseEnergy *= Math.pow(0.92, dt);
        } else {
          tickerPulseGlow.alpha = 0;
          st.pulseEnergy = 0;
        }

        // Dynamic standing Assistant gentle idle breathing
        if (assistantSprite) {
          if (st.reducedMotion) {
            assistantSprite.position.set(baseAssistantX, baseAssistantY);
          } else {
            assistantSprite.position.set(
              baseAssistantX,
              baseAssistantY + Math.sin(elapsed * 1.4) * 1.4
            );
          }
        }

        // Live Roman IIII clock sweep hand
        const minuteAngle =
          (st.dateIndex * 0.52 + (st.reducedMotion ? 0 : elapsed * 0.25)) %
          (Math.PI * 2);
        const secondAngle =
          (st.dateIndex * 1.2 + (st.reducedMotion ? 0 : elapsed * 1.1)) %
          (Math.PI * 2);
        drawClockHands(minuteAngle, secondAngle);

        // Sunlit dust motes
        moteLayer.visible = !st.crashActive;
        if (!st.reducedMotion && moteLayer.visible) {
          for (const m of motes) {
            m.x += m.vx * dt;
            m.y += (m.vy + Math.sin(elapsed + m.phase) * 0.04) * dt;
            if (m.x < 380) m.x = 1220;
            if (m.y > 470) m.y = 65;
            m.gfx.position.set(m.x, m.y);
            m.gfx.alpha = 0.22 + 0.2 * Math.sin(elapsed * 1.3 + m.phase);
          }
        }

        // 1927 Trans-Lux Daylight Ticker Projector (strictly hidden until owned)
        transLuxLayer.visible = st.transLuxOwned;
        if (st.transLuxOwned) {
          if (st.tickerRibbonText !== lastTapeContent) {
            lastTapeContent = st.tickerRibbonText;
            tapeTextA.text = lastTapeContent;
            tapeTextB.text = lastTapeContent;
            tapeTextA.x = tlX + 18;
            tapeTextB.x = tapeTextA.x + tapeTextA.width + 48;
          }
          if (!st.reducedMotion) {
            const speed = st.crashActive ? 1.85 : 1.05;
            tapeTextA.x -= speed * dt;
            tapeTextB.x -= speed * dt;
            const span = tapeTextA.width + 48;
            if (tapeTextA.x + tapeTextA.width < tlX + 10) {
              tapeTextA.x = tapeTextB.x + span;
            }
            if (tapeTextB.x + tapeTextB.width < tlX + 10) {
              tapeTextB.x = tapeTextA.x + span;
            }
            beam.alpha = 0.85 + Math.sin(elapsed * 3.1) * 0.14;
          } else {
            beam.alpha = 0.9;
          }
        }

        // Crash storm rain strictly masked to the right Wall Street window
        stormLayer.visible = st.crashActive;
        crashWashLayer.visible = st.crashActive;
        if (st.crashActive) {
          panicRim.alpha = st.reducedMotion
            ? 0.45
            : 0.32 + Math.abs(Math.sin(elapsed * 3.4)) * 0.3;
          if (!st.reducedMotion) {
            for (const r of rainStreaks) {
              r.x -= r.speed * 0.26 * dt;
              r.y += r.speed * dt;
              if (r.y > winY + winH + 16 || r.x < winX - 10) {
                r.x = winX + Math.random() * (winW + 18);
                r.y = winY - 24 - Math.random() * 40;
              }
              r.gfx.position.set(r.x, r.y);
            }
          }
        }

        // L5: Brass rim glow derived directly from RoomLayoutConfig normalized bounds
        hoverLayer.clear();
        if (st.hoveredHotspot) {
          const hs = getHotspotById(st.layout, st.hoveredHotspot);
          if (hs) {
            const rx = hs.x * STAGE_W;
            const ry = hs.y * STAGE_H;
            const rw = hs.w * STAGE_W;
            const rh = hs.h * STAGE_H;
            const pulseAlpha = st.reducedMotion
              ? 0.82
              : 0.72 + Math.sin(elapsed * 4.5) * 0.12;
            hoverLayer
              .roundRect(rx, ry, rw, rh, 8)
              .stroke({ color: 0xecd079, width: 2.8, alpha: pulseAlpha })
              .fill({ color: 0xc8a04a, alpha: 0.09 });
          }
        }
      });
    };

    void boot();

    return () => {
      destroyed = true;
      if (app) {
        app.destroy(true, { children: true });
        app = null;
      }
    };
  }, [layout, assistantId]);

  return <div ref={hostRef} className="pixi-layer" aria-hidden="true" />;
};

export default PixiOfficeScene;
