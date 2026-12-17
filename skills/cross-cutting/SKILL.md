---
name: cross-cutting
description: Decide a feature that several kinds of email or text share once, and have each take that decision. Use when writing or reviewing code that adds or changes one.
---

# Cross-cutting

A feature that several kinds of email or text share, such as the donate ask, the year in a subject or the send time,
is decided in one place. Each email takes the decision from there and only renders it. An email that hard-codes its
own answer (`contributionAsk = null`) or adds its own condition is a second rule. Enough of those and the code turns
to spaghetti: nobody can maintain it, and a feature is supported in some emails and not others, so nobody can say which
family sees what.

Adding a kind of email, route each feature its siblings share through that feature's home. Changing a feature for one
kind, change the home's rule, keyed on what makes that kind differ, not the email.

In review, name the feature, its home and the email deciding on its own.
