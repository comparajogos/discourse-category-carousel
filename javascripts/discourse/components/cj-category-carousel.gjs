import Component from "@glimmer/component";
import { cached } from "@glimmer/tracking";
import { service } from "@ember/service";
import categoryVariables from "discourse/helpers/category-variables";
import { canDisplayCategory } from "discourse/lib/sidebar/helpers";
import CategorySectionLink from "discourse/lib/sidebar/user/categories-section/category-section-link";
import { applyValueTransformer } from "discourse/lib/transformer";
import Category from "discourse/models/category";
import { or } from "discourse/truth-helpers";
import DHorizontalOverflowNav from "discourse/ui-kit/d-horizontal-overflow-nav";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import dReplaceEmoji from "discourse/ui-kit/helpers/d-replace-emoji";
import { i18n } from "discourse-i18n";
import filteredUrl from "../lib/filtered-url";
import CjTagFilter from "./cj-tag-filter";

const TOP_SIDEBAR_CATEGORIES_TO_SHOW = 5;

export default class CjCategoryCarousel extends Component {
  @service currentUser;
  @service router;
  @service site;
  @service siteSettings;
  @service topicTrackingState;

  constructor() {
    super(...arguments);

    this.trackingCallbackId = this.topicTrackingState.onStateChange(() => {
      this.sectionLinks.forEach((sectionLink) => sectionLink.refreshCounts());
    });
  }

  willDestroy() {
    super.willDestroy(...arguments);
    this.topicTrackingState.offStateChange(this.trackingCallbackId);
  }

  get filterType() {
    return this.args.model?.filterType;
  }

  get categories() {
    const selectedCategories = this.selectedSidebarCategories;
    const shouldSort = Boolean(
      this.currentUser || this.defaultSidebarCategoryIds.length
    );

    if (!shouldSort) {
      return selectedCategories;
    }

    const selectedIds = new Set(
      selectedCategories.map((category) => category.id)
    );
    const categories = [...this.site.categories];

    if (!this.siteSettings.fixed_category_positions) {
      categories.sort((a, b) => a.name.localeCompare(b.name));
    }

    return Category.sortCategories(categories).filter(
      (category) =>
        selectedIds.has(category.id) &&
        canDisplayCategory(category.id, this.siteSettings)
    );
  }

  get defaultSidebarCategoryIds() {
    if (this.currentUser) {
      return [];
    }

    const raw = this.siteSettings.default_navigation_menu_categories;
    const ids = raw ? raw.split("|").map((id) => parseInt(id, 10)) : [];

    return applyValueTransformer("sidebar-anonymous-default-categories", ids);
  }

  get selectedSidebarCategories() {
    const categoryIds = this.currentUser?.sidebarCategoryIds?.length
      ? this.currentUser.sidebarCategoryIds
      : this.defaultSidebarCategoryIds;

    if (categoryIds.length) {
      return Category.findByIds(categoryIds).filter((category) =>
        canDisplayCategory(category.id, this.siteSettings)
      );
    }

    return (this.site.categoriesList || [])
      .filter(
        (category) =>
          !category.parent_category_id &&
          canDisplayCategory(category.id, this.siteSettings)
      )
      .slice(0, TOP_SIDEBAR_CATEGORIES_TO_SHOW);
  }

  get shouldRender() {
    return Boolean(this.filterType && this.categories.length);
  }

  @cached
  get sectionLinks() {
    return this.categories.map(
      (category) =>
        new CategorySectionLink({
          category,
          currentUser: this.currentUser,
          topicTrackingState: this.topicTrackingState,
        })
    );
  }

  get items() {
    return this.sectionLinks.map((sectionLink) => {
      const category = sectionLink.category;
      const active = category.id === this.args.category?.id;
      const activeCountable = sectionLink.activeCountable;
      const activityCount = activeCountable
        ? sectionLink[activeCountable.propertyName]
        : 0;

      return {
        active,
        activityCount,
        category,
        emoji:
          category.style_type === "emoji" && category.emoji
            ? `:${category.emoji}:`
            : null,
        href: this.filteredUrl(active ? null : category),
        icon:
          category.style_type === "icon" && category.icon
            ? category.icon
            : null,
        showActivityCount: Boolean(sectionLink.showCount && activityCount),
        showActivityDot: Boolean(!sectionLink.showCount && activityCount),
      };
    });
  }

  get activeDescription() {
    return this.args.category?.description_text?.trim();
  }

  // Wider screens keep the tag filter beside the list's views.
  get showTagFilter() {
    return this.site.mobileView && this.siteSettings.tagging_enabled;
  }

