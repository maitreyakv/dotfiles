import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
  pi.on("session_start", async (_event, ctx) => {
    ctx.ui.notify("Permission extension loaded", "info");
  });

  pi.on("tool_call", async (event) => {
    switch (classifyTool(event.toolName)) {
      case "allow":
        return;

      case "ask":
        // TODO: Add UI confirmation dialog for tool approval
        return {
          block: true,
          reason: `Tool '${event.toolName}' requires approval`,
        };

      case "deny":
        return {
          block: true,
          reason: `Tool '${event.toolName}' is not permitted`,
        };
    }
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
    case "edit":
    case "write":
    case "bash":
      return "ask";

    // Deny everything else by default
    default:
      return "deny";
  }
}

type Decision = "allow" | "ask" | "deny";
