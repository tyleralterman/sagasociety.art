# How this site is built

The pages here (index.html, about/, apply/, manifesto/, 404.html) are built from one source page, the same
page that is published as the Claude artifact.

- `build_hosted.sh` is a copy of the build script. On T-DOG's Mac it lives at
  `~/personal-os/output/saga-site/build_hosted.sh` and reads `site/index.html` (the source), `baked_raw.json`
  (his words and dialogue from the artifact's database) and `site/media/` (his uploaded pictures and films).
- It adds the head tags, the `window.SAGA_BAKED` script and the noscript block, then writes the five pages.
- Threads without the Mac edit the built pages directly. All five pages must get the same edit.
- To get the source page back from a built page: remove the head block from `<base href="/" data-hosted>` through
  the SAGA_BAKED script, remove the noscript block, and restore the original title and thumbnail link.
