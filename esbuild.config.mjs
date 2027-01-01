import * as esbuild from "esbuild"
import { sassPlugin } from "esbuild-sass-plugin"
import vue from "unplugin-vue/esbuild"
import env from "@intrnl/esbuild-plugin-env"
import fs from "fs"
import path from "path"

const pathEntryPoints = path.join(process.cwd(), "app/javascript")

fs.readdir(pathEntryPoints, async (_, files) => {
  const entryPoints = files.reduce((acc, file) => {
    const fullPath = path.resolve(pathEntryPoints, file)
    // Any javascript file right under app/javascript becomes an entrypoint
    if (fs.lstatSync(fullPath).isDirectory()) return acc

    acc.push(fullPath)
    return acc
  }, [])

  const config = {
    entryPoints,
    bundle: true,
    sourcemap: true,
    metafile: true,
    // The pages load these files as classic scripts, where the variables of an
    // ES module would be global and replace others of the browser, like Event
    format: "iife",
    outdir: path.join(process.cwd(), "app/assets/builds"),
    preserveSymlinks: true,
    // splitting: true,
    loader: {
      ".js": "jsx",
      ".png": "dataurl",
      ".gif": "dataurl",
      ".eot": "file",
      ".woff": "file",
      ".woff2": "file",
      ".svg": "file",
      ".ttf": "file",
    },
    alias: {
      // Vue 3 with the behavior of Vue 2, which warns about what has to change
      // https://v3-migration.vuejs.org/migration-build.html
      vue: "@vue/compat/dist/vue.esm-bundler.js",
    },
    define: {
      global: "window",
      __VUE_OPTIONS_API__: "true",
      __VUE_PROD_DEVTOOLS__: "false",
      __VUE_PROD_HYDRATION_MISMATCH_DETAILS__: "false",
    },
    plugins: [
      vue({
        // Keep the spaces between tags, because the design counts on them
        template: { compilerOptions: {
          whitespace: "preserve",
          isCustomElement: tag => tag === "perspective-viewer",
          compatConfig: { MODE: 2 }
        } }
      }),
      env({
        // Only inject environment variables from dotenv files
        filter: (_, filename) => filename,
      }),
      sassPlugin({
        loadPaths: [path.resolve(process.cwd(), "node_modules")],
        quietDeps: true,
        // Our stylesheets still use @import, global functions and if(), which
        // Dart Sass 3 removes. They are hundreds of warnings in every build.
        silenceDeprecations: ["import", "global-builtin", "color-functions", "if-function"]
      }),
    ]
  }

  if (process.argv.includes("--watch")) {
    // watch mode requires the context, not the build
    const ctx = await esbuild.context(config);
    await ctx.watch()

    // free resources
    process.on('SIGINT', async () => await ctx.dispose());
  } else {
    const result = await esbuild.build(config);

    if (process.argv.includes("--report")) {
      console.log(await esbuild.analyzeMetafile(result.metafile));
    }
  }
});
