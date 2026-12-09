/// Configure the interactive protocol with two nodes and deterministic initial messages.
///
/// - @returns interactive_two_nodes the deterministic two-node batch protocol module
module interactive_two_nodes {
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
    import messages as fixtureMessages from "./../#global/messages/messages"
    // > Helper functions
    import getter_helpers.* from "./../#global/helper-functions/getters"
    import init_helpers(INIT_NODES = TWO_NODES).* from "./../#global/helper-functions/init"
    // > Constant values
    import empty_node_state.* from "./../#global/constant-values/empty_node_state"
    import empty_payload_exchange_state.* from "./../#global/constant-values/empty_payload_exchange_state"
    import two_nodes.* from "./../#global/constant-values/two_nodes"
    // import next_payload_id.* from "./../#global/state-variables/next_payload_id" // only for retransmission

    // ------------------------------------------------------------------------------------
    // CONSTANT VALUES
    // ------------------------------------------------------------------------------------

    /// Select the messages initially stored by Alice.
    ///
    /// - @returns Set[MessageId] Alice's deterministic initial message identifiers
    pure val ALICE_MESSAGE_IDS: Set[MessageId] = Set(
        fixtureMessages::message1.messageId,
        fixtureMessages::message2.messageId
    )

    /// Select the messages initially stored by Bob.
    ///
    /// - @returns Set[MessageId] Bob's deterministic initial message identifiers
    pure val BOB_MESSAGE_IDS: Set[MessageId] = Set(
        fixtureMessages::message3.messageId
    )

    /// Assign the configured initial messages to both protocol nodes.
    ///
    /// - @returns Node -> Set[MessageId] the deterministic message identifiers indexed by node
    pure val TWO_NODE_MESSAGE_IDS: Node -> Set[MessageId] = Map(
        ALICE -> ALICE_MESSAGE_IDS,
        BOB -> BOB_MESSAGE_IDS
    )
    /// Assign distinct messages to Alice and Bob so synchronisation is required.
    ///
    /// - @returns Node -> Set[MessageId] the fixed message identifiers for the synchronisation scenario
    pure val MESSAGES_TO_SYNC_IDS: Node -> Set[MessageId] = Map(
        ALICE -> Set(fixtureMessages::message1.messageId),
        BOB -> Set(fixtureMessages::message2.messageId)
    )

    /// Assign Alice's messages as a subset of Bob's so no synchronisation delta exists.
    ///
    /// - @returns Node -> Set[MessageId] the fixed message identifiers for the already-synchronised scenario
    pure val MESSAGES_ALREADY_SYNCED_IDS: Node -> Set[MessageId] = Map(
        ALICE -> Set(fixtureMessages::message1.messageId),
        BOB -> Set(fixtureMessages::message1.messageId, fixtureMessages::message2.messageId)
    )

    // ------------------------------------------------------------------------------------
    // PROTOCOL INSTANCE
    // ------------------------------------------------------------------------------------

    import interactive(
        NODES = TWO_NODES,
        RANDOM_MESSAGE_IDS = TWO_NODE_MESSAGE_IDS
    ).* from "interactive"

    // ------------------------------------------------------------------------------------
    // HELPER VERIFICATION ACTIONS
    // ------------------------------------------------------------------------------------

    /// Initialise two nodes with distinct nonempty message sets that require synchronisation.
    ///
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action initWithMessagesToSyncTwoNodes() = 
        initWithMessageIds(MESSAGES_TO_SYNC_IDS)

    /// Initialise two nodes such that Bob already contains Alice's selected messages.
    ///
    /// - @returns bool whether the action is enabled and its transition constraints hold
    action initWithoutMessagesToSyncTwoNodes() =
        initWithMessageIds(MESSAGES_ALREADY_SYNCED_IDS)

    // -------------------------------------------------------------------------------------

    // SAFETY PROPOSITIONS
    // -------------------------------------------------------------------------------------

    /// Assert that the model contains exactly Alice and Bob.
    ///
    /// - @returns bool whether the proposition holds
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:general-data-structure-safety".
    val two_nodes_only =
        NODES.size() == 2

    // ------------------------------------------------------------------------------------

    // TESTS
    // ------------------------------------------------------------------------------------

