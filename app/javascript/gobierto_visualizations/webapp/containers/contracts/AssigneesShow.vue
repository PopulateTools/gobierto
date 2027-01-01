<template>
  <div>
    <div class="pure-g p_2 bg-gray">
      <div class="pure-u-1 pure-u-lg-1-2">
        <label class="soft">{{ labelContractsAsignedTo }}</label>
        <div class="">
          <strong class="d_block">{{ assignee }}</strong>
          <span v-if="assignee_id">
            {{ assignee_id }}
          </span>
        </div>
      </div>
    </div>

    <div class="m_t_4">
      <SortableTable
        :data="tableItems"
        :sort-column="'title'"
        :columns="assigneesShowColumns"
        :show-columns="showColumns"
        :href-builder="rowHref"
        @on-href-click="goesToTableItem"
      />
    </div>
  </div>
</template>

<script>
import { VueFiltersMixin } from '../../../../lib/vue/filters'
import { Table as SortableTable } from '../../../../lib/vue/components';
import { EventBus } from '../../lib/mixins/event_bus';
import { getAssigneesShowColumns } from '../../lib/config/contracts.js';
import { contractRoutingId } from '../../lib/utils';

export default {
  name: 'AssigneesShow',
  components: {
    SortableTable
  },
  mixins: [VueFiltersMixin],
  data() {
    return {
      contractsData: this.$root.$data.contractsData,
      assigneesShowColumns: getAssigneesShowColumns(),
      items: [],
      tableItems: [],
      columns: [],
      showColumns: [],
      labelContractsAsignedTo: I18n.t('gobierto_visualizations.visualizations.contracts.contracts_assigned_to'),
    }
  },
  created() {
    EventBus.$on('refresh-summary-data', () => {
      this.contractsData = this.$root.$data.contractsData
      this.buildItems()
    });

    EventBus.$emit("refresh-active-tab");

    this.buildItems();
    this.showColumns = ['title', 'final_amount_no_taxes', 'gobierto_start_date',]
  },
  methods: {
    buildItems(){
      const assigneeRoutingId = this.$route.params.id;
      const contracts = this.contractsData.filter(({ assignee_routing_id }) => assignee_routing_id === assigneeRoutingId ) || [];

      this.items = contracts
      this.columns = getAssigneesShowColumns();
      // No per-row href clone; the link is built on demand via rowHref so the
      // frozen rows stay frozen.
      this.tableItems = this.items

      if (contracts.length > 0) {
        const contract = contracts[0]
        this.assignee = contract.assignee
        this.assignee_id = contract.assignee_id
      }
    },
    rowHref(item) {
      return `${location.origin}/visualizaciones/contratos/adjudicaciones/${contractRoutingId(item)}`
    },
    goesToTableItem(item) {
      this.$router.push({ name: 'contracts_show', params: { id: contractRoutingId(item) } })
    }
  }
}
</script>
