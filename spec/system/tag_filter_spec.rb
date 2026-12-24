# frozen_string_literal: true

RSpec.describe "Tag filter" do
  fab!(:category) { Fabricate(:category, name: "Regras", description: "Dúvidas de regras") }
  fab!(:game) do
    Fabricate(
      :tag,
      name: "seti-busca-por-inteligencia-extraterrestre",
      description: "SETI: Busca por Inteligência Extraterrestre",
    )
  end
  fab!(:files) { Fabricate(:tag, name: "arquivo", description: "Arquivos da comunidade") }
  fab!(:match) { Fabricate(:topic, category: category, tags: [game, files]) }
  fab!(:game_only) { Fabricate(:topic, category: category, tags: [game]) }
  fab!(:elsewhere) { Fabricate(:topic, category: Fabricate(:category), tags: [game, files]) }

  before do
    upload_theme_component
    SiteSetting.tagging_enabled = true
    SiteSetting.default_navigation_menu_categories = category.id.to_s
  end

  def pick(name)
    find(".cj-tag-filter").click
    find("[role=option]", text: name).click
  end

  def expect_topics(*topics)
    expect(page).to have_css(".topic-list-item", count: topics.size)
    topics.each { |topic| expect(page).to have_css("[data-topic-id='#{topic.id}']") }
  end

  shared_examples "combining tags" do
    it "combines tags inside the category and removes them again" do
      visit(category.url)
      expect(page).to have_css(".cj-tag-filter", count: 1)

      pick("SETI: Busca por Inteligência Extraterrestre")
      expect_topics(match, game_only)
      expect(find(".cj-tag-filter")).to have_text(game.name)

      pick("arquivo")
      expect(page).to have_current_path(
        "/tags/intersection/#{game.name}/arquivo?category=#{category.id}",
      )
      expect_topics(match)
      expect(page).to have_css(".cj-category-carousel__link.active", text: "Regras")

      pick("arquivo")
      expect_topics(match, game_only)

      pick(game.name)
      expect(page).to have_current_path("#{category.url}/l/latest")
      expect(page).to have_css(".cj-tag-filter[data-value='']")
    end
  end

  shared_examples "changing category" do
    it "reloads a combination when its category changes" do
      other = elsewhere.category
      SiteSetting.default_navigation_menu_categories = "#{category.id}|#{other.id}"
      visit("/tags/intersection/#{game.name}/arquivo?category=#{category.id}")
      expect_topics(match)
      find(".cj-category-carousel__link[data-category-id='#{other.id}']").click
      expect_topics(elsewhere)
      find(".cj-category-carousel__link.active[data-category-id='#{other.id}']").click
      expect_topics(match, elsewhere)
    end

    it "keeps a single tag when the category changes" do
      visit("/tag/#{game.slug_for_url}/#{game.id}")
      find(".cj-category-carousel__link[data-category-id='#{category.id}']").click
      expect(page).to have_current_path(
        "/tags/c/#{category.slug}/#{category.id}/#{game.slug_for_url}/#{game.id}/l/latest",
      )
      expect_topics(match, game_only)
      find(".cj-category-carousel__link.active").click
      expect(page).to have_current_path("/tag/#{game.slug_for_url}/#{game.id}/l/latest")
      expect_topics(match, game_only, elsewhere)
    end

    it "removes a tag when the other isn't a top tag" do
      SiteSetting.max_tags_in_filter_list = 1
      Fabricate.times(4, :topic, tags: [files, Fabricate(:tag, name: "video")])
      Tag.ensure_consistency!
      visit("/tags/intersection/arquivo/#{game.name}")
      expect(find(".cj-tag-filter")).to have_text(game.name)
      pick("arquivo")
      expect_topics(match, game_only, elsewhere)
      expect(page).to have_current_path("/tag/#{game.slug_for_url}/#{game.id}/l/latest")
      expect(find(".cj-tag-filter")).to have_text(game.name)
    end

    it "keeps one tag when its synonym is picked" do
      Fabricate(:tag, name: "outro-seti", target_tag: game)
      visit("/tag/#{game.slug_for_url}/#{game.id}")
      find(".cj-tag-filter").click
      page.send_keys("outro-seti")
      find("[role=option]", text: "outro-seti").click
      expect(page).to have_current_path("/tag/#{game.slug_for_url}/#{game.id}/l/latest")
      expect_topics(match, game_only, elsewhere)
    end
  end

  it "finds a game by the name it goes by" do
    visit("/latest")
    find(".cj-tag-filter").click
    # Filled at once, as a first letter alone would already list the game.
    find(".cj-tag-filter input").set("SETI: Busca por Inteligência")
    find("[role=option]", text: "SETI: Busca por Inteligência Extraterrestre").click
    expect_topics(match, game_only, elsewhere)
  end

  it "gives the focus back to the filter after a pick" do
    visit("/latest")
    pick("arquivo")
    expect(page).to have_css(".cj-tag-filter", text: "arquivo")
    expect(page).to have_css(".cj-tag-filter:focus, .cj-tag-filter :focus")
    expect(page).to have_no_css("[role=option]")
  end

  include_examples "combining tags"
  include_examples "changing category"

  context "when on mobile", mobile: true do
    include_examples "combining tags"
    include_examples "changing category"
  end
end
