<template>
  <button
    :style="{ 'color': color, 'background-color': background }"
    class="gobierto-data-btn-blue"
    @click="$emit('click', $event)"
  >
    <i
      v-if="icon"
      :class="'fa-' + icon"
      :style="{'color': iconColor}"
      style="color: inherit; margin: 0;"
      class="fas"
    />
    {{ text }}
    <slot />
  </button>
</template>
<script>

export default {
  name: 'IconButton',
  props: {
    text: {
      type: String,
      default: ''
    },
    icon: {
      type: String,
      default: ''
    },
    color: {
      type: String,
      default: 'var(--color-base)'
    },
    background: {
      type: String,
      default: ''
    },
    iconColor: {
      type: String,
      default: 'var(--color-base)'
    }
  },
  emits: ['click']
}
</script>
