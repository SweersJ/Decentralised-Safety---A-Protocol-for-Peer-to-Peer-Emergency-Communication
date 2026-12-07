/// Define reusable protocol guard helpers.
///
/// - @returns guard_helpers the shared protocol guard-helper module
module guard_helpers {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import node.* from "./../types/node"
    import node_state.* from "./../types/node_state"
    import record_type.* from "./../types/record_type"
    import message.* from "./../types/message"
    import payload.* from "./../types/payload"
    import messages.* from "./../messages/messages"
    import getter_helpers.* from "./getters"

    /// Check whether a sender and receiver are distinct peers.
    ///
    /// - @param Node sender the node sending the payload
    /// - @param Node receiver the node receiving the payload
    /// - @returns bool whether the nodes form a valid peer pair
    pure def isPeerPair(sender: Node, receiver: Node): bool = {
        sender != receiver
    }

    /// Check whether the outgoing payload contains at least one message.
    pure def hasPayloadMessages(
        currentPayloadState: Node -> (Node -> Option[Payload]),
        sender: Node,
        receiver: Node
    ): bool = {
        getPayloadMessages(currentPayloadState, sender, receiver).size() > 0
    }

    /// Check whether the sender has recorded any messages for the receiver.
    pure def hasMessageRecords(
        currentNodeState: Node -> (Node -> NodeState),
        sender: Node,
        receiver: Node
    ): bool = {
        getRecordMessageIdsByType(getNodeState(currentNodeState, sender, receiver), MessageRecord).size() > 0
    }

    /// Check whether the sender has recorded any offers for the receiver.
    pure def hasOfferRecords(
        currentNodeState: Node -> (Node -> NodeState),
        sender: Node,
        receiver: Node
    ): bool = {
        getRecordMessageIdsByType(getNodeState(currentNodeState, sender, receiver), OfferRecord).size() > 0
    }

    /// Check whether the outgoing payload contains at least one offer.
    pure def hasPayloadOffers(
        currentPayloadState: Node -> (Node -> Option[Payload]),
        sender: Node,
        receiver: Node
    ): bool = {
        getPayloadOffers(currentPayloadState, sender, receiver).size() > 0
    }

    /// Check whether the outgoing payload contains at least one request.
    pure def hasPayloadRequests(
        currentPayloadState: Node -> (Node -> Option[Payload]),
        fromNode: Node,
        toNode: Node
    ): bool = {
        getPayloadRequests(currentPayloadState, fromNode, toNode).size() > 0
    }

    /// Check whether the outgoing payload contains at least one acknowledgement.
    pure def hasPayloadAcks(
        currentPayloadState: Node -> (Node -> Option[Payload]),
        fromNode: Node,
        toNode: Node
    ): bool = {
        getPayloadAcks(currentPayloadState, fromNode, toNode).size() > 0
    }

    /// Check whether the node's message store contains at least one message.
    pure def hasMessagesInMessageStore(currentMessageStore: Node -> Set[Message], node: Node): bool = {
        getMessagesMessageStore(currentMessageStore, node).size() > 0
    }

    /// Check whether all outgoing offers refer to messages in the sender's store.
    pure def hasPayloadOffersInMessageStore(
        currentPayloadState: Node -> (Node -> Option[Payload]),
        currentMessageStore: Node -> Set[Message],
        sender: Node,
        receiver: Node
    ): bool = {
        getPayloadOffers(currentPayloadState, sender, receiver).subseteq(
            getSetMessageIds(getMessagesMessageStore(currentMessageStore, sender))
        )
    }

    /// Check whether all messages in the outgoing payload are in the sender's store.
    ///
    /// - @param Node -> (Node -> Option[Payload]) currentPayloadState the per-peer payload state to query
    /// - @param Node -> Set[Message] currentMessageStore the messages stored by each node
    /// - @param Node sender the node sending the payload whose store is checked
    /// - @param Node receiver the destination node used to select the payload
    /// - @returns bool whether every message in the payload is in the sender's store
    pure def hasPayloadMessagesInMessageStore(
        currentPayloadState: Node -> (Node -> Option[Payload]),
        currentMessageStore: Node -> Set[Message],
        sender: Node,
        receiver: Node
    ): bool = {
        getPayloadMessages(currentPayloadState, sender, receiver).subseteq(
            getMessagesMessageStore(currentMessageStore, sender)
        )
    }
}
