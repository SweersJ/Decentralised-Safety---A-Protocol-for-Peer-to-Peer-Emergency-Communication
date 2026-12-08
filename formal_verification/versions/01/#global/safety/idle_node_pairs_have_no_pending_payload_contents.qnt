/// Check that two idle sessions have no pending payload contents.
module idle_node_pairs_have_no_pending_payload_contents_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import getter_helpers.* from "./../helper-functions/getters"
    import node.* from "./../types/node"
    import payload.* from "./../types/payload"
    import payload_exchange_phase.* from "./../types/payload_exchange_phase"
    import payload_exchange_state.* from "./../types/payload_exchange_state"

    pure def idle_node_pairs_have_no_pending_payload_contents_predicate(
        nodes: Set[Node],
        currentPayloadState: Node -> (Node -> Option[Payload]),
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => receiver != sender).forall(receiver => {
                val forward = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
                val reverse = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, receiver, sender)
                (forward.phase == Idle and reverse.phase == Idle) implies
                    match getPayload(currentPayloadState, sender, receiver) {
                        | None => true
                        | Some(payload) => and {
                            payload.messages == Set(),
                            payload.offers == Set(),
                            payload.requests == Set(),
                            payload.acks == Set(),
                        }
                    }
            })
        )
}
