/// Define reusable pure getter helpers.
///
/// - @returns getter_helpers the shared pure getter-helper module
module getter_helpers {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import message_id.* from "./../types/message_id"
    import message.* from "./../types/message"
    import messages.* from "./../messages/messages"
    import node.* from "./../types/node"
    import node_state.* from "./../types/node_state"
    import payload.* from "./../types/payload"
    import empty_payload_exchange_state.* from "./../constant-values/empty_payload_exchange_state"
    import payload_exchange_state.* from "./../types/payload_exchange_state"
    import record_state.* from "./../types/record_state"
    import record_type.* from "./../types/record_type"

    /// Return the messages stored by a node from a message-store value.
    ///
    /// - @param Node -> Set[Message] currentMessageStore the message store to query
    /// - @param Node node the node whose messages are returned
    /// - @returns Set[Message] the messages stored by the node
    pure def getMessagesMessageStore(
        currentMessageStore: Node -> Set[Message],
        node: Node
    ): Set[Message] = {
        currentMessageStore.get(node)
    }

    /// Return a sender's synchronisation state from a node-state value.
    ///
    /// - @param Node -> (Node -> NodeState) currentNodeState the per-peer node state to query
    /// - @param Node sender the node maintaining the synchronisation state
    /// - @param Node receiver the peer represented by that state
    /// - @returns NodeState the selected synchronisation state
    pure def getNodeState(
        currentNodeState: Node -> (Node -> NodeState),
        sender: Node,
        receiver: Node
    ): NodeState = {
        currentNodeState.get(sender).get(receiver)
    }

    /// Return the record states for a record type from a node state.
    ///
    /// - @param Node -> (Node -> NodeState) currentNodeState the per-peer node state to query
    /// - @param Node sender the node maintaining the synchronisation state
    /// - @param Node receiver the peer represented by that state
    /// - @param RecordType recordType the selected record type which should be retrieved from the record states in the node state
    /// - @returns NodeState the matching record states keyed by message identifier
    pure def getNodeStateFilteredRecordState(
        currentNodeState: Node -> (Node -> NodeState),
        sender: Node,
        receiver: Node,
        recordType: RecordType
    ): NodeState = {
        val state = getNodeState(currentNodeState, sender, receiver)
        getRecordMessageIdsByType(state, recordType).mapBy(id => state.get(id))
    }

    /// Return the IDs whose records have the specified type.
    ///
    /// -@param Nodestate currentNodeState the node state to extract the message Ids from
    /// -@param RecordType recordType the record type to filter
    /// -@returns Set[MessageId] the message IDs of the filtered records
    pure def getRecordMessageIdsByType(currentNodeState: NodeState, recordType: RecordType): Set[MessageId] = {
        currentNodeState.keys()
            .filter(id => currentNodeState.get(id).recordType == recordType)
    }

    /// Return the message IDs of the given record type for a sender and receiver.
    pure def getPeerRecordIdsByType(
        currentNodeState: Node -> (Node -> NodeState),
        sender: Node,
        receiver: Node,
        recordType: RecordType
    ): Set[MessageId] = {
        getRecordMessageIdsByType(getNodeState(currentNodeState, sender, receiver), recordType)
    }

    /// Return the message IDs tracked by message records for a sender and receiver.
    pure def getMessageRecordIds(
        currentNodeState: Node -> (Node -> NodeState),
        sender: Node,
        receiver: Node
    ): Set[MessageId] = {
        getPeerRecordIdsByType(currentNodeState, sender, receiver, MessageRecord)
    }

    /// Return the message IDs tracked by offer records for a sender and receiver.
    pure def getOfferRecordIds(
        currentNodeState: Node -> (Node -> NodeState),
        sender: Node,
        receiver: Node
    ): Set[MessageId] = {
        getPeerRecordIdsByType(currentNodeState, sender, receiver, OfferRecord)
    }

    /// Return the message IDs tracked by request records for a sender and receiver.
    pure def getRequestRecordIds(
        currentNodeState: Node -> (Node -> NodeState),
        sender: Node,
        receiver: Node
    ): Set[MessageId] = {
        getPeerRecordIdsByType(currentNodeState, sender, receiver, RequestRecord)
    }

    /// Return the message IDs tracked by acknowledgement records for a sender and receiver.
    pure def getAckRecordIds(
        currentNodeState: Node -> (Node -> NodeState),
        sender: Node,
        receiver: Node
    ): Set[MessageId] = {
        getPeerRecordIdsByType(currentNodeState, sender, receiver, AckRecord)
    }

