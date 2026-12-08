/// Check that a determined acknowledgement covers the retained message payload.
module determined_ack_covers_payload_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload.* from "./../types/payload"
    import payload_exchange_phase.* from "./../types/payload_exchange_phase"
    import payload_exchange_state.* from "./../types/payload_exchange_state"
    import guard_helpers.isPeerPair from "./../helper-functions/guards"
    import getter_helpers.* from "./../helper-functions/getters"
    import state_query_helpers.payloadMessageIds from "./../helper-functions/state_queries"

    pure def determined_ack_covers_payload_predicate(
        nodes: Set[Node],
        currentPayloadState: Node -> (Node -> Option[Payload]),
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => isPeerPair(sender, receiver)).forall(receiver => {
                val exchange = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
                (exchange.phase == MessagesReceived and exchange.ackDetermined) implies
                    getPayloadAcks(currentPayloadState, receiver, sender)
                        == payloadMessageIds(getPayload(currentPayloadState, sender, receiver))
            })
        )
}
