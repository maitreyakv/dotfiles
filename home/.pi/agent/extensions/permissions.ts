import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

// TODO: Ensure mutation tools cannot execute if this extension fails to load or is disabled. Until then, manually verify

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
}

function classifyTool(toolName: string): Decision {
  // Tools that are safe to run without approval (i.e. read-only tools)
  switch (toolName) {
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
