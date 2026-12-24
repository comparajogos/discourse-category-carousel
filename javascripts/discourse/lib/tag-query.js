/** Spells a game's name as its tag, which is all that core searches. */
export default function tagQuery(text) {
  return (
    text
      .replaceAll("ª", "a")
      .replaceAll("º", "o")
      .normalize("NFD")
      .replace(/[^\p{L}\p{N}_\s-]/gu, "")
      .replace(/[\s-]+/g, "-")
      .replace(/^-+|-+$/g, "") || text
  );
}
