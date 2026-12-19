// Turns the text an issue form renders into the text AGENTS.md asks for:
// `##` sections, no Priority section, no empty optional section.
const SECTIONS = ["Outcome", "Problem", "Reproduction", "Cause", "Scope", "Out of scope", "Decisions needed", "Acceptance", "Related"];
const OPTIONAL = ["Cause", "Out of scope", "Decisions needed", "Related"];

module.exports = function issueForm(text) {
  const lines = (text || "").replace(/\r\n/g, "\n").split("\n");
  // Every form starts with the Priority dropdown. Any other text was not written by a form: leave it.
  if (lines[0] !== "### Priority") return { priority: null, body: null };
  const parts = [];
  for (const line of lines) {
    const name = (line.match(/^### (.+?)\s*$/) || [])[1];
    // shortcut: a section name inside a code block also starts a section; parse fences when that bites.
    if (!parts.length || SECTIONS.includes(name)) parts.push({ name, lines: [] });
    else parts[parts.length - 1].lines.push(line);
  }
  const [first, ...rest] = parts.map((part) => ({ name: part.name, text: part.lines.join("\n").trim() }));
  return {
    priority: (first.text.match(/^(P[0-3])\b/) || [])[1] || null,
    body: rest
      // GitHub requires a field in public repositories only, so a required section can be empty too.
      // It stays: an empty required section must be seen.
      .filter((part) => !(OPTIONAL.includes(part.name) && part.text === "_No response_"))
      .map((part) => `## ${part.name}\n\n${part.text}`)
      .join("\n\n"),
  };
};
module.exports.SECTIONS = SECTIONS;
