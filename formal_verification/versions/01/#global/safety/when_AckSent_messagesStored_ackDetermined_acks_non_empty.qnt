/// Check that a sent acknowledgement follows storage and determination and carries IDs.
module when_AckSent_messagesStored_ackDetermined_acks_non_empty_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload.* from "./../types/payload"
    import payload_exchange_phase.* from "./../types/payload_exchange_phase"
    import payload_exchange_state.* from "./../types/payload_exchange_state"
    import guard_helpers.* from "./../helper-functions/guards"
    import getter_helpers.getPayloadExchangeStateOrIdle from "./../helper-functions/getters"

    pure def when_AckSent_messagesStored_ackDetermined_acks_non_empty_predicate(
        nodes: Set[Node],
        currentPayloadState: Node -> (Node -> Option[Payload]),
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => isPeerPair(sender, receiver)).forall(receiver => {
                val exchange = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
                exchange.phase == AckSent implies and {
                    exchange.messagesStored,
                    exchange.ackDetermined,
                    hasPayloadAcks(currentPayloadState, receiver, sender),
                }
            })
        )
}
