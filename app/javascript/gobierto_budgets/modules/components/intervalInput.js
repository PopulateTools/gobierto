/**
 * Text input for an interval of integers: "23 - 40000", "23 - " or " - 40000".
 *
 * The separator is always in the input and only integers are accepted around
 * it. Its spaces tell it apart from a minus sign: "-50 - -10".
 */
const SEPARATOR = " - ";

const onlyDigits = text => text.replace(/\D/g, "");

// Digits with an optional minus sign at the beginning
const toLimit = text => text.replace(/[^\d-]/g, "").replace(/(?!^)-/g, "");

/**
 * Returns the value and the caret that the input must have after an edition
 *
 * @param {String} previous value before the edition, always with the separator
 * @param {String} text value that the edition has left in the input
 * @param {Number} caret position of the caret in that text
 */
export function maskInterval(previous, text, caret) {
  const [from, to] = previous.split(SEPARATOR);
  const toStart = from.length + SEPARATOR.length;

  caret = text.slice(0, caret).replace(/[^\d\s-]/g, "").length;
  text = text.replace(/[^\d\s-]/g, "");

  if (text === previous) return { value: previous, caret };

  // What is typed inside the separator goes to the closest limit
  const typedAt = caret - (text.length - previous.length);
  if (typedAt < caret && typedAt > from.length && typedAt < toStart) {
    const typed = text.slice(typedAt, caret);
    const limitAt = typedAt === from.length + 1 ? from.length : toStart;

    text = previous.slice(0, limitAt) + typed + previous.slice(limitAt);
    caret = limitAt + typed.length;
  }

  // The upper limit has changed
  if (text.startsWith(from + SEPARATOR)) {
    return {
      value: from + SEPARATOR + toLimit(text.slice(toStart)),
      caret: toStart + toLimit(text.slice(toStart, caret)).length
    };
  }

  const isLowerLimit = text.endsWith(SEPARATOR + to);
  const isDeletion = text !== "" && previous.startsWith(text.slice(0, caret)) && previous.endsWith(text.slice(caret));

  // Only the separator was deleted: keep it and move the caret to its other side
  if (!isLowerLimit && isDeletion && onlyDigits(text) === onlyDigits(previous)) {
    return { value: previous, caret: caret > from.length ? from.length : toStart };
  }

  // The lower limit, or the whole text, has changed
  const lower = isLowerLimit ? text.slice(0, -(SEPARATOR + to).length) : text;
  const upper = isLowerLimit ? to : "";

  // A dash after a number, or before a space, is the separator and not a sign
  const [, newFrom, newTo] = lower.match(/^\s*(-?\d+)\s*-(.*)$/) || lower.match(/^\s*()-\s(.*)$/) || [];
  if (newFrom !== undefined) {
    return {
      value: newFrom + SEPARATOR + (toLimit(newTo) || upper),
      caret: (newFrom + SEPARATOR + toLimit(newTo)).length
    };
  }

  return { value: toLimit(lower) + SEPARATOR + upper, caret: toLimit(lower.slice(0, caret)).length };
}

/**
 * Returns the limits of the interval, or undefined if it has none.
 * A missing limit leaves its end of the interval open
 */
export function parseInterval(text) {
  const [from, to] = text.split(SEPARATOR).map(limit => /\d/.test(limit) ? Number(limit) : undefined);

  return from === undefined && to === undefined ? undefined : { from, to };
}

export function isInInterval(value, { from = -Infinity, to = Infinity }) {
  return value >= from && value <= to;
}

export function createIntervalInput() {
  let previous = SEPARATOR;

  return $("<input>").attr("type", "text").val(SEPARATOR).on("input", function() {
    const { value, caret } = maskInterval(previous, this.value, this.selectionStart);

    previous = value;
    if (this.value !== value) {
      this.value = value;
      this.setSelectionRange(caret, caret);
    }
  });
}
