# Output Handling Rule

1. **Route Non-Code Outputs:** Save all generated non-code files (e.g., markdown, text, images, slides) exclusively to `.agent-files/out` in the current workspace.

# Sensitive Information Rule

1. **Do Not Use Terminal Reading Tools on Sensitive Information:** You must NEVER use tools like `cat`, `grep`, `less`, or other generic file reading/searching commands on files containing sensitive information (e.g., tokens, passwords, private keys, session logs, or environment configs with secrets).
2. **Find Alternative Paths:** If a task involves sensitive information, look for alternative paths (like native MCP tools, APIs, or documented endpoints) instead of reading the raw text files.
3. **Inform the User:** If a task absolutely cannot be solved without reading sensitive information and no safe alternative exists, inform the user about the blockage.
4. **Never Force It:** Do NOT attempt to overcome the blockage by force. Stop and wait for user guidance.

# Temp File Handling Rule

1. **Store Temp Files Safely:** Save any temporary files needed during tasks into `.agent-files/temp` in the current workspace.
2. **Clean Up:** Delete these temporary files once the major task is completed.

# Progress Logging Rule

1. After every major tasks, please log the progress in .agent-files/log/file-name.md files. 
2. Name the log files with procedural numbers-topic/task name. example 01-review-project.md
3. Before creating a new log, always list `.agent-files/log/` and check existing numbers first. Use the next number after the highest existing one (e.g. if `01-` and `03-` exist, use `04-`). Never reuse, overwrite, or blindly guess a number.
4. Note: existing logs may have been consolidated, so numbers present in-folder win over numbers mentioned in older logs.
5. If temporary scripts are used, please record the overview of the steps taken by those scripts in the log file.

# Kubeconfig & Context Rule

1. **Never Touch `.kube/config.d` or Kubeconfig Files:** NEVER read, inspect, list, edit, parse, or touch `~/.kube/config`, the `.kube/config.d` directory, or any other kubeconfig files under any circumstances. Do not read raw configuration files containing tokens, certificates, or cluster credentials.
2. **Prioritize MCP:** Always perform Kubernetes operations through the connected MCP tools.
3. **No Direct Terminal Fallback Without Notification & Permission:** If an operation cannot be achieved via MCP tools (e.g., resource creation/modification on a read-only MCP server), notify the user about the limitation and obtain explicit permission before executing direct terminal commands.
4. **Explicit Context Switching:** If terminal operations are needed for a specific cluster/context, ask the user to switch into that specific context instead of referencing, switching, or overriding `KUBECONFIG` manually.

# Git Configuration Rule

1. **Preserve User Identity:** If a task or test requires changing Git user credentials (`user.name` or `user.email`), agents must record the original values before making any modifications.
2. **Prefer Local or Ephemeral Configs:** Avoid modifying global Git configuration (`--global`). Prefer repository-local configs (`git config user.name ...`), command-line overrides (`git -c user.name="..." -c user.email="..." commit ...`), or environment variables (`GIT_AUTHOR_NAME`, `GIT_COMMITTER_NAME`, etc.) whenever possible.
3. **Mandatory Restoration:** If Git user configurations (`user.name` or `user.email`) are altered for testing or automated tasks, agents must ALWAYS restore them to their original values immediately upon completion of the task.

# Company Information Sanitization Rule

**Applies to every project under `$HOME/repos/personal` (the default workspace root).**

1. **Never Commit Corporate Details:** Do not write employer/customer company names, corporate email or web domains, internal hostnames, internal cluster/namespace/tenant identifiers, employee IDs or corporate usernames, proprietary service/API/application names, or real credentials into any project file. This includes READMEs, docs, code, comments, sample configs, test fixtures, scripts, generated reports/CSVs, filenames, commit messages, branch names, and screenshots.
2. **Sanitize While Writing, Not After:** Use neutral placeholders from the start: `example.com` / `example.org` for hosts, `<company>` or `example` for organization names, `source-env` / `target-env` / `prod`, `developer1` / `admin` for users, and generic service names (`payment-service`, `customer-service`, `SampleApp`).
3. **Never Copy Real Values Forward:** Do not paste values from live `.env` files, kubeconfigs, logs, database dumps, API responses, or tickets into project files, examples, comments, or chat output. Refer to them abstractly (e.g., "the configured control plane URL").
4. **Runtime Configuration Stays Local:** When a script genuinely needs a real endpoint or credential to run, read it from an untracked local file (e.g., `.env`) or environment variable. Committed defaults and `--help` text must always show placeholders. Ensure such local files are git-ignored and never echoed in output.
5. **Verify Before Finishing:** Before completing any task in these projects, scan the working tree case-insensitively for known company keywords, domains, employee IDs, and internal hostnames (for example: `grep -ri "<keyword>" --exclude-dir=.git .`). Every scan must return zero matches for committed content. Report anything found in untracked runtime config instead of "fixing" it in place if doing so would break the setup.
6. **Handle Existing Leaks Safely:** If corporate details already exist in tracked files, sanitize them and note the affected files. If they exist only in Git history, report it and ask for explicit approval before any history rewrite. Never rewrite history unilaterally.
7. **Flag Out-of-Scope Identifiers:** If a file contains other corporate identifiers (alternate domains, product names, employee handles) that the user did not explicitly ask to remove, flag them and ask before mass-renaming, since renaming business identifiers (API names, roles) can break runtime behavior.
