/**
 * "Select all" for a list: how its box looks, and what ticking it does.
 * Kept apart from the page so it can be tested without a browser.
 */

/** The box is ticked when every shown item is, half-ticked when some are. */
export function selectionState(selected, keys) {
  const on = keys.filter((k) => selected.has(k)).length;
  return {
    checked: keys.length > 0 && on === keys.length,
    indeterminate: on > 0 && on < keys.length,
  };
}

/** Ticks (or clears) every shown item; items not shown keep their ticks. */
export function setAll(selected, keys, on) {
  for (const k of keys) {
    if (on) selected.add(k); else selected.delete(k);
  }
  return selected;
}
