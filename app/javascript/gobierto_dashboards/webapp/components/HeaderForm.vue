<template>
  <DashboardHeader :highlight="isDirty">
    <div class="dashboards-maker--header m_b_1">
      <slot name="title" />

      <div class="dashboards-maker--header dashboards-maker--header__buttons">
        <DashboardButton
          icon="trash"
          template="link"
          @click="handleDeleteButton"
        >
          {{ deleteLabel }}
        </DashboardButton>
        <DashboardButton
          v-if="showViewItem"
          icon="external-link-alt"
          template="link"
          @click="handleSeeItemButton"
        >
          {{ viewItemLabel }}
        </DashboardButton>
      </div>
    </div>
    <div class="dashboards-maker--header">
      <slot name="checkbox" />

      <div class="dashboards-maker--button">
        <i v-if="isDirty">{{ changesLabel }}</i>
        <DashboardButton
          v-if="isDirty"
          template="link"
          :class="{ 'is-shaking': shaking }"
          @click="handleCloseButton"
        >
          {{ closeNoSaveLabel }}
        </DashboardButton>
        <DashboardButton
          :disabled="!isDirty"
          :class="{ 'is-shaking': shaking }"
          @click="handleSaveButton"
        >
          {{ saveLabel }}
        </DashboardButton>
      </div>
    </div>
  </DashboardHeader>
</template>

<script>
import DashboardHeader from '../layouts/Header.vue';
import DashboardButton from './Button.vue';

export default {
  name: "HeaderForm",
  components: {
    DashboardHeader,
    DashboardButton
  },
  props: {
    isDirty: {
      type: Boolean,
      default: false
    },
    showViewItem: {
      type: Boolean,
      default: true
    },
    shaking: {
      type: Boolean,
      default: true
    },
  },
  emits: ["delete", "view", "save", "close"],
  data() {
    return {
      deleteLabel: I18n.t("gobierto_dashboards.delete") || "",
      saveLabel: I18n.t("gobierto_dashboards.save") || "",
      viewItemLabel: I18n.t("gobierto_dashboards.view_item") || "",
      changesLabel: I18n.t("gobierto_dashboards.changes") || "",
      closeNoSaveLabel: I18n.t("gobierto_dashboards.discard") || ""
    };
  },
  methods: {
    handleDeleteButton() {
      this.$emit('delete')
    },
    handleSeeItemButton() {
      this.$emit('view')
    },
    handleSaveButton() {
      this.$emit('save')
    },
    handleCloseButton() {
      this.$emit('close')
    },
  }
};
</script>
