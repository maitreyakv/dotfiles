import {
  createBashToolDefinition,
  createEditToolDefinition,
  createWriteToolDefinition,
  type ExtensionAPI,
} from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
  pi.on("session_start", async (_event, ctx) => {
    ctx.ui.notify("Permission extension loaded", "info");
  });

  pi.on("tool_call", async (event, ctx) => {
    switch (classifyTool(event.toolName)) {
      case "allow":
        return;

      case "ask": {
        if (!ctx.hasUI) {
          return {
            block: true,
            reason: `Tool '${event.toolName}' requires interactive approval`,
          };
        }

        const approved = await ctx.ui.confirm(
          `Approve '${event.toolName}'?`,
          JSON.stringify(event.input, null, 2),
        );
        if (approved !== true) {
          return {
            block: true,
            reason: `Tool '${event.toolName}' rejected by user`,
          };
        }
        return;
      }

      case "deny":
        return {
          block: true,
          reason: `Tool '${event.toolName}' is not permitted`,
        };
    }
  });

  const cwd = process.cwd();

  pi.registerTool({
    ...createWriteToolDefinition(cwd),
    name: "approved_write",
    label: "Approved write",
    promptSnippet: "Create or completely rewrite a file",
    promptGuidelines: ["Use approved_write for new files or complete rewrites."],
  });

  pi.registerTool({
    ...createEditToolDefinition(cwd),
    name: "approved_edit",
    label: "Approved edit",
    promptSnippet: "Make targeted modifications to an existing file",
    promptGuidelines: ["Use approved_edit for targeted modifications to existing files."],
  });

  pi.registerTool({
    ...createBashToolDefinition(cwd),
    name: "approved_bash",
    label: "Approved bash",
    promptSnippet: "Execute a shell command with user approval",
    promptGuidelines: ["Use approved_bash to execute shell commands."],
  });
}

function classifyTool(toolName: string): Decision {
  switch (toolName) {
    // Tools that are safe to run without approval (i.e. read-only tools)
    case "read":
    case "grep":
    case "find":
    case "ls":
      return "allow";

    // Tools that require manual approval
    case "approved_edit":
    case "approved_write":
    case "approved_bash":
      return "ask";

    // Deny everything else by default
    default:
      return "deny";
  }
}

type Decision = "allow" | "ask" | "deny";
