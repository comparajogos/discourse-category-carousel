# Compara Jogos Category Carousel

A compact category-navigation rail for Discourse discovery topic lists.

The component replaces redundant category entry points with one horizontal rail:

- hides the Categories section in the sidebar;
- hides the category and tag choosers;
- adds a filter for one or more games or tags, beside the views on desktop and
  in the rail on mobile;
- removes the Categories tab from discovery navigation.

The rail mirrors the category membership and ordering of Discourse's sidebar
category section: a signed-in user's configured categories, administrator
defaults for anonymous users, or the same top-category fallback used by core.
It also reuses the sidebar's live new/unread tracking semantics, including the
user's numeric-count versus dot preference. It does not add a permanent
`Todos`/`All` item: having no selected category is the all-categories state.
Selecting a category preserves the current topic-list filter, and selecting
the pushed active category again clears only the category filter.

Overflow behavior comes from Discourse's native `DHorizontalOverflowNav`,
including edge fades, previous/next controls, pointer and touch scrolling, and
automatic centering of the active item. The component keeps real links,
localized accessible labels, `aria-current`, visible keyboard focus, and
reduced-motion behavior. Styling is intentionally quiet and compact and uses
Discourse and Compara Jogos theme tokens instead of replacing native topic-list
semantics.

## Installation

Install this repository as a theme component and attach it to the active forum
theme. The `tag_names` setting names tags that are not games. No category
duplication is required; the carousel reads the
categories already available to the current user from Discourse.

Category prefixes follow each category's native Discourse configuration:
configured icons or emoji are shown when available, with the category color
marker as the fallback.

On mobile, the `Categorias` label moves above the rail to preserve horizontal
space. When a category is selected, its native description appears beneath the
rail (one line on desktop, up to two on mobile) when a description exists.

## Compatibility

Requires a Discourse build from 23 December 2026 or later. The tag filter uses
core's experimental `DSelectTagFilter`, so check it after core updates. Install
the matching Compara Jogos theme first.
