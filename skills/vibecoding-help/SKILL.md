---
name: vibecoding-help
description: Catch me up on something I've let Claude build or change without following closely. Use when I say I've been vibecoding, or ask what something is, what it holds or how it gets filled.
---

# vibecoding-help

I've let you drive and lost the thread. Describe the thing as if I'd never seen it, in the product's words. Read the code and prod first; don't answer from this conversation's memory.

- **What it is:** one line, the real-world thing it stands for, and its label in the UI.
- **What it holds:** the fields that matter, grouped, in plain words. Skip plumbing such as ids and region.
- **How it gets filled:** every path that creates or changes it: who or what, from where, and what state it starts in.
- **Who reads it:** what uses it downstream.
- **How much there is:** a count from prod, with its population.
- **How it touches our work:** where it meets what we're building now.

Point first, detail after. Cite `file:line` for each claim.
