import '../../../../assets/stylesheets/modules/accessibility.css';
import { debounce } from './debounce.js';

export function checkAndReportAccessibility() {
  if (process.env.NODE_ENV === 'development') {
    // Required here to keep axe-core, which is very large, out of the production bundles
    const { reportAccessibility } = require('./accessibility_report.js');
    const report = debounce(() => reportAccessibility(), 2500);

    report();
    // The Vue applications draw most of the page after it loads
    new MutationObserver(report).observe(document.body, { childList: true, subtree: true });
  }
}
