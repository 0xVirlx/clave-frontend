# How this build was made

Everything below was run on a Linux machine with Node 26.14.0 and pnpm 12.26.0.
The result is the folder this repository ships as a release: `apps/web/dist`.

## 1. Base

```sh
git clone --depth 1 --branch v0.1.17-nightly.20261214.6235 \
  https://github.com/pingdotgg/t3code.git clave-frontend
```

T3 Code is MIT. This tag is the one the picker redesign was reviewed against, so
it is the one that gives the fewest conflicts.

## 2. The picker redesign

@Deepusleepy's branch carries nine commits on top of a December 10th upstream
commit. They were applied one by one, newest repo on top of the tag:

```sh
git remote add deepl https://github.com/Deepusleepy/t3code.git
git fetch --depth 30 deepl feat/model-picker-redesign
git cherry-pick -X theirs \
  574283ed 2abbfa63 000e77b6 33d6d2f4 0c8e9ea7 cd064609 54c0e297 46039cb0 5b6a4f53
```

`-X theirs` resolves the three conflicted files
(`ComposerFooterControls.tsx`, `ComposerModelEffort.tsx`,
`ModelPickerSidebar.tsx`) in favour of the branch, which is what its author did
when building it against this tag. The branch touches 30 files in `apps/web`,
+1293/−874.

## 3. Our changes

`patches/clave-changes.patch` contains all of it, three commits:

```sh
git apply patches/clave-changes.patch
```

- `apps/web/src/clave.css`, imported right after `index.css` in `main.tsx`:
  2px radii, hairlines instead of shadows, rules between sidebar rows, chat
  header and terminal drawer, 1px focus outlines, 1.5px icon strokes, tabular
  numbers, hairline scrollbars. No colors: those stay in the theme.
- `apps/web/src/components/chat/ClaveContextMeter.tsx`, mounted in the composer
  footer and fed by `activeContextWindow` from `ChatView`. It reads
  `ContextWindowSnapshot` from `@t3tools/client-runtime`, the same value the
  thread details panel renders, and adds a 3px bar, the percentage in tabular
  figures and a tick at `autoCompactThreshold`.
- `clave/theme.json`: Pitch, the OLED theme. Not compiled into the bundle; it is
  installed through the theme system like any other.

## 4. Build

```sh
mise x node@26.14.0 -- corepack pnpm@12.26.0 install --filter "@t3tools/web..."
cd apps/web && mise x node@26.14.0 -- corepack pnpm@12.26.0 exec vp build
```

`vp` is `vite-plus`, a devDependency of the monorepo; the build uses Rolldown and
takes about 15s once the store is warm. Output: `apps/web/dist`, 285 MB across
2010 files.

## 5. Package

```sh
cd apps/web/dist && zip -q -r -9 clave-frontend-dist.zip . && sha256sum clave-frontend-dist.zip
```

The release asset is that archive, and `SHA256SUMS` holds its digest.

## Known limits

- No updater and no schedule. Updating means downloading the release again.
- Built against one nightly tag. A different desktop version may work and may
  not; the frontend calls the bridge the app exposes.
- Untested on Windows.
