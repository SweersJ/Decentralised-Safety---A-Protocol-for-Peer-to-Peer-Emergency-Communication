/// Model the two-node interactive message synchronisation and acknowledgement protocol.
///
/// - @param Set[Node] NODES the protocol participants included in the model
/// - @param Node -> Set[MessageId] RANDOM_MESSAGE_IDS the initial message identifiers assigned to each node
/// - @returns interactive the protocol module
module interactive {
    // > General
    import basicSpells.* from "./../../../spells/basicSpells"
    // > Types
    import message_id.* from "./../#global/types/message_id"
    import message.* from "./../#global/types/message"
    import payload_id.* from "./../#global/types/payload_id"
    import payload.* from "./../#global/types/payload"
    import node_state.* from "./../#global/types/node_state"
    import node.* from "./../#global/types/node"
    import payload_exchange_phase.* from "./../#global/types/payload_exchange_phase"
    import payload_exchange_state.* from "./../#global/types/payload_exchange_state"
    import record_type.* from "./../#global/types/record_type"
    import record_state.* from "./../#global/types/record_state"
    // > Messages
    import messages.* from "./../#global/messages/messages"
    // > Helper functions
    import init_helpers(INIT_NODES = NODES).* from "./../#global/helper-functions/init"
    import guard_helpers.* from "./../#global/helper-functions/guards"
    import getter_helpers.* from "./../#global/helper-functions/getters"
    import setter_helpers.* from "./../#global/helper-functions/setters"
    import state_query_helpers.* from "./../#global/helper-functions/state_queries"
    // > Safety propositions
    import when_idle_not_messageStored_and_not_ackDetermined_safety.* from "./../#global/safety/when_idle_not_messageStored_and_not_ackDetermined"
    import when_AckReceived_acks_empty_safety.* from "./../#global/safety/when_AckReceived_acks_empty"
    import when_AckSent_messagesStored_ackDetermined_acks_non_empty_safety.* from "./../#global/safety/when_AckSent_messagesStored_ackDetermined_acks_non_empty"
    import message_payload_phases_safety.* from "./../#global/safety/message_payload_phases"
    import exchange_flag_phases_safety.* from "./../#global/safety/exchange_flag_phases"
    import pending_messages_belong_to_sender_safety.* from "./../#global/safety/pending_messages_belong_to_sender"
    import payload_message_invariant_safety.* from "./../#global/safety/payload_message_invariant"
    import payload_messages_are_pending_or_known_by_receiver_safety.* from "./../#global/safety/payload_messages_are_pending_or_known_by_receiver"
    import payload_messages_belong_to_sender_safety.* from "./../#global/safety/payload_messages_belong_to_sender"
    import sent_acks_are_sound_safety.* from "./../#global/safety/sent_acks_are_sound"
    import sent_ack_ids_match_stored_messages_safety.* from "./../#global/safety/sent_ack_ids_match_stored_messages"
    import ack_ids_match_payload_messages_safety.* from "./../#global/safety/ack_ids_match_payload_messages"
    import pending_acks_imply_nonempty_payload_safety.* from "./../#global/safety/pending_acks_imply_nonempty_payload"
    import determined_ack_covers_payload_safety.* from "./../#global/safety/determined_ack_covers_payload"
    import exactly_one_state_entry_per_node_pair_safety.* from "./../#global/safety/exactly_one_state_entry_per_node_pair"
    import each_node_has_exactly_one_message_store_safety.* from "./../#global/safety/each_node_has_exactly_one_message_store"
    import nodeState_record_keys_match_message_ids_safety.* from "./../#global/safety/nodeState_record_keys_match_message_ids"
    import message_references_belong_to_register_safety.* from "./../#global/safety/message_references_belong_to_register"
    import unique_message_ids_safety.* from "./../#global/safety/unique_message_ids"
    import self_nodeState_is_always_empty_safety.* from "./../#global/safety/self_nodeState_is_always_empty"
    import node_pairs_have_at_most_one_active_session_safety.* from "./../#global/safety/node_pairs_have_at_most_one_active_session"
    import idle_node_pairs_have_no_pending_payload_contents_safety.* from "./../#global/safety/idle_node_pairs_have_no_pending_payload_contents"
    import self_payloadState_is_always_empty_safety.* from "./../#global/safety/self_payloadState_is_always_empty"
    import distinct_node_pairs_have_payload_exchange_state_safety.* from "./../#global/safety/distinct_node_pairs_have_payload_exchange_state"
    import self_payloadExchangeState_is_always_empty_safety.* from "./../#global/safety/self_payloadExchangeState_is_always_empty"
    // > State variables
    import message_store.* from "./../#global/state-variables/message_store"
    import node_state_variable.* from "./../#global/state-variables/node_state"
    import payload_state.* from "./../#global/state-variables/payload_state"
    import payload_exchange_state_variable.* from "./../#global/state-variables/payload_exchange_state"
    // > Exports
    export message_store.*
    export node_state_variable.*
    export payload_state.*
    export payload_exchange_state_variable.*
    // import next_payload_id.* from "./../#global/state-variables/next_payload_id" // only for retransmission

    // ------------------------------------------------------------------------------------
    // CONSTANT VARIABLES
    // ------------------------------------------------------------------------------------

    /// Provide all protocol participants configured by an importing module.
    ///
    /// - @returns Set[Node] the modeled nodes
    const NODES: Set[Node]

    /// Provide the initial message identifiers configured for every protocol participant.
    ///
    /// - @returns Node -> Set[MessageId] the initial message identifiers indexed by node
    const RANDOM_MESSAGE_IDS: Node -> Set[MessageId]

    // ------------------------------------------------------------------------------------
    // HELPER FUNCTIONS
    // ------------------------------------------------------------------------------------

    // > GUARD FUNCTIONS

