<template>
  <nav
    class="visualizations-home-nav"
    role="navigation"
    aria-label="tabs navigation"
  >
    <ul>
      <router-link
        v-slot="{ navigate }"
        :to="{ name: 'summary' }"
        custom
      >
        <li
          :class="{ 'is-active': activeTab === 0 }"
          class="visualizations-home-nav--tab"
          @click="navigate($event); markTabAsActive(0, true)"
        >
          <i class="fas fa-chart-bar" />
          <i class="far fa-chart-bar" />
          <span>{{ labelSummary }}</span>
        </li>
      </router-link>
      <router-link
        v-slot="{ navigate }"
        :to="{ name: 'subsidies_index' }"
        custom
      >
        <li
          :class="{ 'is-active': activeTab === 1 }"
          class="visualizations-home-nav--tab"
          @click="navigate($event); markTabAsActive(1, true)"
        >
          <i class="fas fa-clone" />
          <i class="far fa-clone" />
          <span>{{ labelSubsidies }}</span>
        </li>
      </router-link>
    </ul>
  </nav>
</template>

<script>
export default {
  name: 'SubsidiesNav',
  props: {
    activeTab: {
      type: Number,
      default: 0
    }
  },
  emits: ["active-tab"],
  data() {
    return {
      labelSummary: I18n.t("gobierto_visualizations.visualizations.subsidies.nav.summary"),
      labelSubsidies: I18n.t("gobierto_visualizations.visualizations.subsidies.nav.subsidies")
    }
  },
  routesToNavBarMapping: {
    'summary': 0,
    'subsidies_index': 1,
    'subsidies_show': 1
  },
  created(){
    const currentTabIndex = this.tabIndexFromRouteName();
    this.markTabAsActive(currentTabIndex, false);
  },
  methods: {
    markTabAsActive(index, scrollTo) {
      this.$emit("active-tab", index);
      if (scrollTo) this.scrollBehavior();
    },
    tabIndexFromRouteName(name=this.$route.name){
      return this.$options.routesToNavBarMapping[name];
    },
    scrollBehavior() {
      const selector = "gobierto-visualizations-subsidies-app";
      const element = document.getElementById(selector);
      window.scrollTo({ top: element.offsetTop, behavior: "smooth" });
    }
  }
}
</script>
