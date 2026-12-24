import { apiInitializer } from "discourse/lib/api";

// Core reloads combined tags when the tags change, but not the category.
export default apiInitializer((api) => {
  const route = api.container.lookup("route:tags.intersection");
  route.queryParams = {
    ...route.queryParams,
    categoryParam: { refreshModel: true },
  };
});
