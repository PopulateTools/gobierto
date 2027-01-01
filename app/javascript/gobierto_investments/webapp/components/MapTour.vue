<template>
  <div class="map-flyto-container">
    <div class="map-flyto-header">
      <div class="site_header_image">
        <a :href="homeUrl">
          <img
            :alt="siteName"
            :src="logoUrl"
          >
        </a>
      </div>
      <div class="map-flyto-header-btns">
        <button
          class="btn-reload-tour-virtual"
          @click="reloadTour"
        >
          <i class="fas icon fa-redo-alt" />{{ buttonReload }}
        </button>
        <button
          class="btn-back-tour-virtual"
          @click="backInvestments"
        >
          {{ buttonExit }}<i class="fas icon fa-sign-out-alt" />
        </button>
      </div>
    </div>
    <template>
      <div
        ref="map"
        class="map-flyto-map"
      />
      <div class="container-card">
        <div
          class="container-card-element"
          @click.stop.prevent="navTo(item)"
        >
          <div class="investments-home-main--photo">
            <img
              v-if="photoCard"
              :src="photoCard"
            >
          </div>
          <div class="investments-home-main--data">
            <a
              href
              class="investments-home-main--link"
              @click.stop.prevent="navTo(item)"
            >{{ titleCard }}
            </a>
          </div>
        </div>
      </div>
      <div class="container-counter-elements">
        <div class="container-counter-elements-circle">
          <span class="counter-elements-text">
            {{ activeCardId }}
          </span>
        </div>
      </div>
    </template>
  </div>
</template>
<script>
import { Map, Marker } from 'maplibre-gl';
import 'maplibre-gl/dist/maplibre-gl.css';
import Wkt from 'wicket';
import { CommonsMixin, baseUrl } from '../mixins/common.js';
import { MAP_STYLE } from '../conf/map.conf.js';

export default {
  name: "MapTour",
  mixins: [CommonsMixin],
  data() {
    return {
      buttonExit: I18n.t("gobierto_investments.projects.exit"),
      buttonReload: I18n.t("gobierto_investments.projects.see"),
      geojsons: [],
      activeCardId: 0,
      titleCard: null,
      photoCard: null,
      item: null,
      homeUrl: this.$root.$data.homeUrl,
      logoUrl: this.$root.$data.logoUrl,
      siteName: this.$root.$data.siteName
    };
  },
  center: [2.445, 41.542],
  async mounted() {
    // MapLibre objects stay out of data(), because Vue must not observe them
    this.map = new Map({
      container: this.$refs.map,
      style: MAP_STYLE,
      center: this.$options.center,
      scrollZoom: false
    });
    this.marker = new Marker().setLngLat(this.$options.center).addTo(this.map);

    const [
      { data: items = [] },
      { data: metadata = [] }
    ] = await Promise.all([
      fetch(baseUrl).then(r => r.json()),
      fetch(`${baseUrl}/meta?stats=true`).then(r => r.json()),
    ]);

    this.items = this.setData(items, metadata);

    this.subsetItems = this.items;

    this.setGeoJSONs(this.items);

    this.cardsOnScreen();
  },
  beforeDestroy() {
    clearTimeout(this.activeTour);
    this.map.remove();
  },
  methods: {
    convertWKTtoGeoJSON(wktString) {
      const wkt = new Wkt.Wkt();
      wkt.read(wktString);
      return wkt.toJson();
    },
    setGeoJSONs(items) {
      this.geojsons = [];

      // get the Well-Known Text (WKT)
      const markerWithLocation = items.reduce((acc, i) => {
        if (i.location && i.location !== null) {
          acc.push(i);
        }
        return acc;
      }, []);

      // convert all WKT objets to GeoJSON, and add them to a feature group
      for (let index = 0; index < markerWithLocation.length; index++) {
        const { id, location, photo, title, description, attributes } = markerWithLocation[index];
        this.geojsons.push({ ...this.convertWKTtoGeoJSON(location), id, photo, title, description, attributes });
      }
    },
    cardsOnScreen() {
      this.activeCard(this.activeCardId);
    },
    randomNumbers(min, max) {
      return Math.floor(Math.random() * (max - min + 1) + min);
    },
    activeCard(card) {
      const { id, title, photo, coordinates } = this.geojsons[card];
      // the coordinates of a polygon are lists of points
      const center = coordinates.length <= 1 ? coordinates[0][0] : coordinates;

      this.titleCard = title
      this.photoCard = photo
      this.item = id

      this.marker.setLngLat(center);
      this.map.flyTo({
        center,
        zoom: this.randomNumbers(15, 17),
        bearing: this.randomNumbers(-60, 60),
        pitch: this.randomNumbers(10, 60),
        speed: 0.75
      });

      this.activeCardId += 1

      if (this.activeCardId < this.geojsons.length) {
        this.activeTour = setTimeout(() => { this.cardsOnScreen(this.activeCardId) }, 3000)
      }
    },
    reloadTour() {
      clearTimeout(this.activeTour)
      this.activeCardId = 0
      this.cardsOnScreen(this.activeCardId)
    },
    backInvestments() {
      this.$router.push({ name: "home" });
    },
    navTo(item) {
      this.$router.push({ name: "project", params: { id: item } });
    },
  }
};

</script>
