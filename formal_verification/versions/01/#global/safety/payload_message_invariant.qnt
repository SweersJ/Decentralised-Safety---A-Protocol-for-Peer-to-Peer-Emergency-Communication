/// Combine the three payload-message safety checks.
module payload_message_invariant_safety {
    pure def payload_message_invariant_predicate(
        payloadMessagesArePendingOrKnown: bool,
        payloadMessagesBelongToSender: bool,
        pendingMessagesBelongToSender: bool
    ): bool = and {
        payloadMessagesArePendingOrKnown,
        payloadMessagesBelongToSender,
        pendingMessagesBelongToSender,
    }
}
