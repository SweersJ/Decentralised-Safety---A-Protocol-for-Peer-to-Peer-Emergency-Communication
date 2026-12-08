/// Check that pending acknowledgement IDs have a retained message payload.
module pending_acks_imply_nonempty_payload_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload.* from "./../types/payload"
    import payload_exchange_phase.* from "./../types/payload_exchange_phase"
    import payload_exchange_state.* from "./../types/payload_exchange_state"
    import guard_helpers.* from "./../helper-functions/guards"
    import getter_helpers.getPayloadExchangeStateOrIdle from "./../helper-functions/getters"

    pure def pending_acks_imply_nonempty_payload_predicate(
        nodes: Set[Node],
        currentPayloadState: Node -> (Node -> Option[Payload]),
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => isPeerPair(sender, receiver)).forall(receiver => {
                val exchange = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
                (and {
                    exchange.phase == MessagesReceived,
                    exchange.ackDetermined,
                    hasPayloadAcks(currentPayloadState, receiver, sender),
                }) implies hasPayloadMessages(currentPayloadState, sender, receiver)
            })
        )
}
