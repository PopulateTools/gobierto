// jsGrid has had no releases since 2016, and calls three functions that
// jQuery 4 does not have
Object.assign(window.jQuery, {
  isArray: Array.isArray,
  isFunction: value => typeof value === "function",
  isNumeric: value => ["number", "string"].includes(typeof value) && !isNaN(value - parseFloat(value))
})
