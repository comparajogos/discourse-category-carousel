import { apiInitializer } from "discourse/lib/api";
import tagQuery from "../lib/tag-query";

export default apiInitializer((api) => {
  api.registerValueTransformer("d-select-extensions", ({ value: selects }) => {
    selects.forIdentifier("cj-tag-filter", (spec) => {
      spec.load(
        (load) =>
          (filter, ...rest) =>
            load(tagQuery(filter), ...rest)
      );
    });
  });
});
