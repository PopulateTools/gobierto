module.exports = {
  moduleFileExtensions: [
    "js",
    "mjs",
    "json"
  ],
  transform: {
    "\\.m?js$": "<rootDir>/test/javascript/esbuild_transform.js"
  },
  // Packages such as d3 and axios ship ES modules, which Jest can't load as they are
  transformIgnorePatterns: [],
  testMatch: [
    '<rootDir>/test/**/*.test.js'
  ],
  moduleNameMapper: {
    "data.json": "<rootDir>/test/javascript/gobierto_data/__mocks__/data.json"
  }
};
