<template>
  <div class="gobierto-vue-dropdown">
    <div
      class="gobierto-vue-dropdown--trigger"
      @click="show"
    >
      <slot name="trigger" />
    </div>

    <div class="gobierto-vue-dropdown--content">
      <transition name="slide">
        <div v-if="isContentVisible">
          <slot />
        </div>
      </transition>
    </div>
  </div>
</template>

<script>
export default {
  name: 'DropdownContent',
  emits: ['is-content-visible'],
  data() {
    return {
      isContentVisible: true
    }
  },
  created() {
    this.isContentVisible = window.innerWidth <= 769 ? false : true
  },
  methods: {
    show() {
      this.isContentVisible = !this.isContentVisible
      this.$emit('is-content-visible', this.isContentVisible)
    }
  }
}
</script>
