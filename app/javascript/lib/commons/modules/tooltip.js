/**
 * Tooltip with the title of the elements that have one of these classes. The
 * title can have HTML, and the class sets the side of the element it appears on
 */
const SIDES = {
  "tipsit": "top",
  "tooltiped": "top",
  "tipsit-n": "bottom",
  "tipsit-w": "right",
  "tipsit-e": "left",
  "tipsit-treemap": "auto"
};

// Names of the styles in _comp-tipsy.scss, which are of the arrow and not of the tooltip
const ARROWS = { top: "s", bottom: "n", right: "w", left: "e" };

const SELECTOR = Object.keys(SIDES).map(name => `.${name}`).join(",");

function getSide(element) {
  const side = SIDES[Object.keys(SIDES).find(name => element.classList.contains(name))];
  if (side !== "auto") return side;

  return element.getBoundingClientRect().top > window.innerHeight / 2 ? "top" : "bottom";
}

function getPosition(element, $tooltip, side) {
  const { top, left } = $(element).offset();
  const { offsetWidth: width, offsetHeight: height } = element;
  const tooltipWidth = $tooltip[0].offsetWidth;
  const tooltipHeight = $tooltip[0].offsetHeight;

  const centered = { top: top + (height - tooltipHeight) / 2, left: left + (width - tooltipWidth) / 2 };

  return {
    top: { top: top - tooltipHeight, left: centered.left },
    bottom: { top: top + height, left: centered.left },
    right: { top: centered.top, left: left + width },
    left: { top: centered.top, left: left - tooltipWidth }
  }[side];
}

// Only one element has its tooltip open
let active = null;

export function hideTooltip() {
  if (!active) return;

  const { element, title, $tooltip } = active;
  active = null;
  $tooltip.remove();
  if (!element.hasAttribute("title")) element.setAttribute("title", title);
}

function showTooltip(element, title) {
  hideTooltip();

  const side = getSide(element);
  const arrow = ARROWS[side];
  const $tooltip = $("<div>")
    .addClass(`tipsy tipsy-${arrow}`)
    .append($("<div>").addClass(`tipsy-arrow tipsy-arrow-${arrow}`), $("<div>").addClass("tipsy-inner").html(title))
    .css({ top: 0, left: 0 })
    .prependTo(document.body);

  $tooltip.css(getPosition(element, $tooltip, side));

  // Without the title, the browser does not show its own tooltip over this one
  element.removeAttribute("title");
  active = { element, title, $tooltip };
}

$(document)
  .on("mouseenter", SELECTOR, function() {
    const title = this.getAttribute("title");
    if (title) showTooltip(this, title);
  })
  .on("mouseleave", SELECTOR, function() {
    if (active && active.element === this) hideTooltip();
  })
  .on("turbolinks:before-cache", hideTooltip);
