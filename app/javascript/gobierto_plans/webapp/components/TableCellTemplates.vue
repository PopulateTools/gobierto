<template>
  <div :data-custom-field-slug="attributes.uid">
    <template v-if="column === 'name'">
      <div
        class="planification-table__td-name"
        @click="setCurrentProject"
      >
        {{ value }}
      </div>
    </template>
    <template v-else-if="column === 'progress'">
      {{ percent(value) }}
    </template>
    <template v-else-if="column === 'starts_at' || column === 'ends_at'">
      {{ date(value) }}
    </template>
    <template v-else-if="vocabularyType">
      <CustomFieldVocabulary :attributes="attributes" />
    </template>
    <template v-else-if="imageType">
      <CustomFieldImage :attributes="attributes" />
    </template>
    <template v-else-if="selectionType">
      <CustomFieldSelection :attributes="attributes" />
    </template>
    <template v-else-if="paragraphType">
      <CustomFieldParagraph :attributes="attributes" />
    </template>
    <template v-else-if="rawIndicatorsType">
      <CustomFieldPluginRawIndicators :attributes="attributes" />
    </template>
    <template v-else>
      {{ value }}
    </template>
  </div>
</template>

<script>
import CustomFieldVocabulary from '../components/CustomFieldVocabulary.vue';
import CustomFieldImage from '../components/CustomFieldImage.vue';
import CustomFieldSelection from '../components/CustomFieldSelection.vue';
import CustomFieldParagraph from '../components/CustomFieldParagraph.vue';
import CustomFieldPluginRawIndicators from '../components/CustomFieldPluginRawIndicators.vue';
import { FieldTypeMixin } from '../lib/mixins/field-type';
import { percent, date } from '../../../lib/vue/filters';

export default {
  name: "TableCellTemplates",
  components: {
    CustomFieldVocabulary,
    CustomFieldImage,
    CustomFieldSelection,
    CustomFieldParagraph,
    CustomFieldPluginRawIndicators
  },
  mixins: [FieldTypeMixin],
  props: {
    attributes: {
      type: Object,
      default: () => {}
    },
    column: {
      type: String,
      default: null
    },
  },
  emits: ['current-project'],
  data() {
    return {
      value: null,
    }
  },
  created() {
    const { value, projectId } = this.attributes
    this.projectId = projectId
    this.value = value
  },
  methods: {
    percent,
    date,
    setCurrentProject() {
      this.$emit('current-project', this.projectId)
    }
  }
};
</script>
