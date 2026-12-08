/// Check that every payload message belongs to the sender's store.
module payload_messages_belong_to_sender_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload.* from "./../types/payload"
    import guard_helpers.isPeerPair from "./../helper-functions/guards"
    import getter_helpers.* from "./../helper-functions/getters"

    pure def payload_messages_belong_to_sender_predicate(
        nodes: Set[Node],
        currentMessageStore: Node -> Set[Message],
        currentPayloadState: Node -> (Node -> Option[Payload])
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => isPeerPair(sender, receiver)).forall(receiver =>
                getPayloadMessages(currentPayloadState, sender, receiver)
                    .subseteq(getMessagesMessageStore(currentMessageStore, sender))
            )
        )
}
