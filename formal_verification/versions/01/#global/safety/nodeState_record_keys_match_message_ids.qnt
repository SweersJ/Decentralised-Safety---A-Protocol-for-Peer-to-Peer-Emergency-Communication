/// Check that each record in node state carries the message ID used as its key.
module nodeState_record_keys_match_message_ids_safety {
    import node.* from "./../types/node"
    import node_state.* from "./../types/node_state"

    pure def nodeState_record_keys_match_message_ids_predicate(
        currentNodeState: Node -> (Node -> NodeState)
    ): bool =
        currentNodeState.keys().forall(sender => {
            val stateByReceiver = currentNodeState.get(sender)
            stateByReceiver.keys().forall(receiver => {
                val records = stateByReceiver.get(receiver)
                records.keys().forall(messageId => records.get(messageId).messageId == messageId)
            })
        })
}
