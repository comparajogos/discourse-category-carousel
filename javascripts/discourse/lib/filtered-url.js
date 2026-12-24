import getURL from "discourse/lib/get-url";
import { getCategoryAndTagUrl } from "discourse/lib/url";

export function isNone(tag) {
  return tag?.name === "none";
}

/** Keeps the list's current filter, and Top's period, across a scope change. */
export default function filteredUrl({
  category,
  tags = [],
  filterType,
  period,
  noSubcategories,
}) {
  if (tags.length > 1) {
    // Core lists tag intersections by latest only.
    const names = tags.map(({ name }) => encodeURIComponent(name)).join("/");
    const scope = category ? `?category=${category.id}` : "";
    return getURL(`/tags/intersection/${names}${scope}`);
  }

  const [tag] = tags;
  const baseUrl = getCategoryAndTagUrl(
    category,
    !noSubcategories,
    // A tag model keeps its fields on getters, which a spread would drop.
    tag && { id: tag.id, name: tag.name, slug: tag.slug || tag.name }
  );
  // Core looks up a tag it only has by name, from its shortest address.
  if (!filterType || (tag && !tag.id && !isNone(tag))) {
    return baseUrl;
  }

  let url;
  if (category || tag) {
    url = `${baseUrl.replace(/\/$/, "")}/l/${filterType}`;
  } else {
    url = getURL(`/${filterType}`);
  }

  if (filterType === "top" && period) {
    url += `?period=${encodeURIComponent(period)}`;
  }

  return url;
}
