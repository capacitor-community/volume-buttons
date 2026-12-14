# Contributing

This guide provides instructions for contributing to this Capacitor plugin.

## Developing

### Local Setup

1. Fork and clone the repo.
2. Install the dependencies.

    ```shell
    npm install
    ```

### Scripts

#### `npm run build`

Build the plugin web assets and generate plugin API documentation using [`@capacitor/docgen`](https://github.com/ionic-team/capacitor-docgen).

It will compile the TypeScript code from `src/` into ESM JavaScript in `dist/esm/`. These files are used in apps with bundlers when your plugin is imported.

Then, Rollup will bundle the code into a single file at `dist/plugin.js`. This file is used in apps without bundlers by including it as a script in `index.html`.

#### `npm run verify`

Build and validate the web and native projects.

This is useful to run in CI to verify that the plugin builds for all platforms.

#### `npm run lint` / `npm run fmt`

Check formatting and code quality, autoformat/autofix if possible.

This template is integrated with ESLint, Prettier, and SwiftLint. Using these tools is completely optional, but the [Capacitor Community](https://github.com/capacitor-community/) strives to have consistent code style and structure for easier cooperation.

## Native release checks

Install the `.tgz` from `npm pack` in the example app and run `npx cap sync`. Build Android debug and R8-minified release, and build iOS with CocoaPods and SwiftPM.

On a physical Android device and iPhone, use the example's separate volume up and down counters. Press each key once while watching, repeat after backgrounding and resuming, then clear the watch and verify the status is false and the counters stop. Restart the watch several times and check that each press still increments exactly one counter. In a consumer that uses volume buttons as a shutter, repeat the check after closing and reopening the camera.

## Publishing

The `prepublishOnly` hook builds the package. Verify the packed package in a Capacitor app before publishing.

Publish stable 9.x releases from `master` and 8.x maintenance releases from `8.x`. Create a matching Git tag such as `v9.0.0` for the CocoaPods source reference.

```shell
# On master for a 9.x release
npm publish --tag latest

# On 8.x for a maintenance release
npm publish --tag cap8

npm view @capacitor-community/volume-buttons dist-tags
```

> **Note**: The [`files`](https://docs.npmjs.com/cli/v7/configuring-npm/package-json#files) array in `package.json` specifies which files get published. If you rename files/directories or add files elsewhere, you may need to update it.
