/// Check that message references use IDs from the Version 1 message register.
module message_references_belong_to_register_safety {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import node_state.* from "./../types/node_state"
    import payload.* from "./../types/payload"
    import messages as register from "./../messages/messages"

    pure def message_references_belong_to_register_predicate(
        currentMessageStore: Node -> Set[Message],
        currentNodeState: Node -> (Node -> NodeState),
        currentPayloadState: Node -> (Node -> Option[Payload])
    ): bool = {
        val knownIds = register::MESSAGES.keys()
        and {
            currentMessageStore.keys().forall(node =>
                register::getSetMessageIds(currentMessageStore.get(node)).subseteq(knownIds)
            ),
            currentNodeState.keys().forall(sender => {
                val stateByReceiver = currentNodeState.get(sender)
                stateByReceiver.keys().forall(receiver => {
                    val records = stateByReceiver.get(receiver)
                    records.keys().forall(id =>
                        id.in(knownIds) and records.get(id).messageId.in(knownIds)
                    )
                })
            }),
            currentPayloadState.keys().forall(sender => {
                val payloadsByReceiver = currentPayloadState.get(sender)
                payloadsByReceiver.keys().forall(receiver =>
                    match payloadsByReceiver.get(receiver) {
                        | None => true
                        | Some(payload) => and {
                            register::getSetMessageIds(payload.messages).subseteq(knownIds),
                            payload.offers.subseteq(knownIds),
                            payload.requests.subseteq(knownIds),
                            payload.acks.subseteq(knownIds),
                        }
                    }
                )
            }),
        }
    }
}