    /// Return outgoing IDs across the offer and message stages.
    ///
    /// -@param Nodestate currentNodeState the node state to extract the filter for pending messages
    /// -@returns Set[MessageId] the message IDs of the filtered records
    /// -@deprecated
    pure def getPendingMessageIds(
        currentNodeState: NodeState,
        currentMessageStore: Node -> Set[Message], 
        sender: Node
    ): Set[MessageId] = {
        getSetMessageIds(getMessagesMessageStore(currentMessageStore, sender)).union(
            getRecordMessageIdsByType(currentNodeState, OfferRecord).union(
                getRecordMessageIdsByType(currentNodeState, MessageRecord)
            )
        )
    }
    
    /// Return outgoing IDs across the message stage.
    ///
    /// -@param Nodestate currentNodeState the node state to extract the filter for pending messages
    /// -@returns Set[MessageId] the message IDs of the filtered records
    pure def getMessagesMessagesIds(
        currentNodeState: NodeState,
        currentMessageStore: Node -> Set[Message], 
        sender: Node
    ): Set[MessageId] = {
        getSetMessageIds(getMessagesMessageStore(currentMessageStore, sender)).union(
            getRecordMessageIdsByType(currentNodeState, MessageRecord)
        )
    }
    
    /// Return outgoing IDs across the offer stages.
    ///
    /// -@param Node -> (Node -> NodeState) currentNodeState the node state to extract the filter for pending offers
    /// -@param Node -> Set[Message] currentMessageStore the current message store state
    /// -@param Node sender the sender node
    /// -@param Node receiver the receiver node
    /// -@returns Set[MessageId] the message IDs of the filtered records
    pure def getOfferMessageIds(
        currentNodeState: Node -> (Node -> NodeState),
        currentMessageStore: Node -> Set[Message], 
        sender: Node,
        receiver: Node
    ): Set[MessageId] = {
        getSetMessageIds(getMessagesMessageStore(currentMessageStore, sender)).union(
            getOfferRecordIds(currentNodeState, sender, receiver)
        ).exclude(getMessageRecordIds(currentNodeState, sender, receiver))
    }
    
    /// Return outgoing IDs across the message stage.
    ///
    /// -@param Nodestate currentNodeState the node state to extract the filter for pending messages
    /// -@param Node -> (Node -> Option[Payload]) currentPayloadState the current message store state
    /// -@param Node sender the sender node
    /// -@param Node receiver the receiver node
    /// -@returns Set[MessageId] the message IDs of the filtered records
    pure def getMessagesMessageIds(
        currentNodeState: Node -> (Node -> NodeState),
        currentPayloadState: Node -> (Node -> Option[Payload]), 
        sender: Node,
        receiver: Node
    ): Set[MessageId] = {
        getMessageRecordIds(currentNodeState, sender, receiver)
            .union(getPayloadRequests(currentPayloadState, receiver, sender))
    }

    /// Return messages of a specific node with a specific record type
    ///
    /// -@param Node -> (Node -> NodeState) currentNodeState the node state to extract the filter for pending messages
    /// -@param Node -> Set[Message] currentMessageStore the current message store
    /// -@param Node sender the sender node
    /// -@param Node receiver the receiver node
    /// -@param RecordType recordType the record type to filter on
    /// -@returns Set[MessageId] the message IDs of the filtered records
    pure def getMessagesMessageStoreNodeStateByType(
        currentNodeState: Node -> (Node -> NodeState), 
        currentMessageStore: Node -> Set[Message], 
        sender: Node, 
        receiver: Node, 
        recordType: RecordType
    ): Set[Message] = {
        getMessagesMessageStore(currentMessageStore, sender).union(
            getMessages(
                getPeerRecordIdsByType(currentNodeState, sender, receiver, recordType)
            )
        )
    }

    /// Return an optional payload from a payload-state value.
    ///
    /// - @param Node -> (Node -> Option[Payload]) currentPayloadState the per-peer payload state to query
    /// - @param Node fromNode the fromNode to retrieve their payloads
    /// - @param Node toNode the peer node to retrieve the specific payload to that node
    /// - @returns Option[Payload] the selected payload when one exists, otherwise None
    pure def getPayload(
        currentPayloadState: Node -> (Node -> Option[Payload]),
        currentNode: Node,
        toNode: Node
    ): Option[Payload] = {
        currentPayloadState.get(currentNode).get(toNode)
    }