    /// Exercise offer selection and sending with pre-existing message and offer records.
    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-offer".
    run sendingOffersPreservesMessageRecordsTest = {
        val messageId = fixtureMessages::message1.messageId
        val existingOfferId = fixtureMessages::message2.messageId
        val newOfferId = fixtureMessages::message3.messageId
        val existingMessage = { messageId: messageId, recordType: MessageRecord }
        val existingOffer = { messageId: existingOfferId, recordType: OfferRecord }
        val initialRecords = initNodeState(None).setBy(ALICE, peers =>
            peers.setBy(BOB, _ => Map(messageId -> existingMessage, existingOfferId -> existingOffer))
        )

        all {
            nodeState' = initialRecords,
            payloadState' = initPayloadState,
            messageStore' = initMessageStore(TWO_NODE_MESSAGE_IDS.set(
                ALICE, Set(messageId, existingOfferId, newOfferId)
            )),
            payloadExchangeState' = initPayloadExchangeState,
        }
            .then(addOffers(ALICE, BOB))
            .expect(and {
                offer_ids_belong_to_sender,
                offer_ids_exclude_message_records,
                prepared_offers_include_existing_offer_records,
                getPayloadOffers(payloadState, ALICE, BOB) == Set(existingOfferId, newOfferId),
            })
            .then(sendOffersPayload(ALICE, BOB))
            .expect(and {
                sent_offer_ids_have_offer_records,
                getNodeState(nodeState, ALICE, BOB).get(messageId) == existingMessage,
            })
    }

    /// Check that a payload with multiple offers keep all its IDs through delivery.
    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-offer".
    run offerDeliveryPreservesOfferedIdsTest =
        init
            .then(addOffers(ALICE, BOB))
            .expect(getPayloadOffers(payloadState, ALICE, BOB) == ALICE_MESSAGE_IDS)
            .then(sendOffersPayload(ALICE, BOB))
            .expect(getPayloadOffers(payloadState, ALICE, BOB) == ALICE_MESSAGE_IDS)
            .then(receiveOffersPayload(ALICE, BOB))
            .expect(getPayloadOffers(payloadState, ALICE, BOB) == ALICE_MESSAGE_IDS)

    /// Prepare a request when Bob already stores one of Alice's two offers.
    action preparePartialRequest =
        initWithMessageIds(TWO_NODE_MESSAGE_IDS.set(BOB, Set(fixtureMessages::message1.messageId)))
            .then(addOffers(ALICE, BOB))
            .then(sendOffersPayload(ALICE, BOB))
            .then(receiveOffersPayload(ALICE, BOB))
            .then(determineRequests(ALICE, BOB))

    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-request".
    run sendingRequestsAddsOnlyRequestedRecordsTest =
        preparePartialRequest
            .expect(prepared_requests_match_missing_offers)
            .expect(getPayloadRequests(payloadState, BOB, ALICE) == Set(fixtureMessages::message2.messageId))
            .then({
                val before = getNodeState(nodeState, BOB, ALICE)
                val requestedIds = getPayloadRequests(payloadState, BOB, ALICE)
                val newIds = requestedIds.exclude(before.keys())
                sendRequestsPayload(ALICE, BOB)
                    .expect({
                        val after = getNodeState(nodeState, BOB, ALICE)
                        and {
                            after.keys() == before.keys().union(newIds),
                            before.keys().forall(id => after.get(id) == before.get(id)),
                            newIds.forall(id => after.get(id) == { messageId: id, recordType: RequestRecord }),
                        }
                    })
            })

    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-request".
    run unrequestedOfferRecordsSurviveSendingMessagesTest =
        preparePartialRequest
            .then({
                val unrequestedId = fixtureMessages::message1.messageId
                val requestedId = fixtureMessages::message2.messageId
                val unrequestedOffer = { messageId: unrequestedId, recordType: OfferRecord }
                sendRequestsPayload(ALICE, BOB)
                    .expect(getNodeState(nodeState, ALICE, BOB).get(unrequestedId) == unrequestedOffer)
                    .then(receiveRequestsPayload(ALICE, BOB))
                    .then(addMessages(ALICE, BOB))
                    .then(sendMessagesPayload(ALICE, BOB))
                    .expect({
                        val records = getNodeState(nodeState, ALICE, BOB)
                        and {
                            records.get(unrequestedId) == unrequestedOffer,
                            records.get(requestedId) == { messageId: requestedId, recordType: MessageRecord },
                        }
                    })
            })

    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-request".
    run requestDeliveryPreservesRequestedIdsTest =
        preparePartialRequest
            .then({
                val requestedIds = getPayloadRequests(payloadState, BOB, ALICE)
                sendRequestsPayload(ALICE, BOB)
                    .expect(getPayloadRequests(payloadState, BOB, ALICE) == requestedIds)
                    .then(receiveRequestsPayload(ALICE, BOB))
                    .expect(getPayloadRequests(payloadState, BOB, ALICE) == requestedIds)
            })
            .then(addMessages(ALICE, BOB))
            .expect(prepared_messages_cover_requests)

    /// Follow the offer and request actions in the report's example runs.
    action deliverExampleRequest =
        addOffers(ALICE, BOB)
            .then(sendOffersPayload(ALICE, BOB))
            .then(receiveOffersPayload(ALICE, BOB))
            .then(determineRequests(ALICE, BOB))
            .then(sendRequestsPayload(ALICE, BOB))
            .then(receiveRequestsPayload(ALICE, BOB))

    /// Deliver Alice's prepared message payload and complete its acknowledgement.
    action deliverExampleMessages =
        sendMessagesPayload(ALICE, BOB)
            .then(receiveMessagesPayload(ALICE, BOB))
            .then(storeReceivedMessages(ALICE, BOB))
            .then(determineAck(ALICE, BOB))
            .then(sendAckPayload(ALICE, BOB))
            .then(receiveAckPayload(ALICE, BOB))

    /// Check exact stores and the final idle state of the Alice-to-Bob session.
    def exampleEndsWithStores(aliceIds: Set[MessageId], bobIds: Set[MessageId]): bool =
        and {
            getMessagesMessageStore(messageStore, ALICE) == fixtureMessages::getMessages(aliceIds),
            getMessagesMessageStore(messageStore, BOB) == fixtureMessages::getMessages(bobIds),
            getPayloadExchangeStateOrIdle(payloadExchangeState, ALICE, BOB).phase == Idle,
        }

    /// CHECK: Explained in SRQ3, Version 1 Scenario Tests / Interactive, example 1.
    run scenario1AliceHasMoreDisjointMessagesTest = {
        val aliceIds = ALICE_MESSAGE_IDS
        val bobIds = BOB_MESSAGE_IDS
        initWithMessageIds(Map(ALICE -> aliceIds, BOB -> bobIds))
            .then(deliverExampleRequest)
            .expect(getPayloadRequests(payloadState, BOB, ALICE) == aliceIds)
            .then(addMessages(ALICE, BOB))
            .expect(getPayloadMessages(payloadState, ALICE, BOB) == fixtureMessages::getMessages(aliceIds))
            .then(deliverExampleMessages)
            .expect(getMessageRecordIds(nodeState, ALICE, BOB) == Set())
            .expect(getPayload(payloadState, ALICE, BOB) == None and getPayload(payloadState, BOB, ALICE) == None)
            .then(idle(ALICE, BOB))
            .expect(exampleEndsWithStores(aliceIds, bobIds.union(aliceIds)))
    }

    /// CHECK: Explained in SRQ3, Version 1 Scenario Tests / Interactive, example 2.
    run scenario2BobHasMoreDisjointMessagesTest = {
        val aliceIds = Set(fixtureMessages::message1.messageId)
        val bobIds = Set(fixtureMessages::message2.messageId, fixtureMessages::message3.messageId)
        initWithMessageIds(Map(ALICE -> aliceIds, BOB -> bobIds))
            .then(deliverExampleRequest)
            .expect(getPayloadRequests(payloadState, BOB, ALICE) == aliceIds)
            .then(addMessages(ALICE, BOB))
            .expect(getPayloadMessages(payloadState, ALICE, BOB) == fixtureMessages::getMessages(aliceIds))
            .then(deliverExampleMessages)
            .expect(getMessageRecordIds(nodeState, ALICE, BOB) == Set())
            .expect(getPayload(payloadState, ALICE, BOB) == None and getPayload(payloadState, BOB, ALICE) == None)
            .then(idle(ALICE, BOB))
            .expect(exampleEndsWithStores(aliceIds, bobIds.union(aliceIds)))
    }

    /// CHECK: Explained in SRQ3, Version 1 Scenario Tests / Interactive, example 3.
    run scenario3IdenticalMessageStoresTest = {
        val aliceIds = Set(fixtureMessages::message1.messageId)
        val bobIds = Set(fixtureMessages::message1.messageId)
        initWithMessageIds(Map(ALICE -> aliceIds, BOB -> bobIds))
            .then(deliverExampleRequest)
            .expect(getPayloadRequests(payloadState, BOB, ALICE) == Set())
            .expect(not(canAddMessages(ALICE, BOB)))
            .expect(getPayloadMessages(payloadState, ALICE, BOB) == Set())
            .then(idle(ALICE, BOB))
            .expect(exampleEndsWithStores(aliceIds, bobIds))
            .expect(getOfferRecordIds(nodeState, ALICE, BOB) == aliceIds)
    }

    /// CHECK: Explained in SRQ3, Version 1 Scenario Tests / Interactive, example 4.
    run scenario4BobsStoreContainsAlicesStoreTest = {
        val aliceIds = Set(fixtureMessages::message1.messageId)
        val bobIds = Set(fixtureMessages::message1.messageId, fixtureMessages::message2.messageId)
        initWithMessageIds(Map(ALICE -> aliceIds, BOB -> bobIds))
            .then(deliverExampleRequest)
            .expect(getPayloadRequests(payloadState, BOB, ALICE) == Set())
            .expect(not(canAddMessages(ALICE, BOB)))
            .expect(getPayloadMessages(payloadState, ALICE, BOB) == Set())
            .then(idle(ALICE, BOB))
            .expect(exampleEndsWithStores(aliceIds, bobIds))
            .expect(getOfferRecordIds(nodeState, ALICE, BOB) == aliceIds)
    }

    /// Test that a complete exchange synchronises Alice's messages to Bob.
    ///
    /// - @returns bool whether the test passes
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Scenario Tests / Interactive.
    run messageStoreSyncTest =
        initWithMessagesToSyncTwoNodes
            .then(addOffers(ALICE, BOB))
            .then(sendOffersPayload(ALICE, BOB))
            .then(receiveOffersPayload(ALICE, BOB))
            .then(determineRequests(ALICE, BOB))
            .expect(getPayload(payloadState, ALICE, BOB) != None and getPayload(payloadState, BOB, ALICE) != None)
            .expect(not(canAddOffers(BOB, ALICE)))
            .then(sendRequestsPayload(ALICE, BOB))
            .expect(getPayload(payloadState, ALICE, BOB) == None and getPayload(payloadState, BOB, ALICE) != None)
            .then(receiveRequestsPayload(ALICE, BOB))
            .then(addMessages(ALICE, BOB))
            .expect(getPayload(payloadState, ALICE, BOB) != None and getPayload(payloadState, BOB, ALICE) != None)
            .expect(not(canAddOffers(BOB, ALICE)))
            .then(sendMessagesPayload(ALICE, BOB))
            .expect(getPayload(payloadState, ALICE, BOB) != None and getPayload(payloadState, BOB, ALICE) == None)
            .then(receiveMessagesPayload(ALICE, BOB))
            .then(storeReceivedMessages(ALICE, BOB))
            .then(determineAck(ALICE, BOB))
            .expect(determined_ack_covers_payload)
            .expect(getPayload(payloadState, ALICE, BOB) != None and getPayload(payloadState, BOB, ALICE) != None)
            .expect(not(canAddOffers(BOB, ALICE)))
            .then(sendAckPayload(ALICE, BOB))
            .expect(determined_ack_covers_payload)
            .expect(getPayload(payloadState, ALICE, BOB) == None and getPayload(payloadState, BOB, ALICE) != None)
            .then(receiveAckPayload(ALICE, BOB))
            .expect(determined_ack_covers_payload)
            .expect(not(canAddOffers(BOB, ALICE)))
            .then(idle(ALICE, BOB))
            .expect(canAddOffers(BOB, ALICE))
            .expect(
                // After complete bidirectional message exchange, both nodes should have messages
                // This verifies that the protocol correctly syncs messages when nodes start with different sets
                and {
                    getMessagesMessageStore(messageStore, ALICE).size() > 0,
                    getMessagesMessageStore(messageStore, BOB).size() > 0,
                    getMessagesMessageStore(messageStore, ALICE).forall(m => m.in(getMessagesMessageStore(messageStore, BOB))),
                }
            )

    /// Test that an already-synchronised receiver requests no offered messages.
    ///
    /// - @returns bool whether the test passes
    ///
    /// CHECK: Explained in SRQ3, table "tab:v1:interactive-model-behaviour-safety-request".
    run addMessagesDoesNotFailWhenNoSyncDeltaTest =
        initWithoutMessagesToSyncTwoNodes
            .then(addOffers(ALICE, BOB))
            .then(sendOffersPayload(ALICE, BOB))
            .then(receiveOffersPayload(ALICE, BOB))
            .then(determineRequests(ALICE, BOB))
            .expect(getPayloadRequests(payloadState, BOB, ALICE) == Set())
            .then(sendRequestsPayload(ALICE, BOB))
            .expect(getPayloadRequests(payloadState, BOB, ALICE) == Set())
            .then(receiveRequestsPayload(ALICE, BOB))
            .expect(getPayloadRequests(payloadState, BOB, ALICE) == Set())
            .expect(empty_requests_do_not_start_message_transfer)
            .expect(not(canAddMessages(ALICE, BOB)))
            .then(idle(ALICE, BOB))
            .expect(getPayloadExchangeStateOrIdle(payloadExchangeState, ALICE, BOB).phase == Idle)

    /// Test that adding messages produces pending messages and a nonempty payload.
    ///
    /// - @returns bool whether the test passes
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Scenario Tests / Interactive.
    run payloadMessagesWitnessTest =
        initWithMessagesToSyncTwoNodes
            .then(addOffers(ALICE, BOB))
            .then(sendOffersPayload(ALICE, BOB))
            .then(receiveOffersPayload(ALICE, BOB))
            .then(determineRequests(ALICE, BOB))
            .then(sendRequestsPayload(ALICE, BOB))
            .then(receiveRequestsPayload(ALICE, BOB))
            .then(addMessages(ALICE, BOB))
            .expect(
                and {
                    can_have_pending_messages,
                    can_have_payload_messages,
                }
            )

    /// Test that sending a message payload produces an in-flight payload.
    ///
    /// - @returns bool whether the test passes
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Scenario Tests / Interactive.
    run inFlightPayloadWitnessTest =
        initWithMessagesToSyncTwoNodes
            .then(addOffers(ALICE, BOB))
            .then(sendOffersPayload(ALICE, BOB))
            .then(receiveOffersPayload(ALICE, BOB))
            .then(determineRequests(ALICE, BOB))
            .then(sendRequestsPayload(ALICE, BOB))
            .then(receiveRequestsPayload(ALICE, BOB))
            .then(addMessages(ALICE, BOB))
            .then(sendMessagesPayload(ALICE, BOB))
            .expect(can_have_in_flight_payload)

    /// Test that acknowledgement determination produces pending acknowledgements.
    ///
    /// - @returns bool whether the test passes
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Scenario Tests / Interactive.
    run pendingAckWitnessTest =
        initWithMessagesToSyncTwoNodes
            .then(addOffers(ALICE, BOB))
            .then(sendOffersPayload(ALICE, BOB))
            .then(receiveOffersPayload(ALICE, BOB))
            .then(determineRequests(ALICE, BOB))
            .then(sendRequestsPayload(ALICE, BOB))
            .then(receiveRequestsPayload(ALICE, BOB))
            .then(addMessages(ALICE, BOB))
            .then(sendMessagesPayload(ALICE, BOB))
            .then(receiveMessagesPayload(ALICE, BOB))
            .then(determineAck(ALICE, BOB))
            .expect(
                and {
                    can_have_pending_acks,
                    can_have_delivered_payload,
                }
            )

    /// Test that storing received messages preserves every message already stored.
    ///
    /// - @returns bool whether the test passes
    ///
    /// CHECK: SRQ3 explanation missing. Suggested section is Scenario Tests / Interactive.
    run storeReceivedMessagesPreservesExistingMessagesTest =
        initWithMessagesToSyncTwoNodes
            .then(addOffers(ALICE, BOB))
            .then(sendOffersPayload(ALICE, BOB))
            .then(receiveOffersPayload(ALICE, BOB))
            .then(determineRequests(ALICE, BOB))
            .then(sendRequestsPayload(ALICE, BOB))
            .then(receiveRequestsPayload(ALICE, BOB))
            .then(addMessages(ALICE, BOB))
            .then(sendMessagesPayload(ALICE, BOB))
            .then(receiveMessagesPayload(ALICE, BOB))
            .then(
                {
                    val oldBobStore = getMessagesMessageStore(messageStore, BOB)
                    storeReceivedMessages(ALICE, BOB)
                        .expect(
                            oldBobStore.forall(
                                m => m.in(getMessagesMessageStore(messageStore, BOB))
                            )
                        )
                }
            )
}
