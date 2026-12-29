import { useEffect, useRef } from "react";

/**
 * The modal surfaces' one focus discipline (Decision 106's
 * accessibility settlements, completed by the bug sweep of
 * Dec 28, 2026): while a dialog stands open, focus moves into
 * it at its opening; Tab and Shift+Tab travel within it and
 * never out into the live office behind it; and when it
 * closes, focus returns to the door that opened it. Every
 * surface that declares itself a modal (aria-modal="true")
 * keeps this discipline through this one hook, so no surface
 * keeps its own half of it.
 */

const FOCUSABLE_SELECTOR =
  'a[href], button:not([disabled]), input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])';

export function useDialogFocus<T extends HTMLElement>() {
  const ref = useRef<T | null>(null);

  useEffect(() => {
    const node = ref.current;
    if (!node) return;
    const opener =
      document.activeElement instanceof HTMLElement
        ? document.activeElement
        : null;
    const focusableWithin = (): HTMLElement[] =>
      Array.from(node.querySelectorAll<HTMLElement>(FOCUSABLE_SELECTOR)).filter(
        (el) => el.offsetParent !== null || el === document.activeElement
      );
    const first = focusableWithin()[0];
    if (first) {
      first.focus();
    } else {
      node.focus();
    }
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key !== "Tab") return;
      const items = focusableWithin();
      if (items.length === 0) {
        event.preventDefault();
        return;
      }
      const firstItem = items[0]!;
      const lastItem = items[items.length - 1]!;
      if (event.shiftKey && document.activeElement === firstItem) {
        event.preventDefault();
        lastItem.focus();
      } else if (!event.shiftKey && document.activeElement === lastItem) {
        event.preventDefault();
        firstItem.focus();
      }
    };
    node.addEventListener("keydown", onKeyDown);
    return () => {
      node.removeEventListener("keydown", onKeyDown);
      if (opener && document.contains(opener)) {
        opener.focus();
      }
    };
  }, []);

  return ref;
}
