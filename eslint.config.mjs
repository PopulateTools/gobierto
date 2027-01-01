import js from '@eslint/js';
import globals from 'globals';
import pluginVue from 'eslint-plugin-vue'

export default [
  js.configs.recommended,
  ...pluginVue.configs['flat/vue2-recommended'], // as long as we use Vue2
  {
    languageOptions: {
      ecmaVersion: 2022,
      sourceType: "module",
      globals: {
        ...globals.browser,
        ...globals.node,
        ...globals.jquery,
        ...globals.jest,
        ...globals.es2020,
        "Vue": true,
        "I18n": true,
        "jest/globals": true,
        "GobiertoAdmin": true,
        "User": true,
        "GobiertoPeople": true,
        "GobiertoBudgets": true,
        "GobiertoIndicators": true,
      }
    },
    "rules": {
      "no-multiple-empty-lines": ["error", { "max": 2, "maxEOF": 1 }],
      "no-multi-spaces": "error",
      "keyword-spacing": ["error", { "after": true, "before": true }],
      "no-trailing-spaces": "error",
      "object-curly-spacing": ["error", "always"],
      "no-console": "off",
      // Vue 3 has none of these
      "vue/no-deprecated-filter": "error",
      "vue/no-deprecated-router-link-tag-prop": "error",
      "vue/no-deprecated-v-on-native-modifier": "error",
      "vue/require-slots-as-functions": "error",
      "no-restricted-syntax": ["error", {
        "selector": "CallExpression[callee.property.name=/^[$](on|off|once)$/]",
        "message": "Vue 3 has no $on, $off or $once. Use an event bus created with mitt."
      }, {
        "selector": "CallExpression[callee.object.name='Vue'][callee.property.name=/^(set|delete)$/], CallExpression[callee.property.name=/^[$](set|delete)$/]",
        "message": "Vue 3 has no Vue.set, Vue.delete, $set or $delete. Declare the property in data and assign it."
      }, {
        "selector": "ExportDefaultDeclaration > ObjectExpression > Property[key.name=/^(beforeUnmount|unmounted)$/]",
        "message": "Vue 2.7 never runs the hooks of Vue 3. Use beforeDestroy or destroyed until the switch to Vue 3."
      }]
    }
  }
]
