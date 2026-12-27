import React from "react";
import type { BrokerAppearance } from "../engine/types";

const SKIN_PALETTE: Record<
  BrokerAppearance["skinTone"],
  { fill: string; shade: string }
> = {
  ivory: { fill: "#F1D2B6", shade: "#D7B08E" },
  warm: { fill: "#D9A77A", shade: "#B98457" },
  bronze: { fill: "#A67048", shade: "#845331" },
  deep: { fill: "#6B4229", shade: "#4E2E1B" },
};

const HAIR_PALETTE: Record<BrokerAppearance["hairColor"], string> = {
  espresso: "#2F1E14",
  chestnut: "#6A3B22",
  silver: "#B5B9C2",
  raven: "#151720",
  blond: "#D9A441",
  red: "#9E3B25",
};

const SUIT_PALETTE: Record<
  BrokerAppearance["suitColor"],
  { jacket: string; lapel: string; vest: string }
> = {
  navy: { jacket: "#121758", lapel: "#1E267A", vest: "#1B225F" },
  charcoal: { jacket: "#282C36", lapel: "#3A404E", vest: "#323744" },
  forest: { jacket: "#183F38", lapel: "#24584E", vest: "#1D4A42" },
};

interface BrokerPortraitProps {
  appearance: BrokerAppearance;
  mood?: "calm" | "worried" | "triumph";
  size?: number;
  className?: string;
  framed?: boolean;
  label?: string;
}