    /// Check whether a sender may advertise its pending messages to a peer.
    ///
    /// - @param Node sender the node creating offers
    /// - @param Node receiver the destination peer
    /// - @returns bool whether offers can be added
    def canAddOffers(sender: Node, receiver: Node): bool = {
        and {
            isPeerPair(sender, receiver),
            hasMessagesInMessageStore(messageStore, sender),
            getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver).phase == Idle,
            getPayloadExchangeStateOrIdle(payloadExchangeState, receiver, sender).phase == Idle,
        }
    }

    /// Check whether an offer payload may advance to the receiver.
    ///
    /// - @param Node sender the node advertising messages
    /// - @param Node receiver the destination peer
    /// - @returns bool whether the offers can be sent
    def canSendOffersPayload(sender: Node, receiver: Node): bool = {
        and {
            isPeerPair(sender, receiver),
            hasMessagesInMessageStore(messageStore, sender),
            hasPayloadOffersInMessageStore(payloadState, messageStore, sender, receiver),
            hasPayloadOffers(payloadState, sender, receiver),
            getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver).phase == OffersAdded,
        }
    }

    /// Check whether an in-flight offer payload may be received.
    ///
    /// - @param Node sender the node advertising messages
    /// - @param Node receiver the node receiving the offers
    /// - @returns bool whether the offers can be received
    def canReceiveOffersPayload(sender: Node, receiver: Node): bool = {
        and {
            isPeerPair(sender, receiver),
            hasOfferRecords(nodeState, sender, receiver),
            getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver).phase == OffersSent
        }
    }

    /// Check whether the receiver may request offered messages it does not store.
    ///
    /// - @param Node sender the node that supplied the offers
    /// - @param Node receiver the node selecting requests
    /// - @returns bool whether requests can be determined
    def canDetermineRequests(sender: Node, receiver: Node): bool = {
        and {
            isPeerPair(sender, receiver),
            hasOfferRecords(nodeState, sender, receiver),
            getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver).phase == OffersReceived
        }
    }

    /// Check whether a request payload may advance to the sender.
    ///
    /// - @param Node sender the node that supplied the offers
    /// - @param Node receiver the node returning requests
    /// - @returns bool whether the requests can be sent
    def canSendRequestsPayload(sender: Node, receiver: Node): bool = {
        and {
            isPeerPair(sender, receiver),
            // hasPayloadRequests(payloadState, receiver, sender), //FIXME: when the payload doesn't have any requests it can't proceed with the session. This happens when all offers are already known by the receiving node with CDSP acks need to be send in case of these things
            getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver).phase == RequestAdded
        }
    }

    /// Check whether an in-flight request payload may be received.
    ///
    /// - @param Node sender the node receiving the requests
    /// - @param Node receiver the node that selected them
    /// - @returns bool whether the requests can be received
    def canReceiveRequestsPayload(sender: Node, receiver: Node): bool = {
        and {
            isPeerPair(sender, receiver),
            // hasPayloadRequests(payloadState, receiver, sender), //FIXME: when the payload doesn't have any requests it can't proceed with the session. This happens when all offers are already known by the receiving node with CDSP acks need to be send in case of these things
            getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver).phase == RequestSent
        }
    }

    /// Check whether pending messages may be added to the pair's payload.
    ///
    /// - @param Node sender the node adding messages
    /// - @param Node receiver the destination peer
    /// - @returns bool the computed result
    def canAddMessages(sender: Node, receiver: Node): bool = {
        and {
            isPeerPair(sender, receiver),
            hasPayloadRequests(payloadState, receiver, sender),
            getPayloadExchangeStateOrIdle(payloadExchangeState, sender,receiver).phase == RequestReceived,
        }
    }

    /// Check whether the pair's populated message payload may be sent.
    ///
    /// - @param Node sender the node sending the payload
    /// - @param Node receiver the destination peer
    /// - @returns bool the computed result
    def canSendMessagesPayload(sender: Node, receiver: Node): bool = {
        and {
            isPeerPair(sender, receiver),
            hasMessagesInMessageStore(messageStore, sender),
            hasPayloadMessages(payloadState, sender, receiver),
            hasPayloadMessagesInMessageStore(payloadState, messageStore, sender, receiver),
            getPayloadExchangeStateOrIdle(payloadExchangeState, sender,receiver).phase == MessagesAdded,
        }
        
    }

    /// Check whether the receiver may receive the sender's in-flight message payload.
    ///
    /// - @param Node sender the node that sent the payload
    /// - @param Node receiver the node receiving the payload
    /// - @returns bool the computed result
    def canReceiveMessagesPayload(sender: Node, receiver: Node): bool = {
        and {
            isPeerPair(sender, receiver),
            hasMessageRecords(nodeState, sender, receiver),
            getPayloadExchangeStateOrIdle(payloadExchangeState, sender,receiver).phase == MessagesSent,
        }
    }

    /// Check whether a received payload's messages may be stored by the receiver.
    ///
    /// - @param Node sender the node that sent the payload
    /// - @param Node receiver the node storing the messages
    /// - @returns bool the computed result
    def canStoreReceivedMessages(sender: Node, receiver: Node): bool = {
        val state = getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver)

        and {
            isPeerPair(sender, receiver),
            state.phase == MessagesReceived,
            not(state.messagesStored),
        }
    }

    /// Check whether acknowledgements may be determined for a received payload.
    ///
    /// - @param Node sender the node that sent the payload
    /// - @param Node receiver the node determining acknowledgements
    /// - @returns bool the computed result
    def canDetermineAck(sender: Node, receiver: Node): bool = {
        val state = getPayloadExchangeStateOrIdle(payloadExchangeState, sender,receiver)

        and {
            isPeerPair(sender, receiver),
            state.phase == MessagesReceived,
            not(state.ackDetermined),
        }
    }

    /// Check whether the acknowledgement for a processed payload may be sent.
    ///
    /// - @param Node sender the original message sender
    /// - @param Node receiver the node sending the acknowledgement
    /// - @returns bool the computed result
    def canAckPayload(sender: Node, receiver: Node): bool = {
        val state = getPayloadExchangeStateOrIdle(payloadExchangeState, sender,receiver)

        and {
            isPeerPair(sender, receiver),
            state.phase == MessagesReceived,
            state.messagesStored,
            state.ackDetermined,
        }
    }

    /// Check whether the sender may receive the outstanding acknowledgement payload.
    ///
    /// - @param Node sender the original message sender
    /// - @param Node receiver the node returning the acknowledgement
    /// - @returns bool the computed result
    def canReceiveAckPayload(sender: Node, receiver: Node): bool = {
        and {
            isPeerPair(sender, receiver),
            hasPayloadAcks(payloadState, receiver, sender),
            getPayloadExchangeStateOrIdle(payloadExchangeState, sender,receiver).phase == AckSent,
        }
    }

    /// Check whether the pair may enter or remain in the idle phase.
    ///
    /// - @param Node sender the sending node
    /// - @param Node receiver the receiving node
    /// - @returns bool the computed result
    def canIdle(sender: Node, receiver: Node): bool = {
        val phase = getPayloadExchangeStateOrIdle(payloadExchangeState, sender,receiver).phase

        and {
            isPeerPair(sender, receiver),
            or {
                phase == Idle,
                phase == AckReceived,
                phase == RequestReceived and
                    not(hasPayloadRequests(payloadState, receiver, sender)),
            },
        }
        
    }
    
    // ------------------------------------------------------------------------------------
    // INIT ACTIONS
    // ------------------------------------------------------------------------------------

    /// Initialise all protocol state with the configured node messages.
    ///
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action init() = all {
        nodeState' = initNodeState(None),
        payloadState' = initPayloadState,
        messageStore' = initMessageStore(RANDOM_MESSAGE_IDS),
        payloadExchangeState' = initPayloadExchangeState
    }

    /// Initialise all protocol state with the supplied node messages.
    ///
    /// - @param Node -> Set[MessageId] messageIds the initial message identifiers indexed by node
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action initWithMessageIds(messageIds) = all {
        nodeState' = initNodeState(None),
        payloadState' = initPayloadState,
        messageStore' = initMessageStore(messageIds),
        payloadExchangeState' = initPayloadExchangeState
    }

    // ------------------------------------------------------------------------------------
    // STEP ACTIONS
    // ------------------------------------------------------------------------------------

    /// Perform one enabled protocol transition for a nondeterministically selected peer pair.
    ///
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action step() = {
        nondet sender = NODES.oneOf()
        nondet receiver = NODES.filter(
            n => n != sender
        ).oneOf()
        any {
            //TODO: add generate messages as step
            idle(sender, receiver),
            addOffers(sender, receiver),
            sendOffersPayload(sender, receiver),
            receiveOffersPayload(sender, receiver),
            determineRequests(sender, receiver),
            sendRequestsPayload(sender, receiver),
            receiveRequestsPayload(sender, receiver),
            addMessages(sender, receiver),
            sendMessagesPayload(sender, receiver),
            receiveMessagesPayload(sender, receiver),
            storeReceivedMessages(sender, receiver),
            determineAck(sender,receiver),
            sendAckPayload(sender, receiver),
            receiveAckPayload(sender, receiver),
        }
    }

    // ------------------------------------------------------------------------------------
    // PROCESS ACTIONS
    // ------------------------------------------------------------------------------------

    /// Reset an eligible peer pair to the idle exchange state without changing stored data.
    ///
    /// - @param Node sender the sending node
    /// - @param Node receiver the receiving node
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action idle(sender, receiver) = all {
        // Guards,
        canIdle(sender, receiver),

        // Next state updates
        messageStore' = messageStore,
        nodeState' = nodeState,
        payloadState' = payloadState,
        payloadExchangeState' = 
            setPayloadExchangeState(
                payloadExchangeState,
                sender,
                receiver,
                Idle,
                false,
                false,
            ),
    }

    /// Add the sender's pending offers to its payload for the receiver.
    ///
    /// - @param Node sender the node adding pending offers
    /// - @param Node receiver the destination peer
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action addOffers(sender, receiver) =
        val offerIds = getOfferMessageIds(nodeState, messageStore, sender, receiver)
        all {
            // Guards
            canAddOffers(sender, receiver),

            // Next state updates
            messageStore' = messageStore,
            nodeState' = nodeState,
            payloadState' = payloadState.setBy(
                sender,
                senderPayload => senderPayload.setBy(
                    receiver,
                    receiverPayload =>
                        match receiverPayload {
                            | None => Some({
                                payloadId: 0,
                                acks: Set(),
                                offers: offerIds, //TODO: retransmission: add all offer records that are still in the nodestate to this receiving node
                                requests: Set(), //TODO: retransmission: add all request records that are still in the nodestate to this receiving node
                                messages: Set()
                            })
                            | Some(payload) => Some({
                                ...payload, //TODO: retransmission: add all records that are still in the nodestate to this receiving node
                                offers: offerIds
                            })
                        }
                )
            ),
            payloadExchangeState' = 
                setPayloadExchangeStatePhase(
                    payloadExchangeState, 
                    sender,
                    receiver,
                    OffersAdded,
                ),
        }

    /// Mark the populated offer payload as sent to the receiver.
    ///
    /// - @param Node sender the node advertising messages
    /// - @param Node receiver the destination peer
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action sendOffersPayload(sender, receiver) = all {
        // Guards
        canSendOffersPayload(sender, receiver),

        // Next state updates
        messageStore' = messageStore,
        nodeState' = nodeState.setBy(
            sender, 
            senderNodeStates => senderNodeStates.setBy(
                receiver, 
                receiverNodeState => getPayloadOffers(payloadState, sender, receiver).fold(
                    receiverNodeState, 
                    (updated, id) => {
                        val offerRecord = { messageId: id, recordType: OfferRecord }

                        if (updated.has(id)) {
                            val existing = updated.get(id)
                            if (existing.recordType != MessageRecord)
                                updated.put(id, offerRecord)
                            else
                                updated
                        } else {
                            updated.put(id, offerRecord)
                        }
                    }
                )
            )),
        payloadState' = payloadState,
        payloadExchangeState' = 
            setPayloadExchangeStatePhase(
                payloadExchangeState, 
                sender, 
                receiver, 
                OffersSent
            ),
    }

    /// Mark the in-flight offer payload as received by the peer.
    ///
    /// - @param Node sender the node advertising messages
    /// - @param Node receiver the node receiving the offers
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action receiveOffersPayload(sender, receiver) = all {
        // Guards
        canReceiveOffersPayload(sender, receiver),

        // Next state updates
        messageStore' = messageStore,
        nodeState' = nodeState,
        payloadState' = payloadState,
        payloadExchangeState' = 
            setPayloadExchangeStatePhase(
                payloadExchangeState, 
                sender, 
                receiver, 
                OffersReceived,
            ),
    }

    /// Add requests for offered messages absent from the receiver's message store.
    ///
    /// - @param Node sender the node that supplied the offers
    /// - @param Node receiver the node selecting requests
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action determineRequests(sender, receiver) = all {
        // Guards
        canDetermineRequests(sender, receiver),

        // Next state updates
        messageStore' = messageStore,
        nodeState' = nodeState,
        payloadState' =
            val requestIds = getPayloadOffers(payloadState, sender, receiver)
                .exclude(getSetMessageIds(getMessagesMessageStore(messageStore, receiver)))
            payloadState.setBy(
                receiver,
                receiverPayloads => receiverPayloads.setBy(
                    sender,
                    senderPayload =>
                        match senderPayload {
                            | Some(payload) => Some(
                                { 
                                    ...payload,  //TODO: retransmission: add all records that are still in the nodestate to this receiving node
                                    requests: payload.requests.union(requestIds)
                                }
                            )
                            | None => Some(
                                {
                                    payloadId: 0,
                                    offers: Set(),//TODO: retransmission: add all offer records that are still in the nodestate to this receiving node
                                    requests: requestIds, //TODO: retransmission: add all request records that are still in the nodestate to this receiving node
                                    messages: Set(), //TODO: retransmission: add all message records that are still in the nodestate to this receiving node
                                    acks: Set()
                                }
                            )
                        }
                )
            ),
        payloadExchangeState' = 
            setPayloadExchangeStatePhase(
                payloadExchangeState, 
                sender, 
                receiver, 
                RequestAdded,
            ),
    }

    /// Mark the request payload as sent back to the offering node.
    ///
    /// - @param Node sender the node that supplied the offers
    /// - @param Node receiver the node returning requests
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action sendRequestsPayload(sender, receiver) = all {
        // Guards
        canSendRequestsPayload(sender, receiver),

        // Next state updates
        messageStore' = messageStore,
        nodeState' = 
            val requestIds = getPayloadOffers(payloadState, sender, receiver)
                .exclude(getSetMessageIds(getMessagesMessageStore(messageStore, receiver)))
            nodeState.setBy(
                receiver,
                receiverStates => receiverStates.setBy(
                    sender,
                    senderState => requestIds.exclude(senderState.keys())
                        .fold(senderState, (state, id) =>
                            state.put(id, { messageId: id, recordType: RequestRecord })
                        )
                )
            ),
        payloadState' = setPayloadToNone(payloadState, sender, receiver),
        payloadExchangeState' =  
            setPayloadExchangeStatePhase(
                payloadExchangeState, 
                sender, 
                receiver, 
                RequestSent,
            ),
    }

    /// Mark the in-flight request payload as received by the offering node.
    ///
    /// - @param Node sender the node receiving the requests
    /// - @param Node receiver the node that selected them
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action receiveRequestsPayload(sender, receiver) = all {
        // Guards
        canReceiveRequestsPayload(sender, receiver),

        // Next state updates
        messageStore' = messageStore,
        nodeState' = nodeState,
        payloadState' = payloadState,
        payloadExchangeState' =
            setPayloadExchangeStatePhase(
                payloadExchangeState, 
                sender, 
                receiver, 
                RequestReceived,
            ),
    }

    /// Add the sender's pending messages to its payload for the receiver.
    ///
    /// - @param Node sender the node adding pending messages
    /// - @param Node receiver the destination peer
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action addMessages(sender, receiver) =
        val messageIds = getMessagesMessageIds(nodeState, payloadState, sender, receiver)
        all {
            // Guards
            canAddMessages(sender, receiver),
        
            // Next state updates
            messageStore' = messageStore,
            nodeState' = nodeState,
            payloadState' = payloadState.setBy(
                sender,
                senderPayload => senderPayload.setBy(
                    receiver,
                    receiverPayload =>
                        match receiverPayload {
                            | None => Some({
                                payloadId: 0,
                                acks: Set(),
                                offers: Set(), //TODO: retransmission: add all offer records that are still in the nodestate to this receiving node
                                requests: Set(), //TODO: retransmission: add all request records that are still in the nodestate to this receiving node
                                messages: getMessages(messageIds) //TODO: retransmission: add all message records that are still in the nodestate to this receiving node
                            })
                            | Some(payload) => Some({
                                ...payload,
                                offers: payload.offers.exclude(messageIds),
                                messages: getMessages(messageIds)
                            })
                        }
                )
            ),
            payloadExchangeState' =  
                setPayloadExchangeStatePhase(
                    payloadExchangeState, 
                    sender, 
                    receiver, 
                    MessagesAdded,
                ),
        }

    /// Mark the sender's populated message payload as sent to the receiver.
    ///
    /// - @param Node sender the node sending the message payload
    /// - @param Node receiver the destination peer
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action sendMessagesPayload(sender, receiver) = all {
        // Guards
        canSendMessagesPayload(sender, receiver),
        
        // Next state updates
        messageStore' = messageStore,
        nodeState' = nodeState.setBy(
            sender, 
            senderNodeStates => senderNodeStates.setBy(
                receiver, 
                receiverNodeState => getPayloadMessages(payloadState, sender, receiver).fold(
                    receiverNodeState,
                    (updated, message) => {
                        val id = message.messageId
                        val messageRecord = { messageId: id, recordType: MessageRecord }

                        if (updated.has(id)) {
                            val existing = updated.get(id)
                            if (existing.recordType == OfferRecord)
                                updated.put(id, messageRecord)
                            else
                                if (existing.recordType == RequestRecord)
                                    // Remove the request record to this receiving node as the sending node is now sending it. Therefore, it doesn't need to be requested.
                                    updated.mapRemove(id)
                                else
                                    updated
                        } else {
                            updated.put(id, messageRecord)
                        }
                    }
                )
            )
        ),
        payloadState' = setPayloadToNone(payloadState, receiver, sender),
        payloadExchangeState' =  
            setPayloadExchangeStatePhase(
                payloadExchangeState, 
                sender, 
                receiver, 
                MessagesSent,
            ),
    }

    /// Mark an in-flight message payload as received by the receiver.
    ///
    /// - @param Node sender the node that sent the message payload
    /// - @param Node receiver the node receiving it
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action receiveMessagesPayload(sender, receiver) = all {
        // Guards
        canReceiveMessagesPayload(sender, receiver),
        
        // Next state updates
        messageStore' = messageStore,
        nodeState' = nodeState,
        payloadState' = payloadState,
        payloadExchangeState' =  
            setPayloadExchangeStatePhase(
                payloadExchangeState, 
                sender, 
                receiver, 
                MessagesReceived,
            ),
    }

    /// Store received messages and update the receiver's knowledge of the sender.
    ///
    /// - @param Node sender the node that sent the messages
    /// - @param Node receiver the node storing them
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action storeReceivedMessages(sender, receiver) = all {
        // Guards
        canStoreReceivedMessages(sender, receiver),
        
        // Next state updates
        messageStore' = messageStore.setBy(
            receiver,
            receiverStore => receiverStore.union(
                getPayloadMessages(payloadState, sender, receiver)
            )
        ),
        nodeState' = nodeState.setBy(
            receiver,
            receiverState => receiverState.setBy(
                sender,
                senderState => senderState.mapRemoveAll(
                    getSetMessageIds(
                        getPayloadMessages(payloadState, sender, receiver)
                    ).intersect(
                        getNodeStateFilteredRecordState(
                            nodeState, 
                            receiver, 
                            sender, 
                            RequestRecord
                        ).keys()
                    )
                )
            )
        ),
        payloadState' = payloadState,
        payloadExchangeState' = 
            setPayloadExchangeStateMessagesStored(
                payloadExchangeState,
                sender,
                receiver,
                true,
            ),
    }

    /// Determine acknowledgement identifiers for all messages in a received payload.
    ///
    /// - @param Node sender the original message sender
    /// - @param Node receiver the node determining acknowledgements
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action determineAck(sender, receiver) = all {
        // Guards
        canDetermineAck(sender, receiver),

        // Next state updates
        messageStore' = messageStore,
        nodeState' = nodeState,
        payloadState' = payloadState.setBy(
            receiver,
            fromReceiverPayloads => fromReceiverPayloads.setBy(
                sender,
                toSenderPayload =>
                    match toSenderPayload {
                        | Some(payload) => Some({
                            ...payload,
                            // Acknowledge every message received from the sender.
                            messages: Set(),
                            acks: getSetMessageIds(getPayloadMessages(payloadState, sender, receiver))
                        })
                        | None => Some({
                            payloadId: 0,
                            offers: Set(),
                            requests: Set(),
                            acks: getSetMessageIds(getPayloadMessages(payloadState, sender, receiver)),
                            messages: Set()
                        })
                    }
            )
        ),
        payloadExchangeState' = 
            setPayloadExchangeStateAckDetermined(
                payloadExchangeState,
                sender,
                receiver,
                true,
            ),
    }

    /// Mark a determined acknowledgement payload as sent.
    ///
    /// - @param Node sender the original message sender
    /// - @param Node receiver the node sending the acknowledgement
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action sendAckPayload(sender, receiver) = all {
        // Guards
        canAckPayload(sender, receiver),

        // Next state updates
        messageStore' = messageStore,
        nodeState' = nodeState,
        payloadState' = setPayloadToNone(payloadState, sender, receiver),
        payloadExchangeState' = 
            setPayloadExchangeStatePhase(
                payloadExchangeState,
                sender, 
                receiver, 
                AckSent,
            ),
    }


    /// Receive acknowledgements and remove acknowledged messages from pending state and payload.
    /// With retransmission, the sender can now check with the offers and the acks if everything 
    /// has been delivered or resend specific messages.
    ///
    /// - @param Node sender the node receiving the acknowledgement
    /// - @param Node receiver the node that produced it
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action receiveAckPayload(sender, receiver) = all {
        // Guards
        canReceiveAckPayload(sender, receiver),

        // Next state updates
        messageStore' = messageStore,
        nodeState' = 
            val ackIds = getPayloadAcks(payloadState, receiver, sender)
            val acknowledgedMessageIds = getMessageRecordIds(nodeState, sender, receiver).intersect(ackIds)

            nodeState.setBy(
                sender,
                senderState => senderState.setBy(
                    receiver,
                    receiverState => receiverState.mapRemoveAll(acknowledgedMessageIds)
                )
            ),
        payloadState' = 
            setPayloadToNone(
                payloadState, 
                receiver, 
                sender
            ),
        payloadExchangeState' = 
            setPayloadExchangeStatePhase(
                payloadExchangeState,
                sender, 
                receiver, 
                AckReceived,
            ),
    }

    // ------------------------------------------------------------------------------------
    // HELPER VERIFICATION ACTIONS
    // ------------------------------------------------------------------------------------

    /// Receive an eligible message payload for some nondeterministically chosen peer pair.
    ///
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action someReceiveMessagesPayload() = {
        nondet sender = NODES.oneOf()
        nondet receiver = NODES.filter(n => n != sender).oneOf()
        receiveMessagesPayload(sender, receiver)
    }

    /// Determine acknowledgements for some nondeterministically chosen peer pair.
    ///
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action someDetermineAck() = {
        nondet sender = NODES.oneOf()
        nondet receiver = NODES.filter(n => n != sender).oneOf()
        determineAck(sender, receiver)
    }

    /// Receive an acknowledgement for some nondeterministically chosen peer pair.
    ///
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action someReceiveAckPayload() = {
        nondet sender = NODES.oneOf()
        nondet receiver = NODES.filter(n => n != sender).oneOf()
        receiveAckPayload(sender, receiver)
    }

    // -------------------------------------------------------------------------------------
    // SAFETY PROPOSITIONS
    // -------------------------------------------------------------------------------------

    /// Check a condition for every peer exchange in the specified phases.
    def offer_phase_holds(phases: Set[PayloadExchangePhase], check: (Node, Node) => bool): bool =
        NODES.forall(sender =>
            NODES.filter(receiver => isPeerPair(sender, receiver)).forall(receiver =>
                getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver).phase.in(phases)
                    implies check(sender, receiver)
            )
        )

    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-offer".
    val offer_ids_belong_to_sender =
        offer_phase_holds(Set(OffersAdded, OffersSent, OffersReceived), (sender, receiver) =>
            hasPayloadOffersInMessageStore(payloadState, messageStore, sender, receiver)
        )

    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-offer".
    val offer_ids_exclude_message_records =
        offer_phase_holds(Set(OffersAdded, OffersSent, OffersReceived), (sender, receiver) =>
            getPayloadOffers(payloadState, sender, receiver)
                .intersect(getMessageRecordIds(nodeState, sender, receiver)) == Set()
        )

    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-offer".
    val prepared_offers_include_existing_offer_records =
        offer_phase_holds(Set(OffersAdded), (sender, receiver) =>
            getOfferRecordIds(nodeState, sender, receiver)
                .subseteq(getPayloadOffers(payloadState, sender, receiver))
        )

    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-offer".
    val sent_and_received_offers_are_nonempty =
        offer_phase_holds(Set(OffersSent, OffersReceived), (sender, receiver) =>
            hasPayloadOffers(payloadState, sender, receiver)
        )

    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-offer".
    val prepared_offers_match_eligible_message_ids =
        offer_phase_holds(Set(OffersAdded), (sender, receiver) => {
            val storedIds = getSetMessageIds(getMessagesMessageStore(messageStore, sender))
            val existingOffers = getOfferRecordIds(nodeState, sender, receiver)
            val messageRecords = getMessageRecordIds(nodeState, sender, receiver)
            val expectedOffers = storedIds.union(existingOffers).exclude(messageRecords)
            getPayloadOffers(payloadState, sender, receiver) == expectedOffers
        })

    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-offer".
    val sent_offer_ids_have_offer_records =
        offer_phase_holds(Set(OffersSent), (sender, receiver) =>
            getPayloadOffers(payloadState, sender, receiver)
                .subseteq(getOfferRecordIds(nodeState, sender, receiver))
        )

    /// Check that prepared requests match the offers missing from the receiver's store.
    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-request".
    val prepared_requests_match_missing_offers =
        NODES.forall(sender =>
            NODES.filter(receiver => isPeerPair(sender, receiver)).forall(receiver => {
                val exchange = getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver)
                exchange.phase == RequestAdded implies {
                    val offeredIds = getPayloadOffers(payloadState, sender, receiver)
                    val storedIds = getSetMessageIds(getMessagesMessageStore(messageStore, receiver))
                    getPayloadRequests(payloadState, receiver, sender) == offeredIds.exclude(storedIds)
                }
            })
        )

    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-request".
    val prepared_messages_cover_requests =
        NODES.forall(sender =>
            NODES.filter(receiver => isPeerPair(sender, receiver)).forall(receiver =>
                getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver).phase == MessagesAdded
                    implies getPayloadRequests(payloadState, receiver, sender)
                        .subseteq(getSetMessageIds(getPayloadMessages(payloadState, sender, receiver)))
            )
        )

    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-request".
    val empty_requests_do_not_start_message_transfer =
        NODES.forall(sender =>
            NODES.filter(receiver => isPeerPair(sender, receiver)).forall(receiver =>
                (getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver).phase == RequestReceived
                    and not(hasPayloadRequests(payloadState, receiver, sender)))
                    implies (not(canAddMessages(sender, receiver)) and canIdle(sender, receiver))
            )
        )



    /// Assert that each configured node has exactly one message store.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val each_node_has_exactly_one_message_store =
        each_node_has_exactly_one_message_store_predicate(NODES, messageStore)

    /// Assert that each ordered node pair has exactly one nodeState entry.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val nodeState_has_exactly_one_entry_per_node_pair =
        exactly_one_state_entry_per_node_pair(NODES, nodeState)

    /// Assert that each ordered node pair has exactly one payloadState entry.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val payloadState_has_exactly_one_entry_per_node_pair =
        exactly_one_state_entry_per_node_pair(NODES, payloadState)

    /// Assert that each ordered node pair has exactly one payloadExchangeState entry.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val payloadExchangeState_has_exactly_one_entry_per_node_pair =
        exactly_one_state_entry_per_node_pair(NODES, payloadExchangeState)

    /// Assert that each distinct ordered node pair has an exchange state.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val distinct_node_pairs_have_payload_exchange_state =
        distinct_node_pairs_have_payload_exchange_state_predicate(NODES, payloadExchangeState)

    /// Assert that each stored record carries the message ID used as its key.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val nodeState_record_keys_match_message_ids =
        nodeState_record_keys_match_message_ids_predicate(nodeState)

    /// Assert that each node stores at most one message per message ID.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val message_stores_have_unique_message_ids =
        message_stores_have_unique_message_ids_predicate(messageStore)

    /// Assert that each payload contains at most one message per message ID.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val payloads_have_unique_message_ids =
        payloads_have_unique_message_ids_predicate(payloadState)

    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val payload_message_ids_are_unique_across_fields =
        payload_message_ids_are_unique_across_fields_predicate(payloadState)

    /// Assert that messages with the same ID agree across stores and payloads.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val message_ids_identify_consistent_messages =
        message_ids_identify_consistent_messages_predicate(messageStore, payloadState)

    /// Assert that every message reference uses an ID from the register.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val message_references_belong_to_register =
        message_references_belong_to_register_predicate(messageStore, nodeState, payloadState)

    /// Assert that every node's synchronisation state for itself remains empty.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val self_nodeState_is_always_empty =
        self_nodeState_is_always_empty_predicate(NODES, nodeState)

    /// Assert that every node's payload addressed to itself remains empty.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val self_payloadState_is_always_empty =
        self_payloadState_is_always_empty_predicate(NODES, payloadState)

    /// Assert that only one exchange between two nodes can be active.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-model-behaviour-safety".
    val node_pairs_have_at_most_one_active_session =
        node_pairs_have_at_most_one_active_session_predicate(NODES, payloadExchangeState)

    /// Require empty payload contents in both directions when both sessions are idle.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-model-behaviour-safety".
    val idle_node_pairs_have_no_pending_payload_contents =
        idle_node_pairs_have_no_pending_payload_contents_predicate(NODES, payloadState, payloadExchangeState)

    /// Assert that every node's exchange state with itself remains at its default.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val self_payloadExchangeState_is_always_empty =
        self_payloadExchangeState_is_always_empty_predicate(
            NODES,
            payloadExchangeState
        )

    /// Assert that every payload message is pending or already known by the receiver.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:shared-model-behaviour-safety" (different)
    val payload_messages_are_pending_or_known_by_receiver =
        payload_messages_are_pending_or_known_by_receiver_predicate(
            NODES,
            messageStore,
            payloadState,
            (sender, receiver, message) =>
                message.in(getMessages(getPendingMessageIds(getNodeState(nodeState, sender, receiver), messageStore, sender)))
        )

    /// Assert that every payload message exists in the sender's message store.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:shared-model-behaviour-safety"
    val payload_messages_belong_to_sender =
        payload_messages_belong_to_sender_predicate(NODES, messageStore, payloadState)

    /// Combine the payload-message ownership and receiver-knowledge safety properties.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:shared-model-behaviour-safety"
    val payload_message_invariant =
        payload_message_invariant_predicate(
            payload_messages_are_pending_or_known_by_receiver,
            payload_messages_belong_to_sender,
            pending_messages_belong_to_sender
        )

    /// Assert that every message pending for a receiver belongs to the sender.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:shared-model-behaviour-safety" (different)
    val pending_messages_belong_to_sender =
        pending_messages_belong_to_sender_predicate(
            NODES,
            messageStore,
            (sender, receiver) => getPendingMessageIds(getNodeState(nodeState, sender, receiver), messageStore, sender)
        )

    /// Assert that acknowledgement identifiers refer to messages in the same payload.
    /// Note: check inclusion instead of equality like with determined_ack_covers_payload
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-model-behaviour-safety".
    val ack_ids_match_payload_messages =
        ack_ids_match_payload_messages_predicate(NODES, payloadState, payloadExchangeState)

    /// Assert that sent acknowledgement identifiers refer to messages stored by the receiver.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:shared-model-behaviour-safety".
    val sent_ack_ids_match_stored_messages =
        sent_ack_ids_match_stored_messages_predicate(NODES, messageStore, payloadState, payloadExchangeState)

    /// Combine the acknowledgement soundness safety properties.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:shared-model-behaviour-safety".
    val sent_acks_are_sound =
        sent_acks_are_sound_predicate(NODES, messageStore, payloadState, payloadExchangeState)

    /// Assert that a nonempty acknowledgement set implies a nonempty message payload.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:shared-model-behaviour-safety".
    val pending_acks_imply_nonempty_payload =
        pending_acks_imply_nonempty_payload_predicate(NODES, payloadState, payloadExchangeState)

    /// Require exact acknowledgement coverage while the received payload is kept.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:shared-model-behaviour-safety".
    val determined_ack_covers_payload =
        determined_ack_covers_payload_predicate(NODES, payloadState, payloadExchangeState)

    /// Assert that the idle phase has neither stored-message nor determined-ack flags set.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-model-behaviour-safety".
    val when_idle_not_messageStored_and_not_ackDetermined =
        when_idle_not_messageStored_and_not_ackDetermined_predicate(NODES, payloadExchangeState)

    /// Assert that the MessagesAdded phase always has a nonempty message payload.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-model-behaviour-safety".
    val when_MessagesAdded_payload_messages_non_empty =
        phase_requires_nonempty_message_payload(NODES, payloadState, payloadExchangeState, MessagesAdded)

    /// Assert that the MessagesSent phase always has a nonempty message payload.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-model-behaviour-safety".
    val when_MessagesSent_payload_messages_non_empty =
        phase_requires_nonempty_message_payload(NODES, payloadState, payloadExchangeState, MessagesSent)

    /// Assert that AckSent follows storage and acknowledgement determination with nonempty acknowledgements.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:shared-model-behaviour-safety".
    val when_AckSent_messagesStored_ackDetermined_acks_non_empty =
        when_AckSent_messagesStored_ackDetermined_acks_non_empty_predicate(NODES, payloadState, payloadExchangeState)

    /// Assert that acknowledgement receipt leaves the acknowledgement set empty.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:shared-model-behaviour-safety".
    val when_AckReceived_acks_empty =
        when_AckReceived_acks_empty_predicate(NODES, payloadState, payloadExchangeState)

    /// Assert that acknowledgement determination occurs only in compatible exchange phases.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-model-behaviour-safety".
    val when_ackDetermined =
        when_ackDetermined_predicate(NODES, payloadExchangeState)

    /// Assert that received-message storage occurs only in compatible exchange phases.
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-model-behaviour-safety".
    val when_messagesStored =
        when_messagesStored_predicate(NODES, payloadExchangeState)

    // -------------------------------------------------------------------------------------
    // FAIRNESS PROPOSITIONS
    // -------------------------------------------------------------------------------------

    /// Require weak fairness for receiving some sent message payload.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Liveness and Fairness / Message Delivery.
    temporal receive_messages_payload_fairness =
        someReceiveMessagesPayload.weakFair(Set(payloadExchangeState))

    /// Require weak fairness for determining some payload acknowledgement.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Liveness and Fairness / Ack Delivery.
    temporal determine_ack_fairness =
        someDetermineAck.weakFair(Set(payloadState))

    /// Require weak fairness for receiving some acknowledgement payload.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Liveness and Fairness / Ack Delivery.
    temporal receive_ack_payload_fairness =
        someReceiveAckPayload.weakFair(Set(nodeState))

    /// Define fairness for the complete delivery, acknowledgement, and idle protocol cycle.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Liveness and Fairness.
    temporal protocol_fairness =
        delivery_fairness
        and acknowledgement_fairness
        and NODES.forall(
            sender => NODES.forall(
                receiver =>
                    isPeerPair(sender, receiver) implies
                        idle(sender, receiver)
                            .weakFair(Set(payloadExchangeState))
            )
        )

    /// Define weak fairness for every message-delivery action and peer pair.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Liveness and Fairness / Message Delivery.
    temporal delivery_fairness =
        NODES.forall(
            sender => NODES.forall(
                receiver =>
                    isPeerPair(sender, receiver) implies (
                        and {
                            addMessages(sender, receiver).weakFair(Set(payloadExchangeState)),
                            sendMessagesPayload(sender, receiver).weakFair(Set(payloadExchangeState)),
                            receiveMessagesPayload(sender, receiver).weakFair(Set(payloadExchangeState)),
                            storeReceivedMessages(sender, receiver).weakFair(Set(payloadExchangeState)),
                        }
                    )
            )
        )

    /// Define weak fairness for every acknowledgement action and peer pair.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Liveness and Fairness / Ack Delivery.
    temporal acknowledgement_fairness =
        NODES.forall(
            sender => NODES.forall(
                receiver =>
                    isPeerPair(sender, receiver) implies (
                        and {
                            determineAck(sender, receiver).weakFair(Set(payloadExchangeState)),
                            sendAckPayload(sender, receiver).weakFair(Set(payloadExchangeState)),
                            receiveAckPayload(sender, receiver).weakFair(Set(payloadExchangeState)),
                        }
                    )
            )
        )

    // -------------------------------------------------------------------------------------
    // LIVENESS PROPOSITIONS
    // -------------------------------------------------------------------------------------

    /// Ensure each node's message store never loses previously stored messages.
    ///
    /// NOT CONVERTABLE TO TLA+
    /// This proposition produces error:
    ///     [] followed by action not of form [A]_v
    /// Therefore it can't be used
    ///
    /// - @returns bool whether the proposition holds
    // temporal messageStores_are_monotonic = 
    //     always(
    //         NODES.forall(
    //             n => messageStore.get(n).subseteq(
    //                 next(messageStore.get(n))
    //             )
    //         )
    //     )
    
    /// Assert that every in-flight payload is eventually received under receive fairness.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Liveness and Fairness / Message Delivery.
    temporal in_flight_payload_is_eventually_received =
        receive_messages_payload_fairness implies (
            NODES.forall(
                sender => NODES.forall(
                    receiver => isPeerPair(sender, receiver) implies
                        hasInFlightPayload(getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver))
                        leadsTo getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver).phase == MessagesReceived
                )
            )
        )

    /// Assert that every sent payload is eventually acknowledged under delivery fairness.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Liveness and Fairness / Ack Delivery.
    temporal pending_payload_is_eventually_acknowledged =
        (receive_messages_payload_fairness and determine_ack_fairness) implies (
            NODES.forall(
                sender => NODES.forall(
                    receiver => isPeerPair(sender, receiver) implies
                        and {
                            hasPayloadMessages(payloadState, sender, receiver),
                            getPayloadExchangeStateOrIdle(payloadExchangeState, sender,receiver).phase == MessagesSent,
                        }
                        leadsTo hasPayloadAcks(payloadState, sender, receiver)
                )
            )
        )

    /// Assert that every pending acknowledgement is eventually cleared under delivery and acknowledgement fairness.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Liveness and Fairness / Ack Delivery.
    temporal pending_ack_is_eventually_cleared =
        (delivery_fairness and acknowledgement_fairness) implies (
            NODES.forall(
                sender => NODES.forall(
                    receiver => isPeerPair(sender, receiver) implies
                        hasPayloadAcks(payloadState, sender, receiver)
                        leadsTo not(hasPayloadAcks(payloadState, sender, receiver))
                )
            )
        )

    /// Ensure a pending message ID is removed only after the receiver stores the message.
    ///
    /// Not liveness, but temporal safety property
    /// NOT CONVERTABLE TO TLA+
    /// This proposition produces error:
    ///     [] followed by action not of form [A]_v
    /// Therefore it can't be used
    ///
    /// - @returns bool whether the proposition holds
    // temporal pending_message_id_removed_only_after_storage =
    //     NODES.forall(
    //         sender => NODES.forall(
    //             receiver =>
    //                 isPeerPair(sender, receiver) implies
    //                 MESSAGES.keys().forall(
    //                     id =>
    //                         always(
    //                             (
    //                                 id.in(
    //                                     getSetMessageIds(
    //                                         getMessages(getPendingMessageIds(getNodeState(nodeState, sender, receiver), messageStore, sender))
    //                                     )
    //                                 )
    //                                 and next(
    //                                     not(
    //                                         id.in(
    //                                             getSetMessageIds(
    //                                                 getMessages(getPendingMessageIds(getNodeState(nodeState, sender, receiver), messageStore, sender))
    //                                             )
    //                                         )
    //                                     )
    //                                 )
    //                             )
    //                             implies next(
    //                                 id.in(
    //                                     getSetMessageIds(
    //                                         getMessagesMessageStore(messageStore, receiver)
    //                                     )
    //                                 )
    //                             )
    //                         )
    //                 )
    //         )
    //     )

    /// Assert that acknowledged messages are eventually removed under delivery and acknowledgement fairness.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Liveness and Fairness / Ack Delivery.
    temporal acknowledged_messages_are_eventually_removed =
        (delivery_fairness and acknowledgement_fairness) implies (
            NODES.forall(
                sender => NODES.forall(
                    receiver =>
                        isPeerPair(sender, receiver) implies
                        MESSAGES.keys().forall(
                            id =>
                                id.in(getPayloadAcks(payloadState, sender, receiver))
                                leadsTo (
                                    not(
                                        id.in(
                                            getPendingMessageIds(getNodeState(nodeState, sender, receiver), messageStore, sender)
                                        )
                                    )
                                    and not(
                                        id.in(
                                            payloadMessageIds(getPayload(payloadState, sender, receiver))
                                        )
                                    )
                                )
                        )
                )
            )
        )

    /// Assert that pending messages eventually reach the receiver under delivery fairness.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Liveness and Fairness / Message Delivery.
    temporal pending_messages_are_eventually_delivered =
        delivery_fairness implies (
            NODES.forall(
                sender => NODES.forall(
                    receiver =>
                        isPeerPair(sender, receiver) implies
                        MESSAGES.keys().forall(
                            id =>
                                id.in(
                                    getPendingMessageIds(getNodeState(nodeState, sender, receiver), messageStore, sender)
                                )
                                leadsTo id.in(
                                    getSetMessageIds(
                                        getMessagesMessageStore(messageStore, receiver)
                                    )
                                )
                        )
                )
            )
        )

    /// Assert that pending messages eventually leave sender state under protocol fairness.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Liveness and Fairness / Message Delivery.
    temporal pending_messages_are_eventually_cleared =
        protocol_fairness implies (
            NODES.forall(
                sender => NODES.forall(
                    receiver =>
                        isPeerPair(sender, receiver) implies
                        MESSAGES.keys().forall(
                            id =>
                                id.in(
                                    getPendingMessageIds(getNodeState(nodeState, sender, receiver), messageStore, sender)
                                )
                                leadsTo not(
                                    id.in(
                                        getPendingMessageIds(getNodeState(nodeState, sender, receiver), messageStore, sender)
                                    )
                                )
                        )
                )
            )
        )

    /// Ensure changes to one exchange direction leave the reverse payload unchanged.
    ///
    /// NOT CONVERTABLE TO TLA+
    /// This proposition produces error:
    ///     [] followed by action not of form [A]_v
    ///
    /// - @returns bool whether the proposition holds
    // temporal reverse_payload_is_unchanged =
    //     always(
    //         NODES.forall(
    //             sender => NODES.forall(
    //                 receiver =>
    //                     isPeerPair(sender, receiver) implies (
    //                         (
    //                             next(
    //                                 getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver)
    //                             )
    //                             != getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver)
    //                             or
    //                             next(
    //                                 getPayload(payloadState, sender, receiver)
    //                             )
    //                             != getPayload(payloadState, sender, receiver)
    //                         )
    //                         implies
    //                         next(
    //                             getPayload(payloadState, receiver, sender)
    //                         )
    //                         == getPayload(payloadState, receiver, sender)
    //                     )
    //             )
    //         )
    //     )

    // -------------------------------------------------------------------------------------
    // WITNESS-STYLE PROPOSITIONS (NON-INVARIANTS)
    // -------------------------------------------------------------------------------------
    /* > start witness with 'can_' for quint runner */

    /// Witness that a reachable state may contain messages pending for a peer.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Reachability Witnesses.
    val can_have_pending_messages =
        NODES.exists(
            sender => NODES.exists(
                receiver => 
                    and {
                        isPeerPair(sender, receiver),
                        getPendingMessageIds(getNodeState(nodeState, sender, receiver), messageStore, sender).size() > 0,
                    }
            )
        )

    /// Witness that a reachable state may contain messages in a payload.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Reachability Witnesses.
    val can_have_payload_messages =
        NODES.exists(
            sender => NODES.exists(
                receiver => 
                    and {
                        isPeerPair(sender, receiver),
                        hasPayloadMessages(payloadState, sender, receiver),
                    }
            )
        )

    /// Witness that a reachable state may contain an in-flight payload.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Reachability Witnesses.
    val can_have_in_flight_payload =
        NODES.exists(
            sender => NODES.exists(
                receiver => 
                    and {
                        isPeerPair(sender, receiver),
                        hasInFlightPayload(getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver)),
                    }
            )
        )

    /// Witness that a reachable state may contain pending acknowledgements.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Reachability Witnesses.
    val can_have_pending_acks =
        NODES.exists(
            sender => NODES.exists(
                receiver => 
                    and {
                        isPeerPair(sender, receiver),
                        hasPayloadAcks(payloadState, sender, receiver),
                    }
            )
        )

    /// Witness that a reachable state may contain a delivered payload.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Reachability Witnesses.
    val can_have_delivered_payload =
        NODES.exists(
            sender => NODES.exists(
                receiver => 
                    and {
                        isPeerPair(sender, receiver),
                        getPayloadExchangeStateOrIdle(payloadExchangeState, sender, receiver).phase == MessagesReceived,
                    }
            )
        )
}
