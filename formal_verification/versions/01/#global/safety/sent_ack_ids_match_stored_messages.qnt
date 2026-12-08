/// Check that sent acknowledgement IDs belong to the receiver's message store.
module sent_ack_ids_match_stored_messages_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload.* from "./../types/payload"
    import payload_exchange_phase.* from "./../types/payload_exchange_phase"
    import payload_exchange_state.* from "./../types/payload_exchange_state"
    import guard_helpers.isPeerPair from "./../helper-functions/guards"
    import getter_helpers.* from "./../helper-functions/getters"
    import messages.getSetMessageIds from "./../messages/messages"

    pure def sent_ack_ids_match_stored_messages_predicate(
        nodes: Set[Node],
        currentMessageStore: Node -> Set[Message],
        currentPayloadState: Node -> (Node -> Option[Payload]),
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => isPeerPair(sender, receiver)).forall(receiver => {
                val exchange = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
                exchange.phase == AckSent implies
                    getPayloadAcks(currentPayloadState, receiver, sender)
                        .subseteq(getSetMessageIds(currentMessageStore.get(receiver)))
            })
        )
}