export const BrokerPortrait: React.FC<BrokerPortraitProps> = ({
  appearance,
  mood = "calm",
  size = 140,
  className = "",
  framed = true,
  label = "Head Broker Portrait",
}) => {
  const skin = SKIN_PALETTE[appearance.skinTone];
  const hair = HAIR_PALETTE[appearance.hairColor];
  const suit = SUIT_PALETTE[appearance.suitColor];

  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 160 160"
      role="img"
      aria-label={label}
      className={className}
    >
      {framed && (
        <>
          <rect
            x="3"
            y="3"
            width="154"
            height="154"
            rx="12"
            fill="#1B204B"
            stroke="#D2A636"
            strokeWidth="3.5"
          />
          <rect
            x="9"
            y="9"
            width="142"
            height="142"
            rx="8"
            fill="#F4EBDD"
            fillOpacity="0.1"
            stroke="#D2A636"
            strokeOpacity="0.45"
            strokeWidth="1"
          />
        </>
      )}

      {/* Subtle period radial halo */}
      <circle cx="80" cy="76" r="56" fill="#D2A636" fillOpacity="0.1" />

      {/* Shoulders & Suit Jacket */}
      <path
        d="M24 154 C26 119 48 106 80 106 C112 106 134 119 136 154 Z"
        fill={suit.jacket}
      />
      {/* Waistcoat */}
      <path d="M62 108 L80 144 L98 108 Z" fill={suit.vest} />
      {/* Starched Cream Collar & Shirt Front */}
      <path d="M68 104 L80 132 L92 104 Z" fill="#F4EBDD" />
      <path d="M66 102 L77 118 L73 102 Z" fill="#FFF9EF" />
      <path d="M94 102 L83 118 L87 102 Z" fill="#FFF9EF" />
      {/* Suit Lapels */}
      <path d="M64 107 L78 138 L54 128 Z" fill={suit.lapel} />
      <path d="M96 107 L82 138 L106 128 Z" fill={suit.lapel} />
      {/* Brass Pocket Watch Chain */}
      <path
        d="M52 139 Q66 146 80 141 Q94 146 108 139"
        fill="none"
        stroke="#D2A636"
        strokeWidth="2"
        strokeLinecap="round"
      />
      <circle cx="80" cy="141" r="2.6" fill="#D2A636" />

      {/* Neckwear / Accent */}
      {appearance.accent === "bowtie" && (
        <g>
          <polygon points="71,111 80,115 71,119" fill="#A6423A" />
          <polygon points="89,111 80,115 89,119" fill="#A6423A" />
          <circle cx="80" cy="115" r="2.6" fill="#D2A636" />
        </g>
      )}
      {appearance.accent === "cravat" && (
        <g>
          <path d="M75 111 L85 111 L83 132 L80 136 L77 132 Z" fill="#D2A636" />
          <circle cx="80" cy="119" r="2.3" fill="#121758" />
        </g>
      )}
      {appearance.accent === "pearl" && (
        <g fill="#FBF5E8" stroke="#D2A636" strokeWidth="0.6">
          <circle cx="67" cy="111" r="2.6" />
          <circle cx="72" cy="115" r="2.6" />
          <circle cx="77" cy="117" r="2.6" />
          <circle cx="83" cy="117" r="2.6" />
          <circle cx="88" cy="115" r="2.6" />
          <circle cx="93" cy="111" r="2.6" />
        </g>
      )}

      {/* Neck */}
      <rect x="71" y="92" width="18" height="16" rx="5" fill={skin.shade} />

      {/* Back Hair Layer for Bob & Waves */}
      {appearance.hairStyle === "bob" && (
        <path
          d="M44 62 C44 36 116 36 116 62 L117 94 C112 100 105 100 102 95 L58 95 C55 100 48 100 43 94 Z"
          fill={hair}
        />
      )}
      {appearance.hairStyle === "waves" && (
        <path
          d="M44 64 C42 36 118 36 116 64 C119 76 115 88 111 94 L49 94 C45 88 41 76 44 64 Z"
          fill={hair}
        />
      )}

      {/* Ears */}
      <ellipse cx="52" cy="72" rx="4.5" ry="7" fill={skin.shade} />
      <ellipse cx="108" cy="72" rx="4.5" ry="7" fill={skin.shade} />

      {/* Head */}
      <ellipse cx="80" cy="69" rx="27" ry="31" fill={skin.fill} />
      {/* Subtle Cheekbone Shading */}
      <path
        d="M55 78 Q80 103 105 78 Q97 99 80 100 Q63 99 55 78 Z"
        fill={skin.shade}
        fillOpacity="0.32"
      />

      {/* Front Hair Layer */}
      {appearance.hairStyle === "parted" && (
        <path
          d="M51 64 C50 40 68 33 84 35 C101 37 110 47 109 64 C104 54 95 49 74 51 C66 52 57 56 51 64 Z"
          fill={hair}
        />
      )}
      {appearance.hairStyle === "slick" && (
        <path
          d="M52 63 C52 38 108 38 108 63 C103 48 92 44 80 44 C68 44 57 48 52 63 Z"
          fill={hair}
        />
      )}
      {appearance.hairStyle === "bob" && (
        <path
          d="M50 66 C52 40 108 40 110 66 C103 53 90 48 76 50 C64 52 56 57 50 66 Z"
          fill={hair}
        />
      )}
      {appearance.hairStyle === "waves" && (
        <path
          d="M50 64 C51 39 109 39 110 64 C101 55 93 52 84 55 C76 57 67 51 50 64 Z"
          fill={hair}
        />
      )}

      {/* Brows */}
      {mood === "worried" ? (
        <>
          <path
            d="M62 62 Q68 58 74 61"
            stroke={hair}
            strokeWidth="2.4"
            fill="none"
            strokeLinecap="round"
          />
          <path
            d="M86 61 Q92 58 98 62"
            stroke={hair}
            strokeWidth="2.4"
            fill="none"
            strokeLinecap="round"
          />
        </>
      ) : (
        <>
          <path
            d="M62 60 Q68 57 74 60"
            stroke={hair}
            strokeWidth="2.4"
            fill="none"
            strokeLinecap="round"
          />
          <path
            d="M86 60 Q92 57 98 60"
            stroke={hair}
            strokeWidth="2.4"
            fill="none"
            strokeLinecap="round"
          />
        </>
      )}

      {/* Eyes */}
      <circle cx="68" cy="68" r="2.7" fill="#1A1A24" />
      <circle cx="92" cy="68" r="2.7" fill="#1A1A24" />
      <circle cx="69" cy="67" r="0.9" fill="#FFFFFF" />
      <circle cx="93" cy="67" r="0.9" fill="#FFFFFF" />

      {/* Nose */}
      <path
        d="M80 68 L78 78 Q80 80 83 78"
        fill="none"
        stroke={skin.shade}
        strokeWidth="2"
        strokeLinecap="round"
      />

      {/* Mustache Accent */}
      {appearance.accent === "mustache" && (
        <path
          d="M68 84 Q74 80 80 83 Q86 80 92 84 Q86 87 80 85 Q74 87 68 84 Z"
          fill={hair}
        />
      )}

      {/* Mouth */}
      {mood === "worried" ? (
        <path
          d="M73 89 Q80 85 87 89"
          fill="none"
          stroke="#5E352B"
          strokeWidth="2.2"
          strokeLinecap="round"
        />
      ) : mood === "triumph" ? (
        <path
          d="M71 86 Q80 94 89 86"
          fill="none"
          stroke="#5E352B"
          strokeWidth="2.3"
          strokeLinecap="round"
        />
      ) : (
        <path
          d="M73 87 Q80 91 87 87"
          fill="none"
          stroke="#5E352B"
          strokeWidth="2.2"
          strokeLinecap="round"
        />
      )}

      {/* Eyewear */}
      {appearance.eyewear === "round" && (
        <g stroke="#D2A636" strokeWidth="2.1" fill="#FFFFFF" fillOpacity="0.12">
          <circle cx="68" cy="68" r="8.5" />
          <circle cx="92" cy="68" r="8.5" />
          <line x1="76.5" y1="68" x2="83.5" y2="68" />
          <line x1="59.5" y1="68" x2="53" y2="67" />
          <line x1="100.5" y1="68" x2="107" y2="67" />
        </g>
      )}
      {appearance.eyewear === "pince" && (
        <g stroke="#D2A636" strokeWidth="1.9" fill="#FFFFFF" fillOpacity="0.12">
          <ellipse cx="68" cy="68" rx="8" ry="6.5" />
          <ellipse cx="92" cy="68" rx="8" ry="6.5" />
          <path d="M76 67 Q80 63 84 67" fill="none" />
          <path
            d="M100 70 Q106 86 101 102"
            fill="none"
            strokeWidth="1.2"
            strokeDasharray="2 2"
          />
        </g>
      )}
    </svg>
  );
};
