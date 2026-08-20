import CjCategoryCarousel from "../../components/cj-category-carousel";

export default <template>
  <CjCategoryCarousel
    @category={{@outletArgs.category}}
    @tag={{@outletArgs.tag}}
    @model={{@outletArgs.model}}
  />
</template>
