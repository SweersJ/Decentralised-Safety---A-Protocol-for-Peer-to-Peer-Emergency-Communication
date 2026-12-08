/// Check that pending messages for each peer belong to the sender's store.
module pending_messages_belong_to_sender_safety {
    import node.* from "./../types/node"
    import message.* from "./../types/message"
    import message_id.* from "./../types/message_id"
    import guard_helpers.isPeerPair from "./../helper-functions/guards"
    import getter_helpers.getMessagesMessageStore from "./../helper-functions/getters"
    import messages.getMessages from "./../messages/messages"

    pure def pending_messages_belong_to_sender_predicate(
        nodes: Set[Node],
        currentMessageStore: Node -> Set[Message],
        pendingIdsForPeer: (Node, Node) => Set[MessageId]
    ): bool =
        nodes.forall(sender =>
            nodes.filter(receiver => isPeerPair(sender, receiver)).forall(receiver =>
                getMessages(pendingIdsForPeer(sender, receiver))
                    .subseteq(getMessagesMessageStore(currentMessageStore, sender))
            )
        )
}
