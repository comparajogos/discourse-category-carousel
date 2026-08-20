import { apiInitializer } from "discourse/lib/api";

export default apiInitializer((api) => {
  api.registerValueTransformer("navigation-items", ({ value }) =>
    value.filter((item) => item.name !== "categories")
  );
});
