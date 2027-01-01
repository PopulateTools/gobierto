export const clickoutside = {
  beforeMount(el, { value: handler }) {
    el.clickOutsideEvent = (event) => {
      if (!(el === event.target || el.contains(event.target))) {
        handler(event);
      }
    };
    document.body.addEventListener('click', el.clickOutsideEvent)
  },
  unmounted(el) { document.body.removeEventListener('click', el.clickOutsideEvent) },
  stopProp(event) { event.stopPropagation() }
}

export const VueDirectivesMixin = {
  directives: {
    clickoutside
  }
}
