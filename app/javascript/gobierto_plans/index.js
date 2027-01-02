import '../../assets/stylesheets/plans.scss'

import { checkAndReportAccessibility } from '../lib/shared';
import { GobiertoPlansController } from './modules/plan_types_controller';

document.addEventListener('DOMContentLoaded', () => {
  new GobiertoPlansController();
  checkAndReportAccessibility();

  $('.bread_hover').hover(function() {
    $('.bread_links a').attr('aria-expanded', true);
    $('.line_browser').stop(true, true).fadeIn(50);
  }, function() {
    $('.bread_links a').attr('aria-expanded', false);
    $('.line_browser').stop(true, true).fadeOut(50);
  });
});
