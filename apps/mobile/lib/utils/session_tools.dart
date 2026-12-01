/// Names the Bridge gives the session messaging tools, for every agent.
/// See docs/session-messaging.md.
const sessionSendToolName = 'mcp__ccpocket__send_message';
const sessionListToolName = 'mcp__ccpocket__list_sessions';

bool isSessionToolName(String name) =>
    name == sessionSendToolName || name == sessionListToolName;

/// Whether the result of a session tool only repeats what its card shows.
/// A message that was held back or refused is still worth reading.
bool isRoutineSessionToolResult(String? toolName, String content) {
  // The list of sessions is for the agent; the one-line card says it looked.
  if (toolName == sessionListToolName) return true;
  if (toolName != sessionSendToolName) return false;
  final text = content.trimLeft();
  return text.isEmpty ||
      text.startsWith('Delivered to ') ||
      text.startsWith('Queued for ');
}
