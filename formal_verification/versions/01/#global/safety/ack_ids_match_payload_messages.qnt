/// Check that determined acknowledgement IDs belong to the retained message payload.
module ack_ids_match_payload_messages_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload.* from "./../types/payload"
    import payload_exchange_phase.* from "./../types/payload_exchange_phase"
    import payload_exchange_state.* from "./../types/payload_exchange_state"
    import guard_helpers.isPeerPair from "./../helper-functions/guards"
    import getter_helpers.* from "./../helper-functions/getters"
    import state_query_helpers.payloadMessageIds from "./../helper-functions/state_queries"

    pure def ack_ids_match_payload_messages_predicate(
        nodes: Set[Node],
        currentPayloadState: Node -> (Node -> Option[Payload]),
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => isPeerPair(sender, receiver)).forall(receiver => {
                val exchange = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
                (exchange.phase == MessagesReceived and exchange.ackDetermined) implies
                    getPayloadAcks(currentPayloadState, receiver, sender)
                        .subseteq(payloadMessageIds(getPayload(currentPayloadState, sender, receiver)))
            })
        )
}
