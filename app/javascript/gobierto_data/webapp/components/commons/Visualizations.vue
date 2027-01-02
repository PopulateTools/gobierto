<template>
  <perspective-viewer
    v-if="items"
    ref="perspective-viewer"
  />
</template>
<script>
/* global perspective */
import { EventBus } from '../../../lib/event_bus';
import 'perspective-map';
import 'leaflet/dist/leaflet.css';

export default {
  name: "PerspectiveVisualization",
  props: {
    items: {
      type: String,
      default: ''
    },
    objectColumns: {
      type: Object,
      default: () => {}
    },
    config: {
      type: Object,
      default: () => {}
    },
    configMap: {
      type: Object,
      default: () => {}
    },
    registrationDisabled: {
      type: Boolean,
      default: false
    },
    isUserLogged: {
      type: Boolean,
      default: false
    }
  },
  emits: ["show-saving"],
  data() {
    return {
      prevConfig: this.config
    }
  },
  computed: {
    registrationDisabledAndUserIsLogged() {
      return !this.registrationDisabled || this.isUserLogged
    }
  },
  watch: {
    items: {
      // the viewer is only in the page when there are items
      flush: "post",
      handler(newValue) {
        this.checkIfQueryResultIsEmpty(newValue)
      }
    },
    config() {
      this.setConfig()
    }
  },
  mounted() {
    this.checkIfQueryResultIsEmpty(this.items)
    EventBus.emit("showSavingDialogEventViz", false)
  },
  activated() {
    if (this.isWaitingForPage) {
      this.isWaitingForPage = false
      this.checkIfQueryResultIsEmpty(this.items)
    }
  },
  beforeUnmount() {
    EventBus.emit("showSavingDialogEventViz", false)
  },
  methods: {
    // You can run a query that gets an empty result, and this isn't an error. But if the result comes empty Perspective has no data to build the table, so console returns an error. We need to check if the result of the query is equal to the columns
    checkIfQueryResultIsEmpty(items) {
      // The data can arrive when keep-alive has already taken the dataset out of the page, where the viewer fails
      this.viewer = this.$refs["perspective-viewer"];
      if (!this.viewer?.isConnected) {
        this.isWaitingForPage = true
        return
      }

      // The result of the query, if returns empty only contains the columns.
      const data = items.trim()
      // Only the columns of the query.
      const [columns = ""] = items.split("\n");

      // Clean any previous config
      this.resetConfig();

      this.viewer.setAttribute("columns", JSON.stringify(columns.split(",")))
      if (this.configMap) {
        this.viewer.setAttribute("config-map", JSON.stringify(this.configMap))
      }

      if (columns !== data) {
        this.checkPerspectiveTypes()
      } else {
        this.viewer.clear()
        // Well, it's a bit tricky, but reset the table with .clear() only responds when trigger an event,
        // if not trigger an event .clear() isn't fired
        window.dispatchEvent(new Event("resize"))
      }
    },
    async checkPerspectiveTypes() {
      //If columns contains Boolean values goes to replace them
      let data = this.items
      if (Object.values(this.objectColumns).some(value => value === "boolean")) {
        data = this.items.replace(/"t"/g, '"true"').replace(/"f"/g, '"false"')
      }

      if (this.config) {
        // requires wait for the config to be loaded
        await this.setConfig()
      }

      this.hideConfigButton()

      const table = perspective.worker().table(data);
      this.viewer.load(table)
    },
    getConfig() {
      // export the visualization configuration object
      return this.viewer.save()
    },
    async setConfig() {
      this.viewer.restore(this.config);
    },
    resetConfig() {
      this.viewer.reset();
    },
    hideConfigButton() {
      const configButtonPerspective = this.viewer.shadowRoot?.getElementById("config_button")
      configButtonPerspective.style.display = "none"
    },
    toggleConfigPerspective() {
      this.viewer.toggleConfig()
      if (this.registrationDisabledAndUserIsLogged) {
        EventBus.emit("showSavedVizString", false)
        const shadowRootPerspective = document.querySelector("perspective-viewer").shadowRoot
        const selectVizPerspective = shadowRootPerspective.getElementById("app")
        const clickableElementsPerspective = ["row_pivots", "vis_selector", "active_columns"]
        selectVizPerspective.addEventListener("click", (e) => {
          const parent = e.target.parentElement?.id
          if (clickableElementsPerspective.includes(parent)) {
            this.$emit("show-saving")
            EventBus.emit("isVizModified", true)
          }
        })
      }
    },
  }
};
</script>
