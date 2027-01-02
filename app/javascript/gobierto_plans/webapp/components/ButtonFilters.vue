<template>
  <div class="planification-buttons">
    <router-link
      v-if="buttons.length"
      v-slot="{ navigate }"
      :to="{ name: routes.PLAN, params: planParams($route) }"
      custom
    >
      <button
        class="planification-buttons__button"
        :class="{ 'is-active': isActiveButton }"
        @click="navigate"
      >
        {{ labelViewBy }} <strong>{{ labelCategory }}</strong>
      </button>
    </router-link>
    <router-link
      v-for="{ id, name } in buttons"
      :key="id"
      v-slot="{ navigate }"
      :to="{ name: routes.TABLE, params: { ...planParams($route), id } }"
      custom
    >
      <button
        class="planification-buttons__button"
        :class="{ 'is-active': id === currentId && !isActiveButton }"
        @click="navigate"
      >
        {{ labelViewBy }} <strong>{{ translate(name) }}</strong>
      </button>
    </router-link>
  </div>
</template>

<script>
import { translate } from '../../../lib/vue/filters';
import { planParams } from '../lib/plan-params';
import { routes } from '../lib/router';
import { PlansStore } from '../lib/store';

export default {
  name: "ButtonFilters",
  props: {
    options: {
      type: Object,
      default: () => {}
    }
  },
  data() {
    return {
      buttons: [],
      labelViewBy: I18n.t("gobierto_plans.plan_types.show.view_by") || '',
      labelCategory: I18n.t("gobierto_plans.plan_types.show.category") || ''
    }
  },
  computed: {
    routes() {
      return routes
    },
    currentId() {
      const { id } = this.$route.params
      return id
    },
    isActiveButton() {
      const { name: current, meta: { button } } = this.$route
      return [current, button].includes(routes.PLAN)
    }
  },
  created() {
    const { meta } = PlansStore.state
    const { fields_to_show_as_filters = [] } = this.options

    this.buttons = meta.reduce((acc, { attributes }) => {
      const { uid, field_type, name_translations } = attributes
      if (field_type === "vocabulary_options" && fields_to_show_as_filters.includes(uid)) {
        acc.push({ id: uid, name: name_translations })
      }
      return acc
    }, [])
  },
  methods: {
    planParams,
    translate
  }
}
</script>
