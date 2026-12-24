import Component from "@glimmer/component";
import { cached } from "@glimmer/tracking";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { modifier } from "ember-modifier";
import DiscourseURL from "discourse/lib/url";
import dConcatClass from "discourse/ui-kit/helpers/d-concat-class";
import DSelectTagFilter from "discourse/ui-kit/select/recipes/tags/d-select-tag-filter";
import { i18n } from "discourse-i18n";
import filteredUrl from "../lib/filtered-url";
import { displayName, isNone, shortName } from "../lib/tag-names";

/** Core's tag filter, holding every tag of the list and keeping its category. */
export default class CjTagFilter extends Component {
  @service routeFocus;
  @service router;
  @service site;

  // Each list renders its own filter, so the next one takes the focus.
  claimFocus = modifier((element) => {
    // On desktop the select takes focus in its input.
    const target = element.hasAttribute("tabindex")
      ? element
      : element.querySelector("input[role=combobox]");
    if (target) {
      this.routeFocus.claim("cj-tag-filter", target);
    }
  });

  // Core drops the description of a tag already held.
  known = (record) =>
    record.description
      ? record
      : this.tags.find(({ name }) => name === record.name) || record;

  nameOf = (record) =>
    isNone(record)
      ? i18n(themePrefix("tag_filter.untagged"))
      : displayName(this.known(record));

  isDescription = (record) =>
    this.nameOf(record) === this.known(record).description?.trim();

  get texts() {
    const prompt = i18n(themePrefix("tag_filter.prompt"));
    return {
      ariaLabel: prompt,
      placeholder: this.args.compact
        ? i18n(themePrefix("tag_filter.label"))
        : prompt,
      addMoreTags: i18n(themePrefix("tag_filter.add")),
    };
  }

  @cached
  get tags() {
    const { tag, additionalTags, tags } = this.args;
    const known = [...(tags || []), ...(this.site.top_tags || [])];
    return [tag, ...(additionalTags || []).map((name) => ({ name }))]
      .filter(Boolean)
      .map((held) => ({
        id: held.id,
        name: held.name,
        slug: held.slug,
        ...known.find(({ name }) => name === held.name),
      }));
  }

  @action
  change(tags) {
    const chosen = new Map(
      tags
        .map((tag) => tag.target_tag ?? tag)
        // Untagged topics can't also have a tag.
        .filter((tag) => tags.length === 1 || !isNone(tag))
        .map((tag) => [tag.name, tag])
    );
    this.routeFocus.focusAfterRouteChange("cj-tag-filter");
    DiscourseURL.routeTo(
      filteredUrl({
        category: this.args.category,
        tags: [...chosen.values()],
        noSubcategories: this.args.noSubcategories,
        filterType: this.args.filterType,
        period: this.router.currentRoute?.queryParams?.period,
      })
    );
  }

  <template>
    <DSelectTagFilter
      class="cj-tag-filter"
      {{this.claimFocus}}
      @contentClass="cj-tag-filter-menu"
      @categoryId={{@category.id}}
      @identifier="cj-tag-filter"
      @maxVisibleChips={{2}}
      @multiple={{true}}
      @onChange={{this.change}}
      @showCounts={{false}}
      @texts={{this.texts}}
      @value={{this.tags}}
    >
      <:option as |option|>
        <span
          class={{dConcatClass
            "cj-tag-filter__name"
            (if (this.isDescription option.record) "is-description")
          }}
        >{{this.nameOf option.record}}</span>
        {{#if option.record.target_tag}}
          <span class="synonym-hint">→
            {{this.nameOf option.record.target_tag}}</span>
        {{/if}}
      </:option>
      <:selection as |option|>{{shortName
          (this.nameOf option.record)
        }}</:selection>
    </DSelectTagFilter>
  </template>
}
