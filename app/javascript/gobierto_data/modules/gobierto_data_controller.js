import { createApp } from 'vue';
import { router } from '../lib/router';
import 'codemirror/lib/codemirror.css';

export class GobiertoDataController {
  constructor(options) {
    const selector = "gobierto-datos-app";

    // Mount Vue application
    const entryPoint = document.getElementById(selector);
    if (entryPoint) {
      const htmlRouterBlock = `
      <router-view v-slot="{ Component }">
        <keep-alive>
          <component :is="Component"></component>
        </keep-alive>
      </router-view>
      `;

      entryPoint.innerHTML = htmlRouterBlock;

      createApp({ data: () => options })
        .use(router)
        .mount(entryPoint);
    }
  }
}
