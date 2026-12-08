/// Check that every payload message remains pending or is stored by its receiver.
module payload_messages_are_pending_or_known_by_receiver_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload.* from "./../types/payload"
    import guard_helpers.isPeerPair from "./../helper-functions/guards"
    import getter_helpers.* from "./../helper-functions/getters"

    pure def payload_messages_are_pending_or_known_by_receiver_predicate(
        nodes: Set[Node],
        currentMessageStore: Node -> Set[Message],
        currentPayloadState: Node -> (Node -> Option[Payload]),
        isPendingForPeer: (Node, Node, Message) => bool
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => isPeerPair(sender, receiver)).forall(receiver =>
                getPayloadMessages(currentPayloadState, sender, receiver).forall(message =>
                    // Still scheduled for this receiver
                    isPendingForPeer(sender, receiver, message)
                    or 
                    // No longer scheduled because the receiver already has it
                    message.in(getMessagesMessageStore(currentMessageStore, receiver))
                )
            )
        )
}
