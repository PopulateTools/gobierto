document.addEventListener("DOMContentLoaded", function() {
  menuResponsive()
})

function menuResponsive() {
  $('.nav_control, .close').click(function(e) {
    e.preventDefault();

    window.scrollTo({ top: 0, behavior: 'smooth' });

    // Style itself
    var $selector;
    if ($(this).hasClass('nav_control')) {
      $selector = $('.nav_control');
    } else {
      $selector = $('.close');
    }

    $selector.find('i').toggleClass('fa-bars fa-times');
    $selector.parent().toggleClass('hamburger_container--transparent');

    $('.js-mobile-header').toggle();
    $('.js-mobile-nav').toggle();
    $('.js-mobile-buttons').toggle();
  });

  $('.site_header_logo .search_icon').click(function(e) {
    e.preventDefault();
    $('.search_control').fadeIn(function() {
      $(this).find('input').removeClass('hidden').focus();
    });
  });

  $('.site_header_logo .search_control input').on('focusout', function() {
    $('.search_control').fadeOut();
  });

  $('.scroll-up').on('click', function() {
    window.scrollTo({ top: 0, behavior: 'smooth' });
  });

  $('.js-submenu-toggle').on('click', function() {
    $('.js-slider:visible').toggleClass('is-open');
  });

  $('.js-item-toggle').on('click', function() {
    var parent = $(this).parent();

    // If open same menu-item, just close it.
    if (parent.next().find('.js-slider').hasClass('is-open')) {
      parent.next().find('.js-slider').removeClass('is-open');
      return;
    }

    // Closes all menus
    parent.closest('.js-mobile-nav').find('.is-open').removeClass('is-open');

    // Delayed to get accordion effect
    setTimeout(function () {
      // Open sibling menu
      parent.next().find('.js-slider').toggleClass('is-open');
    }, 200);

    // REVIEW:
    // if ($(this).prev().find('a').attr('href') === "/participacion") {
    //   $('.js-secondary_nav').addClass('is-open');
    // } else {
    //   $('.js-secondary_nav').removeClass('is-open');
    // }
  });
}
