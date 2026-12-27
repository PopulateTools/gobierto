const { transformSync } = require("esbuild");

// Compiles the tests with esbuild, as the application code
module.exports = {
  process(source, path) {
    return transformSync(source, {
      format: "cjs",
      loader: "js",
      target: `node${process.versions.node}`,
      sourcefile: path,
      sourcemap: "inline"
    });
  }
};