  get tags() {
    return [
      this.args.tag,
      ...(this.args.model?.additionalTags || []).map((name) => ({ name })),
    ].filter(Boolean);
  }

  get listTags() {
    return this.args.model?.list?.topic_list?.tags;
  }

  filteredUrl(category) {
    return filteredUrl({
      category,
      tags: this.tags,
      filterType: this.filterType,
      period: this.router.currentRoute?.queryParams?.period,
    });
  }

  <template>
    {{! template-lint-disable no-html-comments }}
    <!--
      THESIS: Category navigation is one compact, personalized sidebar replacement, not duplicated sidebar, dropdown, and page links.
      OWN-WORLD: Native Discourse overflow behavior with Compara Jogos compact pills, category color, and blue-tinted states.
      STORY: Scan curated categories and their activity, move laterally without losing the list mode, then click the pushed pill to clear it.
      FIRST VIEWPORT: A compact rail and selected-category context sit between discovery controls and topics; overflow controls occupy its physical edges.
      FORM: User-confirmed local extension, key cj-category-carousel-20260820.
      FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
    -->
    {{#if this.shouldRender}}
      <div class="container cj-category-carousel">
        <span class="cj-category-carousel__title" aria-hidden="true">
          {{i18n (themePrefix "category_carousel.label")}}
        </span>
        <div
          class="cj-category-carousel__content
            {{if @category 'is-category-selected'}}"
        >
          <DHorizontalOverflowNav
            @ariaLabel={{i18n (themePrefix "category_carousel.label")}}
            class="cj-category-carousel__list"
          >
            {{#each this.items key="category.id" as |item|}}
              <li
                class="cj-category-carousel__item
                  {{if item.active 'is-active'}}
                  {{if item.category.parent_category_id 'is-subcategory'}}"
              >
                <a
                  href={{item.href}}
                  class="cj-category-carousel__link {{if item.active 'active'}}"
                  style={{categoryVariables item.category}}
                  aria-current={{if item.active "page"}}
                  aria-describedby={{if
                    item.active
                    (if
                      this.activeDescription "cj-category-carousel-description"
                    )
                  }}
                  aria-label={{if
                    item.active
                    (if
                      item.activityCount
                      (i18n
                        (themePrefix
                          "category_carousel.remove_filter_with_activity"
                        )
                        categoryName=item.category.name
                        count=item.activityCount
                      )
                      (i18n
                        (themePrefix "category_carousel.remove_filter")
                        categoryName=item.category.name
                      )
                    )
                    (if
                      item.activityCount
                      (i18n
                        (themePrefix "category_carousel.category_with_activity")
                        categoryName=item.category.name
                        count=item.activityCount
                      )
                      item.category.name
                    )
                  }}
                  data-category-id={{item.category.id}}
                >
                  {{#if item.icon}}
                    {{dIcon
                      item.icon
                      class="cj-category-carousel__icon"
                      title=null
                    }}
                  {{else if item.emoji}}
                    <span
                      class="cj-category-carousel__emoji"
                      aria-hidden="true"
                    >
                      {{dReplaceEmoji item.emoji}}
                    </span>
                  {{else}}
                    <span
                      class="cj-category-carousel__color"
                      aria-hidden="true"
                    ></span>
                  {{/if}}
                  <span class="cj-category-carousel__label">
                    {{item.category.name}}
                  </span>
                  {{#if item.activityCount}}
                    <span
                      class="cj-category-carousel__activity
                        {{if item.showActivityDot 'is-dot'}}"
                      aria-hidden="true"
                    >
                      {{#if item.showActivityCount}}
                        {{item.activityCount}}
                      {{/if}}
                    </span>
                  {{/if}}
                </a>
              </li>
            {{/each}}
          </DHorizontalOverflowNav>

          {{#if (or this.activeDescription this.showTagFilter)}}
            <div
              class="cj-category-carousel__context
                {{if @tag 'is-tag-selected'}}"
            >
              {{#if this.activeDescription}}
                <p
                  id="cj-category-carousel-description"
                  class="cj-category-carousel__description"
                >
                  {{this.activeDescription}}
                </p>
              {{/if}}
              {{#if this.showTagFilter}}
                <CjTagFilter
                  @category={{@category}}
                  @tag={{@tag}}
                  @additionalTags={{@model.additionalTags}}
                  @tags={{this.listTags}}
                  @noSubcategories={{@model.noSubcategories}}
                  @filterType={{this.filterType}}
                  @compact={{this.activeDescription}}
                />
              {{/if}}
            </div>
          {{/if}}
        </div>
      </div>
    {{/if}}
  </template>
}
