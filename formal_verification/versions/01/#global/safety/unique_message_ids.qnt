/// Check message identity within and across stores and payloads.
module unique_message_ids_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import message.* from "./../types/message"
    import node.* from "./../types/node"
    import payload.* from "./../types/payload"
    import messages.* from "./../messages/messages"

    pure def has_unique_message_ids(entries: Set[Message]): bool =
        getSetMessageIds(entries).size() == entries.size()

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


    /// Require each identifier to occur at most once across the four fields of a payload.
    pure def payload_message_ids_are_unique_across_fields_predicate(
        currentPayloadState: Node -> (Node -> Option[Payload])
    ): bool =
        currentPayloadState.keys().forall(sender => {
            val payloadsByReceiver = currentPayloadState.get(sender)
            payloadsByReceiver.keys().forall(receiver =>
                match payloadsByReceiver.get(receiver) {
                    | None => true
                    | Some(payload) => {
                        val ids = getSetMessageIds(payload.messages)
                            .union(payload.offers)
                            .union(payload.requests)
                            .union(payload.acks)
                        ids.size() == (
                            payload.messages.size() + payload.offers.size()
                                + payload.requests.size() + payload.acks.size()
                        )
                    }
                }
            )
        })

    /// Require each message ID to identify a single record across stores and payloads.
    pure def message_ids_identify_consistent_messages_predicate(
        currentMessageStore: Node -> Set[Message],
        currentPayloadState: Node -> (Node -> Option[Payload])
    ): bool = {
        val storedMessages = currentMessageStore.keys().fold(Set(), (entries, node) =>
            entries.union(currentMessageStore.get(node))
        )
        val payloadMessages = currentPayloadState.keys().fold(Set(), (entries, sender) => {
            val payloadsByReceiver = currentPayloadState.get(sender)
            payloadsByReceiver.keys().fold(entries, (messages, receiver) =>
                match payloadsByReceiver.get(receiver) {
                    | None => messages
                    | Some(payload) => messages.union(payload.messages)
                }
            )
        })
        has_unique_message_ids(storedMessages.union(payloadMessages))
    }
}
