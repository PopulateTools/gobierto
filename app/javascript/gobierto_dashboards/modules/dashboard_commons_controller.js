import { createApp, h } from 'vue';

export class GobiertoDashboardCommonsController {
  constructor({ node, component, ...moreOptions } = {}) {
    this.node = node
    this.app = createApp({ data: () => moreOptions, render: () => h(component) });
  }

  mount() {
    this.app.mount(this.node)
  }
}
