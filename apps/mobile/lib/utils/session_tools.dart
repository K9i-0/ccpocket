/// Names the Bridge gives the session messaging tools, for every agent.
/// See docs/session-messaging.md.
const sessionSendToolName = 'mcp__ccpocket__send_message';
const sessionListToolName = 'mcp__ccpocket__list_sessions';
const sessionReadToolName = 'mcp__ccpocket__read_session';
const sessionReplyLaterToolName = 'mcp__ccpocket__reply_later';

bool isSessionToolName(String name) =>
    name == sessionSendToolName ||
    name == sessionListToolName ||
    name == sessionReadToolName ||
    name == sessionReplyLaterToolName;

/// Whether the result of a session tool only repeats what its card shows.
/// A message that was held back or refused is still worth reading.
bool isRoutineSessionToolResult(String? toolName, String content) {
  // The list of sessions is for the agent; the one-line card says it looked.
  if (toolName == sessionListToolName) return true;
  final text = content.trimLeft();
  // What the agent read in another session is for the agent as well.
  if (toolName == sessionReadToolName) {
    return text.startsWith('The latest ') ||
        text.contains(' has no messages yet.');
  }
  // The card says the reply was postponed; a refusal says why it was not.
  if (toolName == sessionReplyLaterToolName) {
    return text.startsWith('Your reply to ');
  }
  if (toolName != sessionSendToolName) return false;
  return text.isEmpty ||
      text.startsWith('Delivered to ') ||
      text.startsWith('Queued for ');
}
