import { keys, sum, sumBy, takeRight } from 'lodash';
import { createApp } from 'vue';
import { accounting } from '../../lib/shared';

window.GobiertoBudgets.ReceiptController = (function() {

  function ReceiptController() {}

  ReceiptController.prototype.show = function(options){
    _receiptCalculator(options);
    _budgetLinesMenu();
  };

  function _budgetLinesMenu() {
    $('.bill_row').on('click', function() {
      $(this)
      .toggleClass('toggled')
      .find('.fas').toggleClass('fa-plus fa-minus')
      .parent().siblings('.children').toggleClass('hidden');
    }).find('.children').click(function() {
      return false;
    });
  }

  function _receiptCalculator(options) {

    const receipt = createApp({
      name: 'TaxesReceipt',
      directives: {
        focus: {
          // directive definition
          mounted: function(el) {
            el.focus()
          }
        }
      },
      data: function() {
        return {
          locale: I18n.locale,
          data: (options.receiptConfiguration.budgets_simulation_sections || []).map(section => ({ ...section, toggleEdit: false })),
          manual: options.receiptConfiguration.manual_input || false,
          selected: [],
          categories: []
        }
      },
      watch: {
        selected: function () {
          // Test if there are negative values
          if (this.selected.some(o => o < 0)) {
            this.selected = this.selected.map(Math.abs)
          }
        }
      },
      created: function () {
        // If JSON have options array, and there are several values (years)
        var years = (Object.prototype.hasOwnProperty.call(this.data[0], 'options') && this.data[0].options.length && typeof this.data[0].options[0].value === 'object')
          ? keys(this.data[0].options[0].value).sort() : [ new Date().getFullYear() ]

        this.categories = (this.manual)
          ? takeRight(years) : (years.length > 3)
          ? takeRight(years, 3) : years; // Max. 3 years
      },
      methods: {
        format: function (m) {
          return accounting.formatMoney(m, "€", 0, ".", ",").replace(/,0+ €$/, ' €')
        },
        percent: function (value) {
          if (!value) return

          return value.toLocaleString(undefined, {
            style: 'percent'
          })
        },
        total: function(o) {
          return this.selected.length ? sumBy(this.selected, this.categories[o]) : sum(this.selected.filter(Number))
        },
        localizedName: function(attr) {
          return attr['name_' + this.locale] || attr['name'];
        },
        ratio: function(percentage) {
          // Last item in array is the newest
          return this.total(this.categories.length - 1) * (percentage/100.0);
        },
        getValue: function (obj, o) {
          if (!obj) return

          return (typeof obj !== 'object')
            ? obj : obj[this.categories[o]]
        },
        getYear: function (o) {
          return this.categories[o] || o
        },
        getDiff: function (obj, p) {
          if (!obj) return

          var self = parseFloat(obj[this.categories[p]]);
          var prev = parseFloat(obj[this.categories[p - 1]]);
          var diff = self - prev;

          return diff / self
        },
        toggleEdit: function(data, force) {
          if (!data) return

          data.toggleEdit = (typeof force === 'undefined') ? !data.toggleEdit : force
        }
      }
    });

    // Keep the spaces between tags, because the design counts on them
    receipt.config.compilerOptions.whitespace = 'preserve';
    receipt.mount('#taxes_receipt');
  }

  return ReceiptController;
})();

window.GobiertoBudgets.receipt_controller = new GobiertoBudgets.ReceiptController;
