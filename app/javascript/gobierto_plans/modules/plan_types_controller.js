import { createApp } from 'vue';
import { createRouter } from '../webapp/lib/router';

export class GobiertoPlansController {
  constructor(options = {}) {
    const selector = "gobierto-planification";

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

      const { dataset: { baseurl, dashboards, ...attrs } } = entryPoint
      const router = createRouter({ dashboards: dashboards === 'true' })

      // https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/String/match#Using_named_capturing_groups
      const { groups: { slug, year } = {} } = baseurl.match(/planes\/(?<slug>.*)\/(?<year>.*)/)
      router.beforeEach(({ name, params, query, hash }) => {
        // add slug & year to the $route.params from the baseurl, if they come empty
        if (!params.slug || !params.year) return { name, params: { ...params, slug, year }, query, hash }
      })

      createApp({ data: () => ({ ...options, ...attrs, baseurl, dashboards: dashboards === 'true' }) })
        .use(router)
        .mount(entryPoint);
    }
  }
}
