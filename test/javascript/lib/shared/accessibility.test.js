/**
 * @jest-environment node
 */
import * as esbuild from "esbuild";

const bundledFiles = async nodeEnv => {
  const { metafile } = await esbuild.build({
    entryPoints: ["app/javascript/lib/shared/modules/accessibility.js"],
    bundle: true,
    define: { "process.env.NODE_ENV": JSON.stringify(nodeEnv) },
    metafile: true,
    outdir: "tmp",
    write: false
  });

  return Object.values(metafile.outputs).flatMap(({ inputs }) =>
    Object.keys(inputs).filter(file => inputs[file].bytesInOutput > 0)
  );
};

const AXE = "node_modules/axe-core/axe.js";

test("production pages do not download the accessibility checker", async () => {
  expect(await bundledFiles("production")).not.toContain(AXE);
});

test("development pages have the accessibility checker", async () => {
  expect(await bundledFiles("development")).toContain(AXE);
});
