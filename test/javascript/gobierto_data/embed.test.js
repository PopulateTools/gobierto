/**
 * @vitest-environment jsdom
 */

import data from './__mocks__/data.json'
import { renderPerspective } from "../../../app/javascript/gobierto_embeds/render.js";
import perspective from "@finos/perspective/dist/cjs/perspective.node.js";
import "@finos/perspective-viewer/dist/umd/perspective-viewer.js";
import "@finos/perspective-viewer-datagrid/dist/umd/perspective-viewer-datagrid.js";

// The pages load Perspective from a CDN, which defines this global
global.perspective = perspective

describe('visualization', () => {
  const container = document.createElement('section')
  document.body.appendChild(container)
  const element = document.createElement('div');
  container.appendChild(element)

  test('render perspective', () => {
    renderPerspective(data, element)
    expect(document.querySelector('perspective-viewer')).not.toBeNull();
  })

  test('waits 1 second for Perspective to add the columns to the web component', async () => {
    await new Promise(resolve => setTimeout(resolve, 1000));
    expect(JSON.parse(document.querySelector('perspective-viewer').getAttribute('columns'))).toHaveLength(2);
  });

})
