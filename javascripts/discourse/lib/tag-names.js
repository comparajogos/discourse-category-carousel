const NONE = "none";

function fold(text) {
  return text
    .normalize("NFD")
    .replace(/\p{M}/gu, "")
    .toLowerCase()
    .replace(/[^\p{L}\p{N}]+/gu, " ")
    .trim();
}

function configuredNames() {
  return new Map(
    (settings.tag_names || "")
      .split("|")
      .map((entry) => entry.split(":").map((part) => part.trim()))
      .filter(([name, label]) => name && label)
  );
}

export function isNone(tag) {
  return tag?.name === NONE;
}

/**
 * Game tags keep the game's real name in their description. Other tags use it
 * for a sentence, which doesn't spell the tag.
 */
export function displayName(tag) {
  const configured = configuredNames().get(tag.name);
  if (configured) {
    return configured;
  }

  const description = tag.description?.trim();
  return description &&
    fold(description).replaceAll(" ", "") === fold(tag.name).replaceAll(" ", "")
    ? description
    : tag.name;
}

/** Drops a long name's subtitle, where the full name wouldn't fit. */
export function shortName(name) {
  return name.length > 20 ? name.split(/:| [-–—(]/)[0].trim() : name;
}
