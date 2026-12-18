import { test } from 'node:test';
import assert from 'node:assert/strict';
import { selectionState, setAll } from '../src/select.mjs';

test('select all ticks every shown item and clears them again', () => {
  const sel = new Set(['other']);
  setAll(sel, ['a', 'b', 'c'], true);
  assert.deepEqual([...sel].sort(), ['a', 'b', 'c', 'other']);
  assert.deepEqual(selectionState(sel, ['a', 'b', 'c']), { checked: true, indeterminate: false });
  setAll(sel, ['a', 'b', 'c'], false);
  // An item ticked outside the shown list is left alone.
  assert.deepEqual([...sel], ['other']);
});

test('the box is half-ticked when only some are ticked', () => {
  assert.deepEqual(selectionState(new Set(['a']), ['a', 'b']), { checked: false, indeterminate: true });
  assert.deepEqual(selectionState(new Set(), ['a', 'b']), { checked: false, indeterminate: false });
  assert.deepEqual(selectionState(new Set(['a']), []), { checked: false, indeterminate: false });
});