    /// Return the messages from an optional payload in a payload-state value.
    ///
    /// - @param Node -> (Node -> Option[Payload]) currentPayloadState the per-peer payload state to query
    /// - @param Node fromNode the currentNode to retrieve their payloads
    /// - @param Node toNode the peer node to retrieve the specific payload to that node
    /// - @returns Set[Message] the payload messages or an empty set
    pure def getPayloadMessages(
        currentPayloadState: Node -> (Node -> Option[Payload]),
        fromNode: Node,
        toNode: Node
    ): Set[Message] = {
        match getPayload(currentPayloadState, fromNode, toNode) {
            | Some(payload) => payload.messages
            | None => Set()
        }
    }

    /// Return the acknowledgements from an optional payload in a payload-state value.
    ///
    /// - @param Node -> (Node -> Option[Payload]) currentPayloadState the per-peer payload state to query
    /// - @param Node sender the payload sender
    /// - @param Node receiver the payload receiver
    /// - @returns Set[MessageId] the acknowledgement identifiers or an empty set
    pure def getPayloadAcks(
        currentPayloadState: Node -> (Node -> Option[Payload]),
        sender: Node,
        receiver: Node
    ): Set[MessageId] = {
        match getPayload(currentPayloadState, sender, receiver) {
            | Some(payload) => payload.acks
            | None => Set()
        }
    }

    /// Return the offers from an optional payload in a payload-state value.
    ///
    /// - @param Node -> (Node -> Option[Payload]) currentPayloadState the per-peer payload state to query
    /// - @param Node sender the payload sender
    /// - @param Node receiver the payload receiver
    /// - @returns Set[MessageId] the offered message identifiers or an empty set
    pure def getPayloadOffers(
        currentPayloadState: Node -> (Node -> Option[Payload]), sender: Node, receiver: Node
    ): Set[MessageId] = {
        match getPayload(currentPayloadState, sender, receiver) {
            | Some(payload) => payload.offers
            | None => Set()
        }
    }

    /// Return the requests from an optional payload in a payload-state value.
    ///
    /// - @param Node -> (Node -> Option[Payload]) currentPayloadState the per-peer payload state to query
    /// - @param Node sender the payload sender
    /// - @param Node receiver the payload receiver
    /// - @returns Set[MessageId] the requested message identifiers or an empty set
    pure def getPayloadRequests(
        currentPayloadState: Node -> (Node -> Option[Payload]), sender: Node, receiver: Node
    ): Set[MessageId] = {
        match getPayload(currentPayloadState, sender, receiver) {
            | Some(payload) => payload.requests
            | None => Set()
        }
    }

    /// Return an exchange state from a payload-exchange-state value.
    ///
    /// - @param Node -> (Node -> Option[PayloadExchangeState]) currentPayloadExchangeState the per-peer exchange state to query
    /// - @param Node sender the payload sender
    /// - @param Node receiver the payload receiver
    /// - @returns Option[PayloadExchangeState] the selected optional exchange state
    pure def getPayloadExchangeState(
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState]),
        sender: Node,
        receiver: Node
    ): Option[PayloadExchangeState] =
        currentPayloadExchangeState.get(sender).get(receiver)

    /// Read the exchange state using the idle default for a pair without a recorded state.
    ///
    /// - @param Node -> (Node -> Option[PayloadExchangeState]) currentPayloadExchangeState the per-peer exchange state to query
    /// - @param Node sender the payload sender
    /// - @param Node receiver the payload receiver
    /// - @returns PayloadExchangeState the selected optional 
    pure def getPayloadExchangeStateOrIdle(
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState]),
        sender: Node,
        receiver: Node
    ): PayloadExchangeState = {
        match getPayloadExchangeState(currentPayloadExchangeState, sender, receiver) {
            | Some(state) => state
            | None => EMPTY_PAYLOAD_EXCHANGE_STATE
        }
    }

    /// Return the message identifiers represented by a set of record states.
    ///
    /// - @param Set[RecordState] recordStates the record states from which to extract message identifiers
    /// - @returns Set[MessageId] the represented message identifiers
    pure def getRecordStateMessageIds(recordStates: Set[RecordState]): Set[MessageId] = {
        recordStates.map(recordState => recordState.messageId)
    }
}
