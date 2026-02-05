# Jira MCP — Tool-Level Instructions

Use these **Atlassian/Jira MCP** tools in the SDD-driven flow and when the MCP Integration Guide says "flag in Jira" or "create sub-task in Jira."

## 1. Resolve Cloud ID (required for all Jira calls)

- **Tool:** `getAccessibleAtlassianResources`
- **When:** Before any Jira operation.
- **Output:** Use the `id` (cloudId) from the resource where `scopes` include Jira (e.g. `read:jira-work`, `write:jira-work`) in every subsequent Jira MCP call.

## 2. Load the ticket (entry point)

- **Tool:** `getJiraIssue`
- **Parameters:** `cloudId`, `issueIdOrKey` (e.g. `ECP-4607`).
- **Optional:** `fields` to request (e.g. `summary`, `description`, `status`, `issuetype`).
- **When:** Start of SDD flow; use summary + description + comments as spec if Technical-Specifications doc is not available.

## 3. Search for related work

- **Tool:** `searchJiraIssuesUsingJql`
- **Parameters:** `cloudId`, `jql` (e.g. `project = ECP AND parent = ECP-4607` for sub-tasks), `fields`, `maxResults`.
- **When:** To list sub-tasks of the current ticket or to find linked issues.

## 4. Create a sub-task

- **Tool:** `createJiraIssue`
- **Parameters:** `cloudId`, `projectKey` (e.g. `ECP`), `issueTypeName` (e.g. `Subtask`), `summary`, optional `description`, `parent` (parent issue key, e.g. `ECP-4607`).
- **When:** MCP Integration Guide says "Create sub-task in Jira" (e.g. missing props, manual review); or to break the ticket into concrete sub-tasks.

## 5. Add a comment

- **Tool:** `addCommentToJiraIssue`
- **Parameters:** `cloudId`, `issueIdOrKey`, `commentBody` (Markdown).
- **When:** After generating code (e.g. "Implementation done for UI part; BFF pending."), when flagging for manual review, or when logging clarification questions.

## 6. Transition status

- **Tool:** `getTransitionsForJiraIssue` then `transitionJiraIssue`
- **Parameters for transition:** `cloudId`, `issueIdOrKey`, `transition` (object with `id` from getTransitions).
- **When:** When moving the ticket or sub-task to "In Progress", "Done", "Blocked", etc., per team workflow.

## 7. Update fields

- **Tool:** `editJiraIssue`
- **Parameters:** `cloudId`, `issueIdOrKey`, `fields` (object with field id/value).
- **When:** To set assignee, fix version, or other field updates without transitioning.

## Mapping from MCP Integration Guide

| Guide instruction | Jira MCP action |
|-------------------|-----------------|
| "Flag for manual review in Jira" | `addCommentToJiraIssue` with a comment describing what needs review. |
| "Create sub-task in Jira" | `createJiraIssue` with `issueTypeName: "Subtask"` and `parent: <current issue key>`. |
| "Load ticket for SDD" | `getJiraIssue`; optionally Confluence MCP if spec is in a linked page. |
