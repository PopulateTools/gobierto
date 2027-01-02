// While the breadcrumb is stuck to the top of the window, it also shows the
// name of the budget line, as its heading may be out of sight
$(document).on("turbolinks:load", function() {
  const breadcrumb = document.querySelector(".stick_ip");
  if (!breadcrumb) return;

  // The margin cuts one pixel of the breadcrumb only when it is stuck
  const observer = new IntersectionObserver(([{ boundingClientRect, intersectionRatio }]) => {
    const isStuck = intersectionRatio < 1 && boundingClientRect.top <= 0;

    breadcrumb.classList.toggle("is_stuck", isStuck);
    $(breadcrumb).find(".budget_line_name").remove();
    if (isStuck) {
      $("<span>").addClass("budget_line_name").text($(".budget_line h1").text()).appendTo($(breadcrumb).find(".bread_links"));
    }
  }, { rootMargin: "-1px 0px 0px", threshold: 1 });

  observer.observe(breadcrumb);
});
