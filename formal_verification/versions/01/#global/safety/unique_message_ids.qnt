/// Check that distinct messages within a store or payload have distinct IDs.
module unique_message_ids_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import message.* from "./../types/message"
    import node.* from "./../types/node"
    import payload.* from "./../types/payload"
    import messages as message_helpers from "./../messages/messages"

    pure def has_unique_message_ids(entries: Set[Message]): bool =
        message_helpers::getSetMessageIds(entries).size() == entries.size()

    pure def message_stores_have_unique_message_ids_predicate(
        currentMessageStore: Node -> Set[Message]
    ): bool =
        currentMessageStore.keys().forall(node =>
            has_unique_message_ids(currentMessageStore.get(node))
        )

    pure def payloads_have_unique_message_ids_predicate(
        currentPayloadState: Node -> (Node -> Option[Payload])
    ): bool =
        currentPayloadState.keys().forall(sender => {
            val payloadsByReceiver = currentPayloadState.get(sender)
            payloadsByReceiver.keys().forall(receiver =>
                match payloadsByReceiver.get(receiver) {
                    | None => true
                    | Some(payload) => has_unique_message_ids(payload.messages)
                }
            )
        })
}
