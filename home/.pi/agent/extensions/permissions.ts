import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { lstat, realpath } from "node:fs/promises";
import { dirname, isAbsolute, relative, resolve, sep } from "node:path";

// TODO: Prevent mutation tools from executing if this extension
// fails to load or is disabled. Until then, manually verify the
// startup notification before using Pi.

// TODO: Enforce filesystem isolation at the OS level to protect
// against filesystem races and other path-validation bypasses.

export default function (pi: ExtensionAPI) {
  pi.on("session_start", async (_event, ctx) => {
    ctx.ui.notify("Permission extension loaded", "info");
  });

  pi.on("tool_call", async (event, ctx) => {
    const policy = classifyTool(event.toolName);
    if (!policy) {
      return {
        block: true,
        reason: `Tool '${event.toolName}' is not permitted`,
      };
    }

    if (policy.path !== "none") {
      const path =
        ("path" in event.input ? event.input.path : undefined) ??
        (policy.path === "optional" ? "." : undefined);

      if (
        typeof path !== "string" ||
        !(await isAuthorizedPath(ctx.cwd, path, policy.path === "create"))
      ) {
        return {
          block: true,
          reason: `Tool '${event.toolName}' cannot access a path outside the authorized workspace or a path that cannot be resolved`,
        };
      }
    }

    if (policy.decision === "allow") {
      return;
    }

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
  });
}

function classifyTool(toolName: string): ToolPolicy | undefined {
  switch (toolName) {
    case "read":
      return { decision: "allow", path: "required" };

    case "grep":
    case "find":
    case "ls":
      return { decision: "allow", path: "optional" };

    case "edit":
      return { decision: "ask", path: "required" };

    case "write":
      return { decision: "ask", path: "create" };

    case "bash":
      return { decision: "ask", path: "none" };

    default:
      return undefined;
  }
}

async function isAuthorizedPath(
  workspace: string,
  path: string,
  allowMissing = false,
): Promise<boolean> {
  // Reject empty paths and paths that Pi would normalize differently.
  if (
    !path ||
    path.startsWith("~") ||
    path.startsWith("@") ||
    path.startsWith("file://") ||
    /[\u00A0\u2000-\u200A\u202F\u205F\u3000]/.test(path)
  ) {
    return false;
  }

  try {
    const root = await realpath(workspace);
    const target = resolve(workspace, path);
    let candidate = target;

    // For new files, locate the nearest existing ancestor.
    while (true) {
      try {
        await lstat(candidate);
        break;
      } catch (error) {
        if (
          !allowMissing ||
          (error as NodeJS.ErrnoException).code !== "ENOENT"
        ) {
          return false;
        }
        const parent = dirname(candidate);
        if (parent === candidate) {
          return false;
        }
        candidate = parent;
      }
    }

    const canonical = await realpath(candidate);

    // Missing targets must have an existing directory ancestor.
    if (candidate !== target && !(await lstat(canonical)).isDirectory()) {
      return false;
    }

    const rel = relative(root, canonical);
    return !isAbsolute(rel) && rel !== ".." && !rel.startsWith(`..${sep}`);
  } catch {
    return false;
  }
}

type ToolPolicy = {
  decision: "allow" | "ask";
  path: "required" | "optional" | "create" | "none";
};
