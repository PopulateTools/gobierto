<template>
  <div>
    <nav
      v-if="displayNavbar"
      class="planification-tabs__container"
    >
      <div class="planification-tabs">
        <router-link
          v-for="(tab, i) in tabs"
          :key="tab.title"
          :to="tabRoute(tab)"
          class="planification-tabs__item"
          :class="{ 'is-active': activeTab === i }"
        >
          {{ tab.title }}
        </router-link>
      </div>
    </nav>

    <template
      v-for="(_, i) in tabs"
      :key="i"
    >
      <slot
        v-if="activeTab === i"
        :name="`tab-${i}`"
      />
    </template>
  </div>
</template>

<script>
import { planParams } from '../lib/plan-params';

export default {
  name: "PlanTabs",
  props: {
    tabs: {
      type: Array,
      default: () => []
    }
  },
  computed: {
    activeTab() {
      const { name: current, meta: { tab } } = this.$route
      return this.tabs.findIndex(({ name }) => [current, tab].includes(name))
    },
    displayNavbar() {
      return this.tabs.length > 1
    }
  },
  methods: {
    tabRoute(tab) {
      const { name: current, params } = this.$route
      return { params: tab.name === current ? params : planParams(this.$route), ...tab }
    }
  }
};
</script>
