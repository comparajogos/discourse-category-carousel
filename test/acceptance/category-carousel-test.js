import { click, currentURL, visit } from "@ember/test-helpers";
import { test } from "qunit";
import Site from "discourse/models/site";
import {
  acceptance,
  exists,
  updateCurrentUser,
} from "discourse/tests/helpers/qunit-helpers";

acceptance("Compara Jogos category carousel", function (needs) {
  needs.user({
    sidebar_category_ids: [],
    unified_new_enabled: false,
    user_option: {
      sidebar_show_count_of_new_items: true,
    },
  });

  needs.settings({
    allow_uncategorized_topics: true,
    navigation_menu: "sidebar",
  });

  test("replaces redundant category navigation on topic lists", async function (assert) {
    const categories = Site.current().categoriesList.slice(0, 2);
    updateCurrentUser({
      sidebar_category_ids: categories.map((category) => category.id),
    });

    await visit("/latest");

    assert.true(exists(".cj-category-carousel"), "the category rail renders");
    assert
      .dom(".cj-category-carousel__content")
      .doesNotHaveClass(
        "is-category-selected",
        "the unfiltered rail exposes its state"
      );
    assert.dom(".cj-category-carousel__title").hasText("Categories");
    assert
      .dom(".cj-category-carousel__title a")
      .doesNotExist("the rail label is non-interactive");
    assert
      .dom(".cj-category-carousel__link")
      .exists(
        { count: categories.length },
        "only the user's sidebar categories are linked"
      );
    categories.forEach((category) => {
      assert
        .dom(`.cj-category-carousel__link[data-category-id="${category.id}"]`)
        .exists(`${category.name} is included from the sidebar configuration`);
    });
    assert
      .dom('.navigation-container a[href="/categories"]')
      .doesNotExist("the Categories tab is removed");
  });

  test("selecting and reselecting a category preserves the list filter", async function (assert) {
    const category = Site.current().categoriesList.find(({ id }) => id === 1);
    category.set("description_text", "The category description.");
    updateCurrentUser({ sidebar_category_ids: [category.id] });

    this.container.lookup("service:topic-tracking-state").loadStates([
      {
        topic_id: 91,
        highest_post_number: 3,
        last_read_post_number: 2,
        created_at: "2026-08-20T12:00:00.000Z",
        category_id: category.id,
        notification_level: 2,
        created_in_new_period: false,
        treat_as_new_topic_start_date: "2026-08-01T12:00:00.000Z",
      },
    ]);

    await visit(`/c/${category.slug}/${category.id}/l/latest`);

    assert.strictEqual(
      currentURL(),
      `/c/${category.slug}/${category.id}/l/latest`,
      "the category list loaded"
    );
    assert
      .dom(".cj-category-carousel__content")
      .hasClass("is-category-selected", "the filtered rail exposes its state");
    assert
      .dom(`.cj-category-carousel__link[data-category-id="${category.id}"]`)
      .hasClass("active")
      .hasAttribute("aria-current", "page")
      .hasAttribute("href", "/latest")
      .hasAttribute(
        "aria-label",
        `Remove ${category.name} filter, 1 new or unread topics`
      );
    assert
      .dom(".cj-category-carousel__activity")
      .hasText("1", "the sidebar unread count is shown");
    assert
      .dom(".cj-category-carousel__description")
      .hasText(
        "The category description.",
        "the selected category description is shown"
      );
    assert
      .dom(".cj-category-carousel__clear")
      .doesNotExist("the description has no redundant clear action");
    assert
      .dom(
        `.cj-category-carousel__link[data-category-id="${category.id}"] .d-icon-xmark`
      )
      .doesNotExist("the pushed state does not add a visual remove icon");

    await click(
      `.cj-category-carousel__link[data-category-id="${category.id}"]`
    );

    assert.strictEqual(
      currentURL(),
      "/latest",
      "the selected category pill clears the filter"
    );
  });
});
