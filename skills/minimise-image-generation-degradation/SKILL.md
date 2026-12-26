---
name: minimise-image-generation-degradation
description: >
    When: Generating, editing, outpainting, or removing backgrounds from images.
    Activation auto: load and apply the skill automatically whenever the skill's
    When condition matches. Purpose: Track image generation indices, pass
    counts, and canonical source lineage to avoid multi-pass degradation.
    Automatically track generation indices, per-image AI pass counts, canonical
    source lineage, and transparent background removal across iterative image
    edits so every output reports its Index and Passes automatically without
    multi-pass degradation
metadata:
    id: 137ed534-d82d-46ff-90b2-1f12f45d2eb8
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
    route: media-generation
    route-order: 1
    purpose: >-
        Track image generation indices, pass counts, and canonical source lineage to
        avoid multi-pass degradation. Automatically track generation indices,
        per-image AI pass counts, canonical source lineage, and transparent
        background removal across iterative image edits so every output reports its
        Index and Passes automatically without multi-pass degradation
    trigger: >-
        Generating, editing, outpainting, or removing backgrounds from images
    activation: auto
---

# minimise-image-generation-degradation

`metadata.id`: `137ed534-d82d-46ff-90b2-1f12f45d2eb8`

## Summary

Automatically track every image generation with a session-wide `Index` and a per-image `Passes` counter, defaulting to canonical-source single-pass edits while supporting explicit branching.

## When to Use

* Generating new images or editing/outpainting existing images
* Removing backgrounds or producing transparent cutouts
* Iterating on edges, framing, poses, or details while preserving source lineage
* Referencing prior outputs by number to branch or inspect pass depth

## Steps

1. Register each newly uploaded image as its own canonical source before running any edit.

2. Automatically assign a sequential `Index` starting at `1` for every image generation in the session without requiring the user to ask for tracking.

3. Automatically compute `Passes` for each image: set to `1` for a direct edit from the canonical source, or increment from the referenced prior output's `Passes` count only when the user explicitly requests or implies branching from that output.

4. Default every edit or background-removal request to the canonical source, accumulating prior constraints (transparency, edge cleanup, outpainting, pose or framing rules) into a single pass.

5. Report the metadata on every generation using this exact format:

```text
Index: `INTEGER_HERE`
Passes: `INTEGER_HERE`
```
