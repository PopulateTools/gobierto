<template>
  <div
    :class="{'dashboards-maker--widget__editing': isEditionMode}"
    class="dashboards-maker--widget"
    @mouseenter="handleMouseover"
    @mouseleave="handleMouseout"
  >
    <slot />
    <div
      v-if="isEditionMode"
      class="dashboards-maker--widget__toolbox"
    >
      <DashboardButton
        icon="edit"
        class="dashboards-maker--button__square"
        @click="handleClickEdit"
      />
      <DashboardButton
        icon="trash"
        class="dashboards-maker--button__square"
        @click="handleClickDelete"
      />
    </div>
  </div>
</template>

<script>
import DashboardButton from './Button.vue'

export default {
  name: "WidgetEditable",
  components: {
    DashboardButton
  },
  props: {
    disabled: {
      type: Boolean,
      default: false
    }
  },
  emits: ['edit', 'delete'],
  data() {
    return {
      isToolboxVisible: false
    }
  },
  computed: {
    isEditionMode() {
      return !this.disabled && this.isToolboxVisible
    }
  },
  methods: {
    handleMouseover() {
      if (!this.disable) {
        this.isToolboxVisible = true
      }
    },
    handleMouseout() {
      if (!this.disabled) {
        this.isToolboxVisible = false
      }
    },
    handleClickEdit() {
      this.$emit('edit')
    },
    handleClickDelete() {
      this.$emit('delete')
    },
  }
};
</script>
