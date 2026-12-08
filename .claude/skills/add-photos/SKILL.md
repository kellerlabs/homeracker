---
name: add-photos
description: >
  File photos the user dropped into the kellerlabs/assets checkout: unpack archives, rename and sort the images, push them to assets main and link them in the docs being worked on.
  USE FOR: "added pics in assets", "photos are in the assets folder", a zip or loose images at the assets repo root.
  DO NOT USE FOR: auto-generated render PNGs (`scadm export-png`), MakerWorld description extraction (use makerworld-description).
---

# 📸 Add Photos

Photos live in [kellerlabs/assets](https://github.com/kellerlabs/assets), never in source repos. See [image-hosting-assets-repo](../../../docs/decisions/image-hosting-assets-repo.md).

## 🔧 Workflow

1. **Find the drop**: `git status --short` in the assets checkout. Drops are untracked zips or images at the repo root.
2. **Unpack** each zip into its own empty scratch directory, outside the repo.
3. **Work out what the photos show**, looking at every image:
   - The current session comes first: the photos almost always show what the user just built or printed with the agent.
   - In a fresh session, infer the subject from existing models and docs, then ask the user to confirm the guess or say what it is.
   - Without a confident guess, ask the user for context on the photos before naming anything.
4. **Name** each image after what it shows, never after the camera file name:
   - Lowercase snake case, subject first, then sizes and variant: `base_inserts_25_32_60_magnets_set.jpg`, `painting_handle_top_setting_magnets_with_magnet_pen.jpg`.
   - Names stay free of trademarks the target repo avoids (Astronomican: no GW names, describe the model instead).
   - Keep a name the user already gave; only move the file.
5. **Sort** into `<repo>/models/<model>/` for the model the photos show, or `<repo>/img/` for repo-wide images. A new top-level repo folder needs its `LICENSE` and a line in the assets README's structure and licensing sections.
6. **Commit and push to assets `main`** directly. The `optimize-images` hook shrinks images on the first commit attempt; stage its output and commit again.
7. **Clean up**: delete the zip and the scratch directory after the push. `*.zip` is gitignored in assets so an archive never lands there.
8. **Check** every raw URL returns 200, then **link** the photos in the docs the user is working on, usually the model README's 📸 Catalog, as a table under the renders:

   ```markdown
   ![Magnets set](https://raw.githubusercontent.com/kellerlabs/assets/main/<repo>/models/<model>/<name>.jpg)
   ```

The doc change follows the source repo's normal review flow; only the assets push skips review.
