/// Define reusable pure getter helpers.
///
/// - @returns setter_helpers the shared pure getter-helper module
module setter_helpers {
    import basicSpells.* from "./../../../../spells/basicSpells"
    import message_id.* from "./../types/message_id"
    import message.* from "./../types/message"
    import node.* from "./../types/node"
    import node_state.* from "./../types/node_state"
    import payload.* from "./../types/payload"
    import getter_helpers.getPayloadExchangeStateOrIdle from "./getters"
    import payload_exchange_state.* from "./../types/payload_exchange_state"
    import payload_exchange_phase.* from "./../types/payload_exchange_phase"
    import record_state.* from "./../types/record_state"
    import record_type.* from "./../types/record_type"

    /// Return the node state map 
    ///
    /// - @param currentNodeState The current node state version to update.
    /// - @param messageId The message ID of the record state which should be updated
    /// - @param newRecordType The new record type to assign to the record state
    pure def setNodeStateRecordStateRecordType(
        currentNodeState: NodeState,
        messageId: MessageId,
        newRecordType: RecordType
    ): NodeState = {
        currentNodeState.setBy(
            messageId, 
            recordState => {
                ...recordState,
                recordType: newRecordType
            }
        )
    }

    /// Return the exchange-state map with one sender-receiver entry replaced (only phase update).
    ///
    /// - @param Node -> (Node -> Option[PayloadExchangeState]) currentPayloadExchangeState the current payload exchange state
    /// - @param Node sender the sender entry to update
    /// - @param Node receiver the receiver entry to update
    /// - @param PayloadExchangePhase newPayloadExchangePhase the replacement exchange phase
    /// - @returns Node -> (Node -> Option[PayloadExchangeState]) the computed result
    pure def setPayloadExchangeStatePhase(
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState]),
        sender: Node, 
        receiver: Node, 
        newPayloadExchangePhase: PayloadExchangePhase
    ): Node -> (Node -> Option[PayloadExchangeState]) = {
        val state = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
        currentPayloadExchangeState.setBy(
            sender,
            senderPayloadExchangeStates => senderPayloadExchangeStates.setBy(
                receiver, 
                _ => Some({
                    ...state,
                    phase: newPayloadExchangePhase
                })
            )
        )
    }

    /// Return the exchange-state map with one sender-receiver entry replaced (only ackDetermined update).
    ///
    /// - @param Node -> (Node -> Option[PayloadExchangeState]) currentPayloadExchangeState the current payload exchange state
    /// - @param Node sender the sender entry to update
    /// - @param Node receiver the receiver entry to update
    /// - @param bool newAckDetermined whether acknowledgements have been determined
    /// - @returns Node -> (Node -> Option[PayloadExchangeState]) the computed result
    pure def setPayloadExchangeStateAckDetermined(
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState]),
        sender: Node, 
        receiver: Node, 
        newAckDetermined: bool
    ): Node -> (Node -> Option[PayloadExchangeState]) = {
        val state = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
        currentPayloadExchangeState.setBy(
            sender,
            senderPayloadExchangeStates => senderPayloadExchangeStates.setBy(
                receiver, 
                _ => Some({
                    ...state,
                    ackDetermined: newAckDetermined
                })
            )
        )
    }

    /// Return the exchange-state map with one sender-receiver entry replaced (only messagesStored update).
    ///
    /// - @param Node -> (Node -> Option[PayloadExchangeState]) currentPayloadExchangeState the current payload exchange state
    /// - @param Node sender the sender entry to update
    /// - @param Node receiver the receiver entry to update
    /// - @param bool newMessagesStored whether received messages have been stored
    /// - @returns Node -> (Node -> Option[PayloadExchangeState]) the computed result
    pure def setPayloadExchangeStateMessagesStored(
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState]),
        sender: Node, 
        receiver: Node, 
        newMessagesStored: bool
    ): Node -> (Node -> Option[PayloadExchangeState]) = {
        val state = getPayloadExchangeStateOrIdle(currentPayloadExchangeState, sender, receiver)
        currentPayloadExchangeState.setBy(
            sender,
            senderPayloadExchangeStates => senderPayloadExchangeStates.setBy(
                receiver, 
                _ => Some({
                    ...state,
                    messagesStored: newMessagesStored
                })
            )
        )
    }

    /// Return the exchange-state map with one sender-receiver entry replaced.
    ///
    /// - @param Node -> (Node -> Option[PayloadExchangeState]) currentPayloadExchangeState the current payload exchange state
    /// - @param Node sender the sender entry to update
    /// - @param Node receiver the receiver entry to update
    /// - @param PayloadExchangePhase newPayloadExchangePhase the replacement exchange phase
    /// - @param bool newMessagesStored whether received messages have been stored
    /// - @param bool newAckDetermined whether acknowledgements have been determined
    /// - @returns Node -> (Node -> Option[PayloadExchangeState]) the computed result
    pure def setPayloadExchangeState(
        currentPayloadExchangeState: Node -> (Node -> Option[PayloadExchangeState]),
        sender: Node,
        receiver: Node,
        newPayloadExchangePhase: PayloadExchangePhase,
        newMessagesStored: bool,
        newAckDetermined: bool
    ): Node -> (Node -> Option[PayloadExchangeState]) = {
        currentPayloadExchangeState.setBy(
            sender,
            senderPayloadExchangeStates => senderPayloadExchangeStates.setBy(
                receiver,
                _ => Some({
                    phase: newPayloadExchangePhase,
                    messagesStored: newMessagesStored,
                    ackDetermined: newAckDetermined
                })
            )
        )
    }

    pure def setPayloadToNone(
        currentPayloadState: Node -> (Node -> Option[Payload]),
        fromNode: Node,
        toNode: Node
    ): Node -> (Node -> Option[Payload]) = {
        currentPayloadState.setBy(
            fromNode,
            fromNodePayloads => fromNodePayloads.setBy(
                toNode,
                toNodePayload => None
            )
        )
    }
}
