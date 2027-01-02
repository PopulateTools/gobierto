const WINDOW_OPTIONS = "menubar=no,toolbar=no,resizable=yes,scrollbars=yes,height=300,width=600";
const MAX_TEXT_LENGTH = 101;

function getTwitterHandle() {
  const meta = document.head.querySelector("[name='twitter:site']");

  return meta ? meta.content : "";
}

function getUrl($container) {
  const url = $container.find("[data-share-url]").data("share-url") || "";
  const anchor = $container.data("anchor");

  return url + (anchor === undefined ? "" : `#${anchor}`) || window.location.href;
}

function getText($container) {
  let $text = $container.find("[data-share-text]");
  let text = $text.data("share-text");

  if (text === undefined) {
    if (!$text.length) $text = $("[data-share-text]");
    if (!$text.length) $text = $("h1");

    text = $text.text().trim() || document.title;
  }

  return text.length > MAX_TEXT_LENGTH ? `${text.substring(0, MAX_TEXT_LENGTH)}…` : text;
}

const NETWORKS = {
  twitter: (url, text) =>
    `https://twitter.com/intent/tweet?${new URLSearchParams({ text, url, via: getTwitterHandle() })}`,
  facebook: url => `https://www.facebook.com/sharer/sharer.php?${new URLSearchParams({ u: url })}`
};

$(document).on("click", "[data-share] [data-share-network]", function(e) {
  const getNetworkUrl = NETWORKS[$(this).data("share-network")];
  if (!getNetworkUrl) return;

  e.preventDefault();
  const $container = $(this).closest("[data-share]");
  window.open(getNetworkUrl(getUrl($container), getText($container)), "", WINDOW_OPTIONS);
});

// The sites without a Twitter account do not show its link
$(document).on("turbolinks:load ajax:complete ajaxSuccess", function() {
  if (!$("[data-share]").length) return;

  const hasTwitter = document.head.querySelector("[name='twitter:site']") !== null;
  $(".twitter").first().css("display", hasTwitter ? "inline-block" : "none");
  if (hasTwitter) $(".facebook").first().css("display", "inline-block");
});
