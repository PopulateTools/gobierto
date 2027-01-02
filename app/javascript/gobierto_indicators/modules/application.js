$(document).on('turbolinks:load', function() {
  $('.bread_hover').hover(function() {
    $('.bread_links a').attr('aria-expanded', true);
    $('.line_browser').stop(true, true).fadeIn(50);
  }, function() {
    $('.bread_links a').attr('aria-expanded', false);
    $('.line_browser').stop(true, true).fadeOut(50);
  });
});
