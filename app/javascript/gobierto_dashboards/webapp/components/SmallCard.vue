<template>
  <div
    class="dashboards-maker--small-card"
    draggable
    @drag="$emit('drag', $event)"
    @dragend="$emit('dragend', $event)"
  >
    <span>{{ name }}</span>
  </div>
</template>

<script>
export default {
  name: "SmallCard",
  props: {
    name: {
      type: String,
      default: null
    }
  },
  emits: ['drag', 'dragend']
};
</script>
