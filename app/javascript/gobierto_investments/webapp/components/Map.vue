<template>
  <div class="investments-home-main--map">
    <div
      ref="map"
      style="height: 100%"
    >
      <button
        class="btn-tour-virtual"
        @click="goTourVirtual"
      >
        {{ titleTour }}
      </button>
    </div>
  </div>
</template>

<script>
import Wkt from 'wicket';
import { h, render } from 'vue';
import GalleryItem from './GalleryItem.vue';
import { Icon, featureGroup, geoJSON, map } from 'leaflet';
import { maplibreGL } from '@maplibre/maplibre-gl-leaflet';
import { MAP_ATTRIBUTION, MAP_STYLE } from '../conf/map.conf.js';
import 'leaflet/dist/leaflet.css';

// leaflet bug w/ webpack - https://github.com/PaulLeCam/react-leaflet/issues/255
delete Icon.Default.prototype._getIconUrl;
Icon.Default.mergeOptions({
  iconRetinaUrl: require("leaflet/dist/images/marker-icon-2x.png"),
  iconUrl: require("leaflet/dist/images/marker-icon.png"),
  shadowUrl: require("leaflet/dist/images/marker-shadow.png")
});

export default {
  name: "ProjectsMap",
  props: {
    items: {
      type: Array,
      default: () => []
    }
  },
  popupClass: "investments-home-main--map-popup",
  data() {
    return {
      minZoom: 6,
      maxZoom: 16,
      center: [40.199867, -4.0654947], // Spain center
      titleTour: I18n.t("gobierto_investments.projects.tour")
    };
  },
  watch: {
    items() {
      this.drawItems();
    }
  },
  mounted() {
    const {
      center = this.center,
      maxZoom = this.maxZoom,
      minZoom = this.minZoom
    } = this.items[0]?.locationOptions || {};

    this.center = center;
    this.minZoom = minZoom;

    // Leaflet objects stay out of data(), because Vue must not observe them
    this.map = map(this.$refs.map, { scrollWheelZoom: false, maxZoom, minZoom }).setView(this.center, minZoom);
    this.features = featureGroup().addTo(this.map);

    this.drawItems();

    // At the end, because it fails in browsers without WebGL and they can still show the projects
    maplibreGL({ style: MAP_STYLE, attributionControl: { customAttribution: MAP_ATTRIBUTION } }).addTo(this.map);
  },
  beforeUnmount() {
    this.map.remove();
  },
  methods: {
    convertWKTtoGeoJSON(wktString) {
      const wkt = new Wkt.Wkt();
      wkt.read(wktString);
      return wkt.toJson();
    },
    createCard(item) {
      const container = document.createElement("div");
      const card = h(GalleryItem, { item });
      // the card uses the router of the application
      card.appContext = this.$.appContext;
      render(card, container);
      return container;
    },
    drawItem(item) {
      const width = this.map.getSize().x / 3;

      geoJSON(this.convertWKTtoGeoJSON(item.location), {
        onEachFeature: (_, layer) => layer.bindPopup(this.createCard(item), {
          className: this.$options.popupClass,
          closeButton: false,
          maxWidth: width,
          minWidth: width
        })
      }).addTo(this.features);
    },
    drawItems() {
      this.$nextTick(() => {
        // force to map size recalculation, container size might have changed
        this.map.invalidateSize();

        this.features.clearLayers();
        this.items.filter(({ location }) => location).forEach(this.drawItem);

        const bounds = this.features.getBounds();

        if (bounds.isValid()) {
          this.map.fitBounds(bounds);
        } else {
          this.map.setView(this.center, this.minZoom);
        }
      });
    },
    goTourVirtual() {
      window.location.href = this.$root.$data.tourUrl;
    }
  }
};
</script>
