// A budget line chosen at random, and the link to see another one
function loadFeaturedBudgetLine() {
  const $featured = $("[data-featured-budget-line]");
  if (!$featured.length) return;

  $.get($featured.data("featured-budget-line"), html => {
    $featured.html(html).find("[data-budget-value-url]").each(function() {
      $.getJSON($(this).data("budget-value-url"), ({ value }) => $(this).text(value));
    });
  }, "html");
}

$(document).on("turbolinks:load", loadFeaturedBudgetLine);

$(document).on("click", "[data-featured-budget-line-load-more]", function(e) {
  e.preventDefault();
  loadFeaturedBudgetLine();
});
