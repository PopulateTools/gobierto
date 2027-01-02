import { VisLineasJ } from '../../../lib/visualizations';

// Lines chart with links to choose what it shows. The active one sets the first data
function renderLines(wrapperId, containerId, legendId) {
  const $links = $(`${wrapperId} [data-line-widget-url]`);
  const $active = $links.filter(".active");
  if (!$active.length) return;

  const visLineasJ = new VisLineasJ(containerId, legendId, $active.data("line-widget-type"), $active.data("line-widget-series"));
  visLineasJ.render($active.data("line-widget-url"));

  $links.on("click", function(e) {
    e.preventDefault();
    visLineasJ.measure = $(this).data("line-widget-type");
    visLineasJ.render($(this).data("line-widget-url"));

    $links.removeClass("active").attr({ "tabindex": -1, "aria-selected": false });
    $(this).addClass("active").attr({ "tabindex": 0, "aria-selected": true });
  });
}

$(document).on("turbolinks:load", function() {
  renderLines("#lines_chart_wrapper", "#lines_chart", "#lines_tooltip");
  renderLines("#lines_chart_comparison_wrapper", "#lines_chart_comparison", "#lines_tooltip_comparison");
});
