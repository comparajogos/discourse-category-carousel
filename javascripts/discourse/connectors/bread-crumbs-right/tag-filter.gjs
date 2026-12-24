import Component from "@glimmer/component";
import { service } from "@ember/service";
import CjTagFilter from "../../components/cj-tag-filter";

export default class TagFilterConnector extends Component {
  static shouldRender(args, { site }) {
    return site.desktopView && args.showTagsSection && !args.editingCategory;
  }

  @service capabilities;
  @service router;

  get compact() {
    return !this.capabilities.viewport.xl;
  }

  get filterType() {
    return this.router.currentRoute?.attributes?.filterType;
  }

  get listTags() {
    return this.router.currentRoute?.attributes?.list?.topic_list?.tags;
  }

  <template>
    <li>
      <CjTagFilter
        @category={{@outletArgs.currentCategory}}
        @tag={{@outletArgs.tag}}
        @additionalTags={{@outletArgs.additionalTags}}
        @compact={{this.compact}}
        @tags={{this.listTags}}
        @noSubcategories={{@outletArgs.noSubcategories}}
        @filterType={{this.filterType}}
      />
    </li>
  </template>
}
