// @vitest-environment jsdom
import $ from "jquery";

const share = html => {
  const open = vi.spyOn(window, "open").mockReturnValue(null);
  document.body.innerHTML = html;
  $("[data-share-network]").trigger("click");

  return new URL(open.mock.calls[0][0]);
};

beforeAll(async () => {
  globalThis.$ = $;
  await import("../../../../app/javascript/lib/commons/modules/shareContent.js");
});

afterEach(() => {
  vi.restoreAllMocks();
  document.head.innerHTML = "";
});

test("Twitter gets the title, the address of the page and the account of the site", () => {
  document.head.innerHTML = '<meta name="twitter:site" content="gobierto">';
  const url = share('<h1>Gastos & ingresos</h1><p data-share><a data-share-network="twitter"></a></p>');

  expect(url.host).toBe("twitter.com");
  expect(url.searchParams.get("text")).toBe("Gastos & ingresos");
  expect(url.searchParams.get("url")).toBe(window.location.href);
  expect(url.searchParams.get("via")).toBe("gobierto");
});

test("the text of the link goes before the title, and long texts are cut", () => {
  const url = share(`<h1>Title</h1><p data-share><a data-share-network="twitter" data-share-text="${"a".repeat(200)}"></a></p>`);

  expect(url.searchParams.get("text")).toBe(`${"a".repeat(101)}…`);
});

test("Facebook gets the address of the container", () => {
  const url = share('<p data-share data-anchor="debt"><a data-share-network="facebook" data-share-url="https://example.com/a?b=1"></a></p>');

  expect(url.host).toBe("www.facebook.com");
  expect(url.searchParams.get("u")).toBe("https://example.com/a?b=1#debt");
});
