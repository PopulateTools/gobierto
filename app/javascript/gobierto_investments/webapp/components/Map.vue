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
import Vue from 'vue';
import GalleryItem from './GalleryItem.vue';
import { Icon, featureGroup, geoJSON, map, tileLayer } from 'leaflet';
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
      url: "https://api.tiles.mapbox.com/styles/v1/{username}/{style_id}/tiles/{tilesize}/{z}/{x}/{y}?access_token={token}",
      tileOptions: {
        username: "gobierto",
        style_id: "ck18y48jg11ip1cqeu3b9wpar",
        tilesize: "256",
        token: this.$root?.$data?.mapboxToken || "",
        attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors',
        minZoom: 6,
        maxZoom: 16,
        detectRetina: true
      },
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
      maxZoom = this.tileOptions.maxZoom,
      minZoom = this.tileOptions.minZoom
    } = this.items[0]?.locationOptions || {};

    this.center = center;
    this.tileOptions = { ...this.tileOptions, maxZoom, minZoom };

    // Leaflet objects stay out of data(), because Vue must not observe them
    this.map = map(this.$refs.map, { scrollWheelZoom: false }).setView(this.center, minZoom);
    tileLayer(this.url, this.tileOptions).addTo(this.map);
    this.features = featureGroup().addTo(this.map);

    this.drawItems();
  },
  beforeDestroy() {
    this.map.remove();
  },
  methods: {
    convertWKTtoGeoJSON(wktString) {
      const wkt = new Wkt.Wkt();
      wkt.read(wktString);
      return wkt.toJson();
    },
    createCard(item) {
      const Card = Vue.extend(GalleryItem);
      return new Card({ router: this.$router, propsData: { item } }).$mount().$el;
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
          this.map.setView(this.center, this.tileOptions.minZoom);
        }
      });
    },
    goTourVirtual() {
      window.location.href = this.$root.$data.tourUrl;
    }
  }
};
</script>
