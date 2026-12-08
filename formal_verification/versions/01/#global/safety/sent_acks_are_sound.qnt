/// Combine the acknowledgement soundness predicates.
module sent_acks_are_sound_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import payload.* from "./../types/payload"
    import payload_exchange_state.* from "./../types/payload_exchange_state"
    import sent_ack_ids_match_stored_messages_safety.* from "./sent_ack_ids_match_stored_messages"
    import ack_ids_match_payload_messages_safety.* from "./ack_ids_match_payload_messages"
    import pending_acks_imply_nonempty_payload_safety.* from "./pending_acks_imply_nonempty_payload"

    pure def sent_acks_are_sound_predicate(
        nodes: Set[Node],
        currentMessageStore: Node -> Set[Message],
        currentPayloadState: Node -> (Node -> Option[Payload]),
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState])
    ): bool = and {
        sent_ack_ids_match_stored_messages_predicate(nodes, currentMessageStore, currentPayloadState, currentPayloadExchangeState),
        ack_ids_match_payload_messages_predicate(nodes, currentPayloadState, currentPayloadExchangeState),
        pending_acks_imply_nonempty_payload_predicate(nodes, currentPayloadState, currentPayloadExchangeState),
    }
}
