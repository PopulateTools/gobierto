// Vue 3 with the behavior of Vue 2, which warns about what has to change.
// https://v3-migration.vuejs.org/migration-build.html
//
// The features listed here already behave as in Vue 3, because nothing depends
// on the behavior of Vue 2.
import { configureCompat } from '@vue/compat/dist/vue.esm-bundler.js';

configureCompat({
  ATTR_ENUMERATED_COERCION: false,
  ATTR_FALSE_VALUE: false,
  INSTANCE_LISTENERS: false,
  TRANSITION_GROUP_ROOT: false,
  WATCH_ARRAY: false
});

export * from '@vue/compat/dist/vue.esm-bundler.js';
export { default } from '@vue/compat/dist/vue.esm-bundler.js';
