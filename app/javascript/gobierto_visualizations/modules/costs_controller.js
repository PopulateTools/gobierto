import { createApp, nextTick } from 'vue';
import { createRouter, createWebHistory } from 'vue-router';
import { costCoverage, getRemoteData } from '../webapp/lib/utils';
import { EventBus } from '../webapp/lib/mixins/event_bus';

// ESBuild does not work properly with dynamic components
import Home from '../webapp/containers/costs/Home.vue';
import TableFirstLevel from '../webapp/containers/costs/table/TableFirstLevel.vue';
import TableSecondLevel from '../webapp/containers/costs/table/TableSecondLevel.vue';
import TableItem from '../webapp/containers/costs/table/TableItem.vue';
// const Home = () => import('../webapp/containers/costs/Home.vue');
// const TableFirstLevel = () => import('../webapp/containers/costs/table/TableFirstLevel.vue');
// const TableSecondLevel = () => import('../webapp/containers/costs/table/TableSecondLevel.vue');
// const TableItem = () => import('../webapp/containers/costs/table/TableItem.vue');

export class CostsController {
  constructor(options) {
    this.charts = {};

    const selector = "gobierto-visualizations-costs-app";

    // Mount Vue applications
    const entryPoint = document.getElementById(selector);

    if (entryPoint) {
      const htmlRouterBlock = `<router-view></router-view>`;

      entryPoint.innerHTML = htmlRouterBlock;

      const populationQuery = `SELECT year, value FROM poblacion WHERE place_id=${window.populateData.municipalityId} ORDER BY year ASC`

      Promise.all([
        getRemoteData(options.costsEndpoint),
        fetch(window.populateData.endpoint + populationQuery, {
          headers: new Headers({
            authorization: "Bearer " + window.populateData.token,
          }),
        }).then((r) => r.json()),
      ]).then(([rawData, populationData]) => {
        this.setGlobalVariables(rawData, populationData);

        const router = createRouter({
          history: createWebHistory(),
          routes: [
            {
              path: "/visualizaciones/costes/",
              component: Home,
              children: [
                {
                  path: "/visualizaciones/costes/:year?",
                  component: TableFirstLevel,
                  name: "TableFirstLevel",
                },
                {
                  path: "/visualizaciones/costes/:year/:id",
                  component: TableSecondLevel,
                  name: "TableSecondLevel",
                },
                {
                  path: "/visualizaciones/costes/:year/:id/:item",
                  component: TableItem,
                  name: "TableItem",
                },
              ],
            },
          ],
          scrollBehavior(to) {
            let element;
            //Get a different position scroll
            if (["TableSecondLevel", "TableItem"].includes(to.name)) {
              element = document.getElementById(
                "gobierto-visualizations-title-detail"
              );
              element.scrollIntoView({ behavior: "smooth" });
            }
          },
        });

        const baseTitle = document.title;
        // Table.vue adds the name of the service or the activity
        router.afterEach(() => {
          // Wait 2 ticks
          nextTick(() =>
            nextTick(() => {
              document.title = baseTitle;
            })
          );
        });

        // Events must listen BEFORE vue application to start (i.e. the trigger)
        EventBus.on("mounted", () => {
          // Hide the external loader once the vueApp has been mounted in the DOM
          const loadingElement = document.querySelector(".js-loading");
          if (loadingElement) {
            loadingElement.classList.add("hidden");
          }
        });

        const data = Object.assign(options, this.data);

        this.vueApp = createApp({ data: () => data })
          .use(router)
          .mount(entryPoint);
      });
    }
  }

  async setGlobalVariables(rawData, populationData) {
    //Convert strings with some format to Numbers without format
    const toNumber = (value) => value ? +value : +(parseFloat(value)) || 0
    //Array with all the strings that we've to convert to Number
    const amountStrings = [
      "costdirecte",
      "costindirecte",
      "costtotal",
      "costperhabit",
      "costpersonal",
      "costrestadir",
      "ingressos",
      "taxapreupub",
      "subvencions",
      "ingressos_cost",
      "costdirectepers",
      "costdirebens",
      "costdirservext",
      "costdirtransf",
      "costdirequip",
      "costdirfin"
    ];

    let yearsCosts = [...new Set(rawData.map(item => item.any_))];

    const populationByYear = populationData.data;
    const populationForYear = (year) => {
      const previousYears = populationByYear.filter(x => x.year <= year);
      const { value } = previousYears[previousYears.length - 1] || populationByYear[0] || {};
      return value;
    };

    const data = rawData.map((item) => {
      for (let amounts of amountStrings) {
        item[amounts] = toNumber(item[amounts]);
      }

      return {
        population: populationForYear(+item["any_"]),
        ...item
      }
    })

    let groupDataByYears = [];

    //Create an array of objects with all years
    for (let index = 0; index < yearsCosts.length; index++) {
      const dataGroup = groupDataByYear(data.filter(x => x.any_ === yearsCosts[index]), yearsCosts[index]);
      groupDataByYears.push(dataGroup);
    }

    function groupDataByYear(data, year) {
      //Filter groupData by "sumadatos": https://github.com/PopulateTools/issues/issues/1097
      let dataFilterSum = data.filter(({ sumadatos }) => sumadatos === "");
      let groupData = [
        ...dataFilterSum
          .reduce((r, o) => {
            const key = o.agrupacio;

            const item =
              r.get(key) ||
              Object.assign({}, o, {
                costdirecte: 0,
                costindirecte: 0,
                costtotal: 0,
                ingressos: 0,
                total: 0,
                totalPerHabitant: 0,
                coverage: 0
              });

            item.costdirecte += o.costdirecte;
            item.costindirecte += o.costindirecte;
            item.costtotal += o.costtotal;
            item.ingressos += o.ingressos;
            //New item with the sum of values of each agrupacio
            item.total += (o.total || 0) + 1;
            item.coverage = costCoverage(item.ingressos, item.costtotal);
            item.totalPerHabitant = item.costtotal / o.population;

            return r.set(key, item);
          }, new Map())
          .values()
      ];
      return (groupData = groupData.filter(
        ({ agrupacio, any_ }) => agrupacio !== "" && any_ === year
      ));
    }

    groupDataByYears = groupDataByYears
      .flat()
      .sort(({ costtotal: a }, { costtotal: b }) => (a > b ? -1 : 1));

    this.data = {
      costData: data,
      groupData: groupDataByYears,
      yearsCosts: yearsCosts
    };
  }
}
