$(document).on("turbolinks:load", function() {
  // Include here common callbacks and behaviours

  // Tabs navigation
  $("[data-tab-target]").on("click", function(e) {
    e.preventDefault();
    var target = $(this).data("tab-target");
    var scope = $("[data-tab-scope]").length ? $(this).closest("[data-tab-scope]") : $("body");

    scope
      .find("[data-tab-target]")
      .parent()
      .removeClass("active");
    scope
      .find('[data-tab-target="' + target + '"]')
      .parent()
      .addClass("active");
    scope.find("[data-tab]").removeClass("active");
    scope.find('[data-tab="' + target + '"]').addClass("active");
  });

  function toggleTarget($this) {
    var $target = $('[data-toggle-target="' + $this.data("toggle") + '"]');
    $this.is(":checked") ? $target.show() : $target.hide();
  }

  $("[data-toggle-target]").hide();
  $("[data-toggle]").each(function() {
    toggleTarget($(this));
  });
  $("[data-toggle]").click(function() {
    toggleTarget($(this));
  });
});
