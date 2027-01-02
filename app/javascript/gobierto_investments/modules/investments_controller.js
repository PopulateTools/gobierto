import { createApp } from 'vue';
import { createRouter, createWebHistory } from 'vue-router';

// ESBuild does not work properly with dynamic components
import Home from '../webapp/containers/home/Home.vue';
import Project from '../webapp/containers/project/Project.vue';
import MapTour from '../webapp/components/MapTour.vue';
// const Home = () => import('../webapp/containers/home/Home.vue');
// const Project = () => import('../webapp/containers/project/Project.vue');
// const MapTour = () => import('../webapp/components/MapTour.vue');

export class InvestmentsController {
  constructor(options) {
    const selector = "investments-app";

    // Mount Vue application
    const entryPoint = document.getElementById(selector);
    if (entryPoint) {
      const htmlRouterBlock = `
        <router-view v-slot="{ Component, route }">
          <transition name="fade" mode="out-in">
            <keep-alive>
              <component :is="Component" :key="route.path"></component>
            </keep-alive>
          </transition>
        </router-view>
      `;

      entryPoint.innerHTML = htmlRouterBlock;

      const router = createRouter({
        history: createWebHistory(),
        routes: [
          { path: "/inversiones", name: "home", component: Home },
          { path: "/inversiones/proyectos/:id", name: "project", component: Project },
          { path: "/inversiones/tour-virtual", name: "tourVirtual", component: MapTour }
        ],
        scrollBehavior() {
          const element = document.getElementById(selector);
          window.scrollTo({ top: element.offsetTop, behavior: "smooth" });
        }
      });

      const baseTitle = document.title;
      // Project.vue adds the name of the project
      router.afterEach(() => {
        document.title = baseTitle;
      });

      createApp({ data: () => ({ ...options, baseTitle }) })
        .use(router)
        .mount(entryPoint);
    }
  }
}
