import React from "react";

interface SideDrawerShellProps {
  title: string;
  subtitle: string;
  titleId: string;
  accent?: "navy" | "green" | "brass";
  hasOpenFolio?: boolean;
  onClose: () => void;
  children: React.ReactNode;
}

export const SideDrawerShell: React.FC<SideDrawerShellProps> = ({
  title,
  subtitle,
  titleId,
  accent = "navy",
  hasOpenFolio = false,
  onClose,
  children,
}) => {
  return (
    <aside
      className={`tier1-drawer-layer ${hasOpenFolio ? "paired-with-folio" : ""}`}
      role="dialog"
      aria-modal="false"
      aria-labelledby={titleId}
    >
      {!hasOpenFolio && (
        <div
          className="tier1-drawer-scrim"
          aria-hidden="true"
          onClick={onClose}
        />
      )}
      <div className={`tier1-drawer accent-${accent}`}>
        <header className="tier1-drawer-header">
          <div className="tier1-drawer-title-group">
            <h2 id={titleId}>{title}</h2>
            <div className="tier1-drawer-subtitle">{subtitle}</div>
          </div>
          <button
            type="button"
            className="modal-close-btn"
            onClick={onClose}
          >
            Close (Esc)
          </button>
        </header>
        <div className="tier1-drawer-body">{children}</div>
      </div>
    </aside>
  );
};
