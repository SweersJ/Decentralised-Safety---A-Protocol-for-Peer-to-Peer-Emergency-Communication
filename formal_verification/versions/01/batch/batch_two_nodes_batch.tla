--------------------------------- MODULE batch_two_nodes_batch ---------------------------------

EXTENDS Integers, Sequences, FiniteSets, TLC, Apalache, Variants

VARIABLE
  (*
    @type: (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
  *)
  messageStore

VARIABLE
  (*
    @type: (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
  *)
  nodeState

VARIABLE
  (*
    @type: (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
  *)
  payloadState

VARIABLE
  (*
    @type: (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
  *)
  payloadExchangeState

CONSTANT
  (*
    @type: Set(Str);
  *)
  NODES

CONSTANT
  (*
    @type: (Str -> Set(Str));
  *)
  RANDOM_MESSAGE_IDS

(*
  @type: ((Str, Str) => Bool);
*)
isPeerPair(sender_3200, receiver_3200) == sender_3200 /= receiver_3200

(*
  @type: (((Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), Str) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
getMessagesMessageStore(currentMessageStore_1091, node_1091) ==
  currentMessageStore_1091[node_1091]

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), Str, Str) => None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }));
*)
getPayloadExchangeState(currentPayloadExchangeState_1566, sender_1566, receiver_1566) ==
  currentPayloadExchangeState_1566[sender_1566][receiver_1566]

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
Idle == Variant("Idle", [tag |-> "UNIT"])

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
*)
getPayload(currentPayloadState_1420, currentNode_1420, toNode_1420) ==
  currentPayloadState_1420[currentNode_1420][toNode_1420]

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
MessagesAdded == Variant("MessagesAdded", [tag |-> "UNIT"])

(*
  @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }), AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str })) => Set(Str));
*)
getRecordMessageIdsByType(currentNodeState_1159, recordType_1159) ==
  {
    id_1157 \in DOMAIN currentNodeState_1159:
      currentNodeState_1159[id_1157]["recordType"] = recordType_1159
  }

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), Str, Str) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
*)
getNodeState(currentNodeState_1109, sender_1109, receiver_1109) ==
  currentNodeState_1109[sender_1109][receiver_1109]

(*
  @type: (() => AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }));
*)
MessageRecord == Variant("MessageRecord", [tag |-> "UNIT"])

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
MessagesSent == Variant("MessagesSent", [tag |-> "UNIT"])

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
AckSent == Variant("AckSent", [tag |-> "UNIT"])

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })))) => Bool);
*)
nodeState_record_keys_match_message_ids_predicate(currentNodeState_4672) ==
  \A sender_4670 \in DOMAIN currentNodeState_4672:
    LET (*
      @type: (() => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
    *)
    stateByReceiver == currentNodeState_4672[sender_4670]
    IN
    \A receiver_4667 \in DOMAIN stateByReceiver:
      LET (*
        @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
      *)
      records == (stateByReceiver)[receiver_4667]
      IN
      \A messageId_4664 \in DOMAIN records:
        (records)[messageId_4664]["messageId"] = messageId_4664

(*
  @type: ((Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })) => Set(Str));
*)
getSetMessageIds(messages_1045) ==
  { message_1043["messageId"]: message_1043 \in messages_1045 }

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
message1 ==
  [messageId |->
      "741a51061e3b8351670ec7af7b1040710cb8adb4e34ef9528c1bc1f311cc9f75",
    groupId |-> "group-alpha",
    timestamp |-> 1751966400,
    body |-> "Need insulin at shelter A"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
message2 ==
  [messageId |->
      "12ab508965277ba7190d0833e0659ceae8a051cdedf21478cfa8eb785481e98c",
    groupId |-> "group-alpha",
    timestamp |-> 1751966400,
    body |-> "Offer: 2L water near station"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
message3 ==
  [messageId |->
      "4183701dda5d89fde3f72fea64dae70a78000b56e6f1c31c45cea54dd93208f1",
    groupId |-> "group-bravo",
    timestamp |-> 1751966400,
    body |-> "Request: flashlight batteries"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
message4 ==
  [messageId |->
      "f576172d148bd27bc56a66d62d5d6222914be28552da8ceba08727c25524ee9e",
    groupId |-> "group-charlie",
    timestamp |-> 1751966400,
    body |-> "Road blocked at bridge"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
message5 ==
  [messageId |->
      "2700c2ae2062a6b61de69659da7cb274c61237d2bca13ab2c9d732835ba71541",
    groupId |-> "group-charlie",
    timestamp |-> 1751966400,
    body |-> "Medic available at checkpoint"]

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
MessagesReceived == Variant("MessagesReceived", [tag |-> "UNIT"])

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
AckReceived == Variant("AckReceived", [tag |-> "UNIT"])

(*
  @type: (((a -> b), a) => Bool);
*)
has(m_402, key_402) == key_402 \in DOMAIN m_402

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
EMPTY_MESSAGE ==
  [messageId |-> "", groupId |-> "", timestamp |-> 0, body |-> ""]

(*
  @type: ((f) => None({ tag: Str }) | Some(f));
*)
Some(__SomeParam_304) == Variant("Some", __SomeParam_304)

(*
  @type: ((Set(Str), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }))) => Bool);
*)
each_node_has_exactly_one_message_store_predicate(nodes_4628, currentMessageStore_4628) ==
  DOMAIN currentMessageStore_4628 = nodes_4628

(*
  @type: ((Set(Str), (Str -> (Str -> h))) => Bool);
*)
exactly_one_state_entry_per_node_pair(nodes_4610, currentState_4610) ==
  LET (*@type: (() => Set(Str)); *) senders == DOMAIN currentState_4610 IN
  senders = nodes_4610
    /\ (\A sender_4606 \in senders:
      DOMAIN (currentState_4610[sender_4606]) = nodes_4610)

(*
  @type: (() => None({ tag: Str }) | Some(i));
*)
None == Variant("None", [tag |-> "UNIT"])

(*
  @type: ((Set(Str), (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })))) => Bool);
*)
self_nodeState_is_always_empty_predicate(nodes_4979, currentNodeState_4979) ==
  \A n_4977 \in nodes_4979:
    LET (*
      @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
    *)
    selfState == currentNodeState_4979[n_4977][n_4977]
    IN
    Cardinality((DOMAIN selfState)) = 0

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
batch_init_helpers_message1 ==
  [messageId |->
      "741a51061e3b8351670ec7af7b1040710cb8adb4e34ef9528c1bc1f311cc9f75",
    groupId |-> "group-alpha",
    timestamp |-> 1751966400,
    body |-> "Need insulin at shelter A"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
batch_init_helpers_message2 ==
  [messageId |->
      "12ab508965277ba7190d0833e0659ceae8a051cdedf21478cfa8eb785481e98c",
    groupId |-> "group-alpha",
    timestamp |-> 1751966400,
    body |-> "Offer: 2L water near station"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
batch_init_helpers_message3 ==
  [messageId |->
      "4183701dda5d89fde3f72fea64dae70a78000b56e6f1c31c45cea54dd93208f1",
    groupId |-> "group-bravo",
    timestamp |-> 1751966400,
    body |-> "Request: flashlight batteries"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
batch_init_helpers_message4 ==
  [messageId |->
      "f576172d148bd27bc56a66d62d5d6222914be28552da8ceba08727c25524ee9e",
    groupId |-> "group-charlie",
    timestamp |-> 1751966400,
    body |-> "Road blocked at bridge"]

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
batch_init_helpers_message5 ==
  [messageId |->
      "2700c2ae2062a6b61de69659da7cb274c61237d2bca13ab2c9d732835ba71541",
    groupId |-> "group-charlie",
    timestamp |-> 1751966400,
    body |-> "Medic available at checkpoint"]

(*
  @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
*)
batch_init_helpers_EMPTY_NODE_STATE == SetAsFun({})

(*
  @type: (() => None({ tag: Str }) | Some(j));
*)
batch_init_helpers_None == Variant("None", [tag |-> "UNIT"])

(*
  @type: (((k -> e), k) => Bool);
*)
batch_init_helpers_has(batch_init_helpers_m_402, batch_init_helpers_key_402) ==
  batch_init_helpers_key_402 \in DOMAIN batch_init_helpers_m_402

(*
  @type: (() => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
batch_init_helpers_EMPTY_MESSAGE ==
  [messageId |-> "", groupId |-> "", timestamp |-> 0, body |-> ""]

(*
  @type: ((n) => None({ tag: Str }) | Some(n));
*)
batch_init_helpers_Some(batch_init_helpers___SomeParam_304) ==
  Variant("Some", batch_init_helpers___SomeParam_304)

(*
  @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
*)
batch_init_helpers_Idle == Variant("Idle", [tag |-> "UNIT"])

(*
  @type: (((q -> r), Set(q)) => (q -> r));
*)
mapRemoveAll(m_464, ks_464) ==
  [ k_462 \in DOMAIN m_464 \ ks_464 |-> m_464[k_462] ]

(*
  @type: ((Bool, Bool, Bool) => Bool);
*)
payload_message_invariant_predicate(payloadMessagesArePendingOrKnown_4139, payloadMessagesBelongToSender_4139,
pendingMessagesBelongToSender_4139) ==
  payloadMessagesArePendingOrKnown_4139
    /\ payloadMessagesBelongToSender_4139
    /\ pendingMessagesBelongToSender_4139

(*
  @type: (((Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), Str) => Bool);
*)
hasMessagesInMessageStore(currentMessageStore_3344, node_3344) ==
  Cardinality((getMessagesMessageStore(currentMessageStore_3344, node_3344)))
    > 0

(*
  @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
*)
EMPTY_PAYLOAD_EXCHANGE_STATE ==
  [phase |-> Idle, messagesStored |-> FALSE, ackDetermined |-> FALSE]

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
getPayloadMessages(currentPayloadState_1451, fromNode_1451, toNode_1451) ==
  CASE VariantTag((getPayload(currentPayloadState_1451, fromNode_1451, toNode_1451)))
      = "Some"
      -> LET (*
        @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
      *)
      __QUINT_LAMBDA2(payload_1446) == payload_1446["messages"]
      IN
      __QUINT_LAMBDA2(VariantGetUnsafe("Some", (getPayload(currentPayloadState_1451,
      fromNode_1451, toNode_1451))))
    [] VariantTag((getPayload(currentPayloadState_1451, fromNode_1451, toNode_1451)))
      = "None"
      -> LET (*
        @type: (({ tag: Str }) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
      *)
      __QUINT_LAMBDA3(id__1449) == {}
      IN
      __QUINT_LAMBDA3(VariantGetUnsafe("None", (getPayload(currentPayloadState_1451,
      fromNode_1451, toNode_1451))))

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), Str, Str, AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str })) => Set(Str));
*)
getPeerRecordIdsByType(currentNodeState_1181, sender_1181, receiver_1181, recordType_1181) ==
  getRecordMessageIdsByType((getNodeState(currentNodeState_1181, sender_1181, receiver_1181)),
  recordType_1181)

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Set(Str));
*)
getPayloadAcks(currentPayloadState_1482, sender_1482, receiver_1482) ==
  CASE VariantTag((getPayload(currentPayloadState_1482, sender_1482, receiver_1482)))
      = "Some"
      -> LET (*
        @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Set(Str));
      *)
      __QUINT_LAMBDA4(payload_1477) == payload_1477["acks"]
      IN
      __QUINT_LAMBDA4(VariantGetUnsafe("Some", (getPayload(currentPayloadState_1482,
      sender_1482, receiver_1482))))
    [] VariantTag((getPayload(currentPayloadState_1482, sender_1482, receiver_1482)))
      = "None"
      -> LET (*
        @type: (({ tag: Str }) => Set(Str));
      *)
      __QUINT_LAMBDA5(id__1480) == {}
      IN
      __QUINT_LAMBDA5(VariantGetUnsafe("None", (getPayload(currentPayloadState_1482,
      sender_1482, receiver_1482))))

(*
  @type: (() => Bool);
*)
nodeState_record_keys_match_message_ids ==
  nodeState_record_keys_match_message_ids_predicate(nodeState)

(*
  @type: ((Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })) => Bool);
*)
has_unique_message_ids(entries_4818) ==
  Cardinality((getSetMessageIds(entries_4818))) = Cardinality(entries_4818)

(*
  @type: (() => (Str -> { body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
MESSAGES ==
  SetAsFun({ <<(message1)["messageId"], (message1)>>,
    <<(message2)["messageId"], (message2)>>,
    <<(message3)["messageId"], (message3)>>,
    <<(message4)["messageId"], (message4)>>,
    <<(message5)["messageId"], (message5)>> })

(*
  @type: (((c -> d), c, d) => d);
*)
getOrElse(m_421, key_421, default_421) ==
  IF has(m_421, key_421) THEN m_421[key_421] ELSE default_421

(*
  @type: (() => Bool);
*)
each_node_has_exactly_one_message_store ==
  each_node_has_exactly_one_message_store_predicate(NODES, messageStore)

(*
  @type: (() => Bool);
*)
nodeState_has_exactly_one_entry_per_node_pair ==
  exactly_one_state_entry_per_node_pair(NODES, nodeState)

(*
  @type: (() => Bool);
*)
payloadState_has_exactly_one_entry_per_node_pair ==
  exactly_one_state_entry_per_node_pair(NODES, payloadState)

(*
  @type: (() => Bool);
*)
payloadExchangeState_has_exactly_one_entry_per_node_pair ==
  exactly_one_state_entry_per_node_pair(NODES, payloadExchangeState)

(*
  @type: (() => Bool);
*)
self_nodeState_is_always_empty ==
  self_nodeState_is_always_empty_predicate(NODES, nodeState)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })))) => Bool);
*)
self_payloadState_is_always_empty_predicate(nodes_5165, currentPayloadState_5165) ==
  \A n_5163 \in nodes_5165: currentPayloadState_5165[n_5163][n_5163] = None

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
self_payloadExchangeState_is_always_empty_predicate(nodes_5239, currentPayloadExchangeState_5239) ==
  \A n_5237 \in nodes_5239:
    currentPayloadExchangeState_5239[n_5237][n_5237] = None

(*
  @type: ((None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })) => Set(Str));
*)
payloadMessageIds(payload_3707) ==
  CASE VariantTag(payload_3707) = "Some"
      -> LET (*
        @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Set(Str));
      *)
      __QUINT_LAMBDA28(value_3702) == getSetMessageIds(value_3702["messages"])
      IN
      __QUINT_LAMBDA28(VariantGetUnsafe("Some", payload_3707))
    [] VariantTag(payload_3707) = "None"
      -> LET (*
        @type: (({ tag: Str }) => Set(Str));
      *)
      __QUINT_LAMBDA29(id__3705) == {}
      IN
      __QUINT_LAMBDA29(VariantGetUnsafe("None", payload_3707))

(*
  @type: (() => Bool);
*)
messageStores_are_monotonic ==
  [](\A n_2691 \in NODES: messageStore[n_2691] \subseteq messageStore[n_2691]')

(*
  @type: (() => (Str -> { body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
batch_init_helpers_MESSAGES ==
  SetAsFun({ <<
      (batch_init_helpers_message1)["messageId"], (batch_init_helpers_message1)
    >>,
    <<
      (batch_init_helpers_message2)["messageId"], (batch_init_helpers_message2)
    >>,
    <<
      (batch_init_helpers_message3)["messageId"], (batch_init_helpers_message3)
    >>,
    <<
      (batch_init_helpers_message4)["messageId"], (batch_init_helpers_message4)
    >>,
    <<
      (batch_init_helpers_message5)["messageId"], (batch_init_helpers_message5)
    >> })

(*
  @type: (({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }) => Bool);
*)
hasInFlightMessagesPayload(state_3717) == state_3717["phase"] = MessagesSent

(*
  @type: (() => Set(Str));
*)
batch_init_helpers_INIT_NODES == NODES

(*
  @type: (((l -> g), l, g) => g);
*)
batch_init_helpers_getOrElse(batch_init_helpers_m_421, batch_init_helpers_key_421,
batch_init_helpers_default_421) ==
  IF batch_init_helpers_has(batch_init_helpers_m_421, batch_init_helpers_key_421)
  THEN batch_init_helpers_m_421[batch_init_helpers_key_421]
  ELSE batch_init_helpers_default_421

(*
  @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
*)
batch_init_helpers_EMPTY_PAYLOAD_EXCHANGE_STATE ==
  [phase |-> batch_init_helpers_Idle,
    messagesStored |-> FALSE,
    ackDetermined |-> FALSE]

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), Str, Str, AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }), Bool, Bool) => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
*)
setPayloadExchangeState(currentPayloadExchangeState_3607, sender_3607, receiver_3607,
newPayloadExchangePhase_3607, newMessagesStored_3607, newAckDetermined_3607) ==
  LET (*
    @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
  *)
  __quint_var10 == currentPayloadExchangeState_3607
  IN
  [
    (__quint_var10) EXCEPT
      ![sender_3607] =
        LET (*
          @type: (((Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))) => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
        *)
        __QUINT_LAMBDA35(senderPayloadExchangeStates_3605) ==
          LET (*
            @type: (() => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
          *)
          __quint_var9 == senderPayloadExchangeStates_3605
          IN
          [
            (__quint_var9) EXCEPT
              ![receiver_3607] =
                LET (*
                  @type: ((None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })) => None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }));
                *)
                __QUINT_LAMBDA34(id__3603) ==
                  Some([phase |-> newPayloadExchangePhase_3607,
                    messagesStored |-> newMessagesStored_3607,
                    ackDetermined |-> newAckDetermined_3607])
                IN
                __QUINT_LAMBDA34((__quint_var9)[receiver_3607])
          ]
        IN
        __QUINT_LAMBDA35((__quint_var10)[sender_3607])
  ]

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))));
*)
setPayloadToNone(currentPayloadState_3639, fromNode_3639, toNode_3639) ==
  LET (*
    @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))));
  *)
  __quint_var19 == currentPayloadState_3639
  IN
  [
    (__quint_var19) EXCEPT
      ![fromNode_3639] =
        LET (*
          @type: (((Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))) => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
        *)
        __QUINT_LAMBDA46(fromNodePayloads_3637) ==
          LET (*
            @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
          *)
          __quint_var18 == fromNodePayloads_3637
          IN
          [
            (__quint_var18) EXCEPT
              ![toNode_3639] =
                LET (*
                  @type: ((None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                *)
                __QUINT_LAMBDA45(toNodePayload_3635) == None
                IN
                __QUINT_LAMBDA45((__quint_var18)[toNode_3639])
          ]
        IN
        __QUINT_LAMBDA46((__quint_var19)[fromNode_3639])
  ]

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), Str, Str) => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
*)
getPayloadExchangeStateOrIdle(currentPayloadExchangeState_1594, sender_1594, receiver_1594) ==
  CASE VariantTag((getPayloadExchangeState(currentPayloadExchangeState_1594, sender_1594,
    receiver_1594)))
      = "Some"
      -> LET (*
        @type: (({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }) => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      __QUINT_LAMBDA0(state_1589) == state_1589
      IN
      __QUINT_LAMBDA0(VariantGetUnsafe("Some", (getPayloadExchangeState(currentPayloadExchangeState_1594,
      sender_1594, receiver_1594))))
    [] VariantTag((getPayloadExchangeState(currentPayloadExchangeState_1594, sender_1594,
    receiver_1594)))
      = "None"
      -> LET (*
        @type: (({ tag: Str }) => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      __QUINT_LAMBDA1(id__1592) == EMPTY_PAYLOAD_EXCHANGE_STATE
      IN
      __QUINT_LAMBDA1(VariantGetUnsafe("None", (getPayloadExchangeState(currentPayloadExchangeState_1594,
      sender_1594, receiver_1594))))

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Bool);
*)
hasPayloadMessages(currentPayloadState_3222, sender_3222, receiver_3222) ==
  Cardinality((getPayloadMessages(currentPayloadState_3222, sender_3222, receiver_3222)))
    > 0

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), Str, Str) => Bool);
*)
hasPayloadMessagesInMessageStore(currentPayloadState_3401, currentMessageStore_3401,
sender_3401, receiver_3401) ==
  getPayloadMessages(currentPayloadState_3401, sender_3401, receiver_3401)
    \subseteq getMessagesMessageStore(currentMessageStore_3401, sender_3401)

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), Str, Str) => Set(Str));
*)
getMessageRecordIds(currentNodeState_1200, sender_1200, receiver_1200) ==
  getPeerRecordIdsByType(currentNodeState_1200, sender_1200, receiver_1200, (MessageRecord))

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), Str, Str) => Bool);
*)
hasPayloadAcks(currentPayloadState_3328, fromNode_3328, toNode_3328) ==
  Cardinality((getPayloadAcks(currentPayloadState_3328, fromNode_3328, toNode_3328)))
    > 0

(*
  @type: (((Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }))) => Bool);
*)
message_stores_have_unique_message_ids_predicate(currentMessageStore_4835) ==
  \A node_4833 \in DOMAIN currentMessageStore_4835:
    has_unique_message_ids(currentMessageStore_4835[node_4833])

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })))) => Bool);
*)
payloads_have_unique_message_ids_predicate(currentPayloadState_4876) ==
  \A sender_4874 \in DOMAIN currentPayloadState_4876:
    LET (*
      @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
    *)
    payloadsByReceiver == currentPayloadState_4876[sender_4874]
    IN
    \A receiver_4871 \in DOMAIN payloadsByReceiver:
      CASE VariantTag((payloadsByReceiver)[receiver_4871]) = "None"
          -> LET (*
            @type: (({ tag: Str }) => Bool);
          *)
          __QUINT_LAMBDA6(id__4866) == TRUE
          IN
          __QUINT_LAMBDA6(VariantGetUnsafe("None", (payloadsByReceiver)[
            receiver_4871
          ]))
        [] VariantTag((payloadsByReceiver)[receiver_4871]) = "Some"
          -> LET (*
            @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Bool);
          *)
          __QUINT_LAMBDA7(payload_4869) ==
            has_unique_message_ids(payload_4869["messages"])
          IN
          __QUINT_LAMBDA7(VariantGetUnsafe("Some", (payloadsByReceiver)[
            receiver_4871
          ]))

(*
  @type: (((Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })))) => Bool);
*)
message_ids_identify_consistent_messages_predicate(currentMessageStore_4947, currentPayloadState_4947) ==
  LET (*
    @type: (() => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
  *)
  storedMessages ==
    LET (*
      @type: ((Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), Str) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
    *)
    __QUINT_LAMBDA8(entries_4902, node_4902) ==
      entries_4902 \union currentMessageStore_4947[node_4902]
    IN
    ApaFoldSet(__QUINT_LAMBDA8, {}, (DOMAIN currentMessageStore_4947))
  IN
  LET (*
    @type: (() => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
  *)
  payloadMessages ==
    LET (*
      @type: ((Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), Str) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
    *)
    __QUINT_LAMBDA12(entries_4938, sender_4938) ==
      LET (*
        @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
      *)
      payloadsByReceiver == currentPayloadState_4947[sender_4938]
      IN
      LET (*
        @type: ((Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), Str) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
      *)
      __QUINT_LAMBDA11(messages_4935, receiver_4935) ==
        CASE VariantTag((payloadsByReceiver)[receiver_4935]) = "None"
            -> LET (*
              @type: (({ tag: Str }) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
            *)
            __QUINT_LAMBDA9(id__4930) == messages_4935
            IN
            __QUINT_LAMBDA9(VariantGetUnsafe("None", (payloadsByReceiver)[
              receiver_4935
            ]))
          [] VariantTag((payloadsByReceiver)[receiver_4935]) = "Some"
            -> LET (*
              @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
            *)
            __QUINT_LAMBDA10(payload_4933) ==
              messages_4935 \union payload_4933["messages"]
            IN
            __QUINT_LAMBDA10(VariantGetUnsafe("Some", (payloadsByReceiver)[
              receiver_4935
            ]))
      IN
      ApaFoldSet(__QUINT_LAMBDA11, entries_4938, (DOMAIN payloadsByReceiver))
    IN
    ApaFoldSet(__QUINT_LAMBDA12, {}, (DOMAIN currentPayloadState_4947))
  IN
  has_unique_message_ids((storedMessages \union payloadMessages))

(*
  @type: (((Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })))) => Bool);
*)
message_references_belong_to_register_predicate(currentMessageStore_4800, currentNodeState_4800,
currentPayloadState_4800) ==
  LET (*@type: (() => Set(Str)); *) knownIds == DOMAIN MESSAGES IN
  (\A node_4712 \in DOMAIN currentMessageStore_4800:
      getSetMessageIds(currentMessageStore_4800[node_4712]) \subseteq knownIds)
    /\ (\A sender_4748 \in DOMAIN currentNodeState_4800:
      LET (*
        @type: (() => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
      *)
      stateByReceiver == currentNodeState_4800[sender_4748]
      IN
      \A receiver_4745 \in DOMAIN stateByReceiver:
        LET (*
          @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
        *)
        records == (stateByReceiver)[receiver_4745]
        IN
        \A id_4742 \in DOMAIN records:
          id_4742 \in knownIds /\ (records)[id_4742]["messageId"] \in knownIds)
    /\ (\A sender_4796 \in DOMAIN currentPayloadState_4800:
      LET (*
        @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
      *)
      payloadsByReceiver == currentPayloadState_4800[sender_4796]
      IN
      \A receiver_4793 \in DOMAIN payloadsByReceiver:
        CASE VariantTag((payloadsByReceiver)[receiver_4793]) = "None"
            -> LET (*
              @type: (({ tag: Str }) => Bool);
            *)
            __QUINT_LAMBDA13(id__4788) == TRUE
            IN
            __QUINT_LAMBDA13(VariantGetUnsafe("None", (payloadsByReceiver)[
              receiver_4793
            ]))
          [] VariantTag((payloadsByReceiver)[receiver_4793]) = "Some"
            -> LET (*
              @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Bool);
            *)
            __QUINT_LAMBDA14(payload_4791) ==
              getSetMessageIds(payload_4791["messages"]) \subseteq knownIds
                /\ payload_4791["offers"] \subseteq knownIds
                /\ payload_4791["requests"] \subseteq knownIds
                /\ payload_4791["acks"] \subseteq knownIds
            IN
            __QUINT_LAMBDA14(VariantGetUnsafe("Some", (payloadsByReceiver)[
              receiver_4793
            ])))

(*
  @type: ((Str) => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
getMessage(messageId_1006) ==
  getOrElse((MESSAGES), messageId_1006, (EMPTY_MESSAGE))

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
distinct_node_pairs_have_payload_exchange_state_predicate(nodes_5209, currentPayloadExchangeState_5209) ==
  \A sender_5207 \in nodes_5209:
    LET (*
      @type: (() => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
    *)
    exchangesByReceiver ==
      getOrElse(currentPayloadExchangeState_5209, sender_5207, SetAsFun({}))
    IN
    \A receiver_5204 \in {
      receiver_5195 \in nodes_5209:
        receiver_5195 /= sender_5207
    }:
      getOrElse((exchangesByReceiver), receiver_5204, (None)) /= None

(*
  @type: (() => Bool);
*)
self_payloadState_is_always_empty ==
  self_payloadState_is_always_empty_predicate(NODES, payloadState)

(*
  @type: (() => Bool);
*)
self_payloadExchangeState_is_always_empty ==
  self_payloadExchangeState_is_always_empty_predicate(NODES, payloadExchangeState)

(*
  @type: ((Set(Str), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), ((Str, Str, { body: Str, groupId: Str, messageId: Str, timestamp: Int }) => Bool)) => Bool);
*)
payload_messages_are_pending_or_known_by_receiver_predicate(nodes_4201, currentMessageStore_4201,
currentPayloadState_4201, isPendingForPeer_4201(_, _, _)) ==
  \A sender_4199 \in nodes_4201:
    \A receiver_4197 \in {
      receiver_4177 \in nodes_4201:
        isPeerPair(sender_4199, receiver_4177)
    }:
      \A message_4195 \in getPayloadMessages(currentPayloadState_4201, sender_4199,
      receiver_4197):
        isPendingForPeer_4201(sender_4199, receiver_4197, message_4195)
          \/ message_4195
            \in getMessagesMessageStore(currentMessageStore_4201, receiver_4197)

(*
  @type: ((Set(Str), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })))) => Bool);
*)
payload_messages_belong_to_sender_predicate(nodes_4248, currentMessageStore_4248,
currentPayloadState_4248) ==
  \A sender_4246 \in nodes_4248:
    \A receiver_4244 \in {
      receiver_4233 \in nodes_4248:
        isPeerPair(sender_4246, receiver_4233)
    }:
      getPayloadMessages(currentPayloadState_4248, sender_4246, receiver_4244)
        \subseteq getMessagesMessageStore(currentMessageStore_4248, sender_4246)

(*
  @type: ((None({ tag: Str }) | Some((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))))) => (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))));
*)
batch_init_helpers_initNodeState(batch_init_helpers_initialRecords_3112) ==
  [
    batch_init_helpers_sender_3110 \in batch_init_helpers_INIT_NODES |->
      [
        batch_init_helpers_receiver_3108 \in batch_init_helpers_INIT_NODES |->
          IF batch_init_helpers_sender_3110 = batch_init_helpers_receiver_3108
          THEN batch_init_helpers_EMPTY_NODE_STATE
          ELSE CASE VariantTag(batch_init_helpers_initialRecords_3112) = "None"
              -> LET (*
                @type: (({ tag: Str }) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
              *)
              __QUINT_LAMBDA32(batch_init_helpers___3102) ==
                batch_init_helpers_EMPTY_NODE_STATE
              IN
              __QUINT_LAMBDA32(VariantGetUnsafe("None", batch_init_helpers_initialRecords_3112))
            [] VariantTag(batch_init_helpers_initialRecords_3112) = "Some"
              -> LET (*
                @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })))) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
              *)
              __QUINT_LAMBDA33(batch_init_helpers_recordsBySender_3105) ==
                batch_init_helpers_recordsBySender_3105[
                  batch_init_helpers_sender_3110
                ][
                  batch_init_helpers_receiver_3108
                ]
              IN
              __QUINT_LAMBDA33(VariantGetUnsafe("Some", batch_init_helpers_initialRecords_3112))
      ]
  ]

(*
  @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))));
*)
batch_init_helpers_initPayloadState ==
  [
    batch_init_helpers___3128 \in batch_init_helpers_INIT_NODES |->
      [
        batch_init_helpers___3126 \in batch_init_helpers_INIT_NODES |->
          batch_init_helpers_None
      ]
  ]

(*
  @type: ((Str) => { body: Str, groupId: Str, messageId: Str, timestamp: Int });
*)
batch_init_helpers_getMessage(batch_init_helpers_messageId_1006) ==
  batch_init_helpers_getOrElse((batch_init_helpers_MESSAGES), batch_init_helpers_messageId_1006,
  (batch_init_helpers_EMPTY_MESSAGE))

(*
  @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
*)
batch_init_helpers_initPayloadExchangeState ==
  [
    batch_init_helpers_sender_3170 \in batch_init_helpers_INIT_NODES |->
      [
        batch_init_helpers_receiver_3168 \in batch_init_helpers_INIT_NODES |->
          IF batch_init_helpers_sender_3170 = batch_init_helpers_receiver_3168
          THEN batch_init_helpers_None
          ELSE batch_init_helpers_Some((batch_init_helpers_EMPTY_PAYLOAD_EXCHANGE_STATE))
      ]
  ]

(*
  @type: ((Str, Str) => Bool);
*)
canAddMessages(sender_1730, receiver_1730) ==
  isPeerPair(sender_1730, receiver_1730)
    /\ hasMessagesInMessageStore(messageStore, sender_1730)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_1730, receiver_1730))[
      "phase"
    ]
      = Idle
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, receiver_1730, sender_1730))[
      "phase"
    ]
      = Idle

(*
  @type: ((Str, Str) => Bool);
*)
canSendMessagesPayload(sender_1761, receiver_1761) ==
  isPeerPair(sender_1761, receiver_1761)
    /\ hasMessagesInMessageStore(messageStore, sender_1761)
    /\ hasPayloadMessages(payloadState, sender_1761, receiver_1761)
    /\ hasPayloadMessagesInMessageStore(payloadState, messageStore, sender_1761,
    receiver_1761)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_1761, receiver_1761))[
      "phase"
    ]
      = MessagesAdded

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), Str, Str) => Bool);
*)
hasMessageRecords(currentNodeState_3242, sender_3242, receiver_3242) ==
  Cardinality((getMessageRecordIds(currentNodeState_3242, sender_3242, receiver_3242)))
    > 0

(*
  @type: ((Str, Str) => Bool);
*)
canReceiveAckPayload(sender_1887, receiver_1887) ==
  isPeerPair(sender_1887, receiver_1887)
    /\ hasPayloadAcks(payloadState, receiver_1887, sender_1887)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_1887, receiver_1887))[
      "phase"
    ]
      = AckSent

(*
  @type: (() => Bool);
*)
message_stores_have_unique_message_ids ==
  message_stores_have_unique_message_ids_predicate(messageStore)

(*
  @type: (() => Bool);
*)
payloads_have_unique_message_ids ==
  payloads_have_unique_message_ids_predicate(payloadState)

(*
  @type: (() => Bool);
*)
message_ids_identify_consistent_messages ==
  message_ids_identify_consistent_messages_predicate(messageStore, payloadState)

(*
  @type: (() => Bool);
*)
message_references_belong_to_register ==
  message_references_belong_to_register_predicate(messageStore, nodeState, payloadState)

(*
  @type: ((Str, Str) => Bool);
*)
canStoreReceivedMessages(sender_1810, receiver_1810) ==
  LET (*
    @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
  *)
  state ==
    getPayloadExchangeStateOrIdle(payloadExchangeState, sender_1810, receiver_1810)
  IN
  isPeerPair(sender_1810, receiver_1810)
    /\ (state)["phase"] = MessagesReceived
    /\ ~((state)["messagesStored"])

(*
  @type: ((Str, Str) => Bool);
*)
canDetermineAck(sender_1836, receiver_1836) ==
  LET (*
    @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
  *)
  state ==
    getPayloadExchangeStateOrIdle(payloadExchangeState, sender_1836, receiver_1836)
  IN
  isPeerPair(sender_1836, receiver_1836)
    /\ (state)["phase"] = MessagesReceived
    /\ ~((state)["ackDetermined"])

(*
  @type: ((Str, Str) => Bool);
*)
canAckPayload(sender_1864, receiver_1864) ==
  LET (*
    @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
  *)
  state ==
    getPayloadExchangeStateOrIdle(payloadExchangeState, sender_1864, receiver_1864)
  IN
  isPeerPair(sender_1864, receiver_1864)
    /\ (state)["phase"] = MessagesReceived
    /\ (state)["messagesStored"]
    /\ (state)["ackDetermined"]

(*
  @type: ((Str, Str) => Bool);
*)
canIdle(sender_1913, receiver_1913) ==
  LET (*
    @type: (() => AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }));
  *)
  phase ==
    (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_1913, receiver_1913))[
      "phase"
    ]
  IN
  isPeerPair(sender_1913, receiver_1913)
    /\ (phase = Idle \/ phase = AckReceived)

(*
  @type: ((Set(Str)) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
getMessages(messageIds_1019) ==
  { getMessage(id_1017): id_1017 \in messageIds_1019 }

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), Str, Str, AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str })) => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
*)
setPayloadExchangeStatePhase(currentPayloadExchangeState_3474, sender_3474, receiver_3474,
newPayloadExchangePhase_3474) ==
  LET (*
    @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
  *)
  state ==
    getPayloadExchangeStateOrIdle(currentPayloadExchangeState_3474, sender_3474,
    receiver_3474)
  IN
  LET (*
    @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
  *)
  __quint_var1 == currentPayloadExchangeState_3474
  IN
  [
    (__quint_var1) EXCEPT
      ![sender_3474] =
        LET (*
          @type: (((Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))) => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
        *)
        __QUINT_LAMBDA16(senderPayloadExchangeStates_3471) ==
          LET (*
            @type: (() => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
          *)
          __quint_var0 == senderPayloadExchangeStates_3471
          IN
          [
            (__quint_var0) EXCEPT
              ![receiver_3474] =
                LET (*
                  @type: ((None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })) => None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }));
                *)
                __QUINT_LAMBDA15(id__3469) ==
                  Some([
                    (state) EXCEPT
                      !["phase"] = newPayloadExchangePhase_3474
                  ])
                IN
                __QUINT_LAMBDA15((__quint_var0)[receiver_3474])
          ]
        IN
        __QUINT_LAMBDA16((__quint_var1)[sender_3474])
  ]

(*
  @type: (() => Bool);
*)
distinct_node_pairs_have_payload_exchange_state ==
  distinct_node_pairs_have_payload_exchange_state_predicate(NODES, payloadExchangeState)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
node_pairs_have_at_most_one_active_session_predicate(nodes_5036, currentPayloadExchangeState_5036) ==
  \A sender_5034 \in nodes_5036:
    \A receiver_5032 \in {
      receiver_5006 \in nodes_5036:
        receiver_5006 /= sender_5034
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      forward ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_5036, sender_5034,
        receiver_5032)
      IN
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      reverse ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_5036, receiver_5032,
        sender_5034)
      IN
      (forward)["phase"] = Idle \/ (reverse)["phase"] = Idle

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
idle_node_pairs_have_no_pending_payload_contents_predicate(nodes_5136, currentPayloadState_5136,
currentPayloadExchangeState_5136) ==
  \A sender_5134 \in nodes_5136:
    \A receiver_5132 \in {
      receiver_5072 \in nodes_5136:
        receiver_5072 /= sender_5134
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      forward ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_5136, sender_5134,
        receiver_5132)
      IN
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      reverse ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_5136, receiver_5132,
        sender_5134)
      IN
      (forward)["phase"] = Idle /\ (reverse)["phase"] = Idle
        => (CASE VariantTag((getPayload(currentPayloadState_5136, sender_5134, receiver_5132)))
            = "None"
            -> LET (*
              @type: (({ tag: Str }) => Bool);
            *)
            __QUINT_LAMBDA24(id__5124) == TRUE
            IN
            __QUINT_LAMBDA24(VariantGetUnsafe("None", (getPayload(currentPayloadState_5136,
            sender_5134, receiver_5132))))
          [] VariantTag((getPayload(currentPayloadState_5136, sender_5134, receiver_5132)))
            = "Some"
            -> LET (*
              @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => Bool);
            *)
            __QUINT_LAMBDA25(payload_5127) ==
              payload_5127["messages"] = {}
                /\ payload_5127["offers"] = {}
                /\ payload_5127["requests"] = {}
                /\ payload_5127["acks"] = {}
            IN
            __QUINT_LAMBDA25(VariantGetUnsafe("Some", (getPayload(currentPayloadState_5136,
            sender_5134, receiver_5132)))))

(*
  @type: (() => Bool);
*)
payload_messages_are_pending_or_known_by_receiver ==
  LET (*
    @type: ((Str, Str, { body: Str, groupId: Str, messageId: Str, timestamp: Int }) => Bool);
  *)
  __QUINT_LAMBDA26(sender_2488, receiver_2488, message_2488) ==
    ((getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2488, receiver_2488))[
          "phase"
        ]
          = MessagesAdded
        /\ message_2488 \in getMessagesMessageStore(messageStore, sender_2488))
      \/ message_2488["messageId"]
        \in getMessageRecordIds(nodeState, sender_2488, receiver_2488)
  IN
  payload_messages_are_pending_or_known_by_receiver_predicate(NODES, messageStore,
  payloadState, __QUINT_LAMBDA26)

(*
  @type: (() => Bool);
*)
payload_messages_belong_to_sender ==
  payload_messages_belong_to_sender_predicate(NODES, messageStore, payloadState)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
ack_ids_match_payload_messages_predicate(nodes_4439, currentPayloadState_4439, currentPayloadExchangeState_4439) ==
  \A sender_4437 \in nodes_4439:
    \A receiver_4435 \in {
      receiver_4406 \in nodes_4439:
        isPeerPair(sender_4437, receiver_4406)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_4439, sender_4437,
        receiver_4435)
      IN
      (exchange)["phase"] = MessagesReceived /\ (exchange)["ackDetermined"]
        => getPayloadAcks(currentPayloadState_4439, receiver_4435, sender_4437)
          \subseteq payloadMessageIds((getPayload(currentPayloadState_4439, sender_4437,
          receiver_4435)))

(*
  @type: ((Set(Str), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
sent_ack_ids_match_stored_messages_predicate(nodes_4368, currentMessageStore_4368,
currentPayloadState_4368, currentPayloadExchangeState_4368) ==
  \A sender_4366 \in nodes_4368:
    \A receiver_4364 \in {
      receiver_4340 \in nodes_4368:
        isPeerPair(sender_4366, receiver_4340)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_4368, sender_4366,
        receiver_4364)
      IN
      (exchange)["phase"] = AckSent
        => getPayloadAcks(currentPayloadState_4368, receiver_4364, sender_4366)
          \subseteq getSetMessageIds(currentMessageStore_4368[receiver_4364])

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
pending_acks_imply_nonempty_payload_predicate(nodes_4507, currentPayloadState_4507,
currentPayloadExchangeState_4507) ==
  \A sender_4505 \in nodes_4507:
    \A receiver_4503 \in {
      receiver_4476 \in nodes_4507:
        isPeerPair(sender_4505, receiver_4476)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_4507, sender_4505,
        receiver_4503)
      IN
      (exchange)["phase"] = MessagesReceived
        /\ (exchange)["ackDetermined"]
        /\ hasPayloadAcks(currentPayloadState_4507, receiver_4503, sender_4505)
        => hasPayloadMessages(currentPayloadState_4507, sender_4505, receiver_4503)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
determined_ack_covers_payload_predicate(nodes_4578, currentPayloadState_4578, currentPayloadExchangeState_4578) ==
  \A sender_4576 \in nodes_4578:
    \A receiver_4574 \in {
      receiver_4545 \in nodes_4578:
        isPeerPair(sender_4576, receiver_4545)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_4578, sender_4576,
        receiver_4574)
      IN
      (exchange)["phase"] = MessagesReceived /\ (exchange)["ackDetermined"]
        => getPayloadAcks(currentPayloadState_4578, receiver_4574, sender_4576)
          = payloadMessageIds((getPayload(currentPayloadState_4578, sender_4576,
          receiver_4574)))

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
when_idle_not_messageStored_and_not_ackDetermined_predicate(nodes_3789, currentPayloadExchangeState_3789) ==
  \A sender_3787 \in nodes_3789:
    \A receiver_3785 \in {
      receiver_3761 \in nodes_3789:
        isPeerPair(sender_3787, receiver_3761)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_3789, sender_3787,
        receiver_3785)
      IN
      (exchange)["phase"] = Idle
        => ~((exchange)["messagesStored"]) /\ ~((exchange)["ackDetermined"])

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str })) => Bool);
*)
phase_requires_nonempty_message_payload(nodes_3979, currentPayloadState_3979, currentPayloadExchangeState_3979,
requiredPhase_3979) ==
  \A sender_3977 \in nodes_3979:
    \A receiver_3975 \in {
      receiver_3956 \in nodes_3979:
        isPeerPair(sender_3977, receiver_3956)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_3979, sender_3977,
        receiver_3975)
      IN
      (exchange)["phase"] = requiredPhase_3979
        => hasPayloadMessages(currentPayloadState_3979, sender_3977, receiver_3975)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
when_AckSent_messagesStored_ackDetermined_acks_non_empty_predicate(nodes_3917, currentPayloadState_3917,
currentPayloadExchangeState_3917) ==
  \A sender_3915 \in nodes_3917:
    \A receiver_3913 \in {
      receiver_3887 \in nodes_3917:
        isPeerPair(sender_3915, receiver_3887)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_3917, sender_3915,
        receiver_3913)
      IN
      (exchange)["phase"] = AckSent
        => (exchange)["messagesStored"]
          /\ (exchange)["ackDetermined"]
          /\ hasPayloadAcks(currentPayloadState_3917, receiver_3913, sender_3915)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
when_AckReceived_acks_empty_predicate(nodes_3850, currentPayloadState_3850, currentPayloadExchangeState_3850) ==
  \A sender_3848 \in nodes_3850:
    \A receiver_3846 \in {
      receiver_3826 \in nodes_3850:
        isPeerPair(sender_3848, receiver_3826)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_3850, sender_3848,
        receiver_3846)
      IN
      (exchange)["phase"] = AckReceived
        => ~(hasPayloadAcks(currentPayloadState_3850, receiver_3846, sender_3848))

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), (({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }) => Bool)) => Bool);
*)
exchange_flag_has_compatible_phase(nodes_4035, currentPayloadExchangeState_4035,
flagIsSet_4035(_)) ==
  \A sender_4033 \in nodes_4035:
    \A receiver_4031 \in {
      receiver_4011 \in nodes_4035:
        isPeerPair(sender_4033, receiver_4011)
    }:
      LET (*
        @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
      *)
      exchange ==
        getPayloadExchangeStateOrIdle(currentPayloadExchangeState_4035, sender_4033,
        receiver_4031)
      IN
      flagIsSet_4035((exchange))
        => (exchange)["phase"]
          \in { (MessagesReceived), (AckSent), (AckReceived) }

(*
  @type: (() => Bool);
*)
can_have_payload_messages ==
  \E sender_2975 \in NODES:
    \E receiver_2973 \in NODES:
      isPeerPair(sender_2975, receiver_2973)
        /\ hasPayloadMessages(payloadState, sender_2975, receiver_2973)

(*
  @type: (() => Bool);
*)
can_have_in_flight_payload ==
  \E sender_2993 \in NODES:
    \E receiver_2991 \in NODES:
      isPeerPair(sender_2993, receiver_2991)
        /\ hasInFlightMessagesPayload((getPayloadExchangeStateOrIdle(payloadExchangeState,
        sender_2993, receiver_2991)))

(*
  @type: (() => Bool);
*)
can_have_pending_acks ==
  \E sender_3010 \in NODES:
    \E receiver_3008 \in NODES:
      isPeerPair(sender_3010, receiver_3008)
        /\ hasPayloadAcks(payloadState, sender_3010, receiver_3008)

(*
  @type: (() => Bool);
*)
can_have_delivered_payload ==
  \E sender_3031 \in NODES:
    \E receiver_3029 \in NODES:
      isPeerPair(sender_3031, receiver_3029)
        /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_3031, receiver_3029))[
          "phase"
        ]
          = MessagesReceived

(*
  @type: ((Set(Str)) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
batch_init_helpers_getMessages(batch_init_helpers_messageIds_1019) ==
  {
    batch_init_helpers_getMessage(batch_init_helpers_id_1017):
      batch_init_helpers_id_1017 \in batch_init_helpers_messageIds_1019
  }

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), Str, Str, Bool) => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
*)
setPayloadExchangeStateMessagesStored(currentPayloadExchangeState_3562, sender_3562,
receiver_3562, newMessagesStored_3562) ==
  LET (*
    @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
  *)
  state ==
    getPayloadExchangeStateOrIdle(currentPayloadExchangeState_3562, sender_3562,
    receiver_3562)
  IN
  LET (*
    @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
  *)
  __quint_var12 == currentPayloadExchangeState_3562
  IN
  [
    (__quint_var12) EXCEPT
      ![sender_3562] =
        LET (*
          @type: (((Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))) => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
        *)
        __QUINT_LAMBDA37(senderPayloadExchangeStates_3559) ==
          LET (*
            @type: (() => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
          *)
          __quint_var11 == senderPayloadExchangeStates_3559
          IN
          [
            (__quint_var11) EXCEPT
              ![receiver_3562] =
                LET (*
                  @type: ((None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })) => None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }));
                *)
                __QUINT_LAMBDA36(id__3557) ==
                  Some([
                    (state) EXCEPT
                      !["messagesStored"] = newMessagesStored_3562
                  ])
                IN
                __QUINT_LAMBDA36((__quint_var11)[receiver_3562])
          ]
        IN
        __QUINT_LAMBDA37((__quint_var12)[sender_3562])
  ]

(*
  @type: (((Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))), Str, Str, Bool) => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
*)
setPayloadExchangeStateAckDetermined(currentPayloadExchangeState_3518, sender_3518,
receiver_3518, newAckDetermined_3518) ==
  LET (*
    @type: (() => { ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) });
  *)
  state ==
    getPayloadExchangeStateOrIdle(currentPayloadExchangeState_3518, sender_3518,
    receiver_3518)
  IN
  LET (*
    @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))));
  *)
  __quint_var15 == currentPayloadExchangeState_3518
  IN
  [
    (__quint_var15) EXCEPT
      ![sender_3518] =
        LET (*
          @type: (((Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }))) => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
        *)
        __QUINT_LAMBDA40(senderPayloadExchangeStates_3515) ==
          LET (*
            @type: (() => (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })));
          *)
          __quint_var14 == senderPayloadExchangeStates_3515
          IN
          [
            (__quint_var14) EXCEPT
              ![receiver_3518] =
                LET (*
                  @type: ((None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })) => None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }));
                *)
                __QUINT_LAMBDA39(id__3513) ==
                  Some([
                    (state) EXCEPT
                      !["ackDetermined"] = newAckDetermined_3518
                  ])
                IN
                __QUINT_LAMBDA39((__quint_var14)[receiver_3518])
          ]
        IN
        __QUINT_LAMBDA40((__quint_var15)[sender_3518])
  ]

(*
  @type: ((Str, Str) => Bool);
*)
canReceiveMessagesPayload(sender_1784, receiver_1784) ==
  isPeerPair(sender_1784, receiver_1784)
    /\ hasMessageRecords(nodeState, sender_1784, receiver_1784)
    /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_1784, receiver_1784))[
      "phase"
    ]
      = MessagesSent

(*
  @type: (((Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), Str, Str, AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str })) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
*)
getMessagesMessageStoreNodeStateByType(currentNodeState_1398, currentMessageStore_1398,
sender_1398, receiver_1398, recordType_1398) ==
  getMessagesMessageStore(currentMessageStore_1398, sender_1398)
    \union getMessages((getPeerRecordIdsByType(currentNodeState_1398, sender_1398,
    receiver_1398, recordType_1398)))

(*
  @type: ((Str, Str) => Bool);
*)
sendMessagesPayload(sender_2137, receiver_2137) ==
  canSendMessagesPayload(sender_2137, receiver_2137)
    /\ messageStore' := messageStore
    /\ nodeState'
      := (LET (*
        @type: (() => (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))));
      *)
      __quint_var8 == nodeState
      IN
      [
        (__quint_var8) EXCEPT
          ![sender_2137] =
            LET (*
              @type: (((Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))) => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
            *)
            __QUINT_LAMBDA23(senderNodeStates_2122) ==
              LET (*
                @type: (() => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
              *)
              __quint_var7 == senderNodeStates_2122
              IN
              [
                (__quint_var7) EXCEPT
                  ![receiver_2137] =
                    LET (*
                      @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                    *)
                    __QUINT_LAMBDA22(receiverNodeState_2120) ==
                      LET (*
                        @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }), { body: Str, groupId: Str, messageId: Str, timestamp: Int }) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                      *)
                      __QUINT_LAMBDA21(updated_2118, message_2118) ==
                        LET (*
                          @type: (() => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                        *)
                        __quint_var4 == updated_2118
                        IN
                        LET (*
                          @type: (() => Set(Str));
                        *)
                        __quint_var5 == DOMAIN __quint_var4
                        IN
                        [
                          __quint_var6 \in
                            {message_2118["messageId"]} \union __quint_var5 |->
                            IF __quint_var6 = message_2118["messageId"]
                            THEN [messageId |-> message_2118["messageId"],
                              recordType |-> MessageRecord]
                            ELSE (__quint_var4)[__quint_var6]
                        ]
                      IN
                      ApaFoldSet(__QUINT_LAMBDA21, receiverNodeState_2120, (getPayloadMessages(payloadState,
                      sender_2137, receiver_2137)))
                    IN
                    __QUINT_LAMBDA22((__quint_var7)[receiver_2137])
              ]
            IN
            __QUINT_LAMBDA23((__quint_var8)[sender_2137])
      ])
    /\ payloadState' := payloadState
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_2137, receiver_2137,
      (MessagesSent)))

(*
  @type: (() => Bool);
*)
node_pairs_have_at_most_one_active_session ==
  node_pairs_have_at_most_one_active_session_predicate(NODES, payloadExchangeState)

(*
  @type: (() => Bool);
*)
idle_node_pairs_have_no_pending_payload_contents ==
  idle_node_pairs_have_no_pending_payload_contents_predicate(NODES, payloadState,
  payloadExchangeState)

(*
  @type: ((Set(Str), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), ((Str, Str) => Set(Str))) => Bool);
*)
pending_messages_belong_to_sender_predicate(nodes_4125, currentMessageStore_4125,
pendingIdsForPeer_4125(_, _)) ==
  \A sender_4123 \in nodes_4125:
    \A receiver_4121 \in {
      receiver_4110 \in nodes_4125:
        isPeerPair(sender_4123, receiver_4110)
    }:
      getMessages((pendingIdsForPeer_4125(sender_4123, receiver_4121)))
        \subseteq getMessagesMessageStore(currentMessageStore_4125, sender_4123)

(*
  @type: (() => Bool);
*)
ack_ids_match_payload_messages ==
  ack_ids_match_payload_messages_predicate(NODES, payloadState, payloadExchangeState)

(*
  @type: (() => Bool);
*)
sent_ack_ids_match_stored_messages ==
  sent_ack_ids_match_stored_messages_predicate(NODES, messageStore, payloadState,
  payloadExchangeState)

(*
  @type: ((Set(Str), (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })), (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
sent_acks_are_sound_predicate(nodes_4297, currentMessageStore_4297, currentPayloadState_4297,
currentPayloadExchangeState_4297) ==
  sent_ack_ids_match_stored_messages_predicate(nodes_4297, currentMessageStore_4297,
    currentPayloadState_4297, currentPayloadExchangeState_4297)
    /\ ack_ids_match_payload_messages_predicate(nodes_4297, currentPayloadState_4297,
    currentPayloadExchangeState_4297)
    /\ pending_acks_imply_nonempty_payload_predicate(nodes_4297, currentPayloadState_4297,
    currentPayloadExchangeState_4297)

(*
  @type: (() => Bool);
*)
pending_acks_imply_nonempty_payload ==
  pending_acks_imply_nonempty_payload_predicate(NODES, payloadState, payloadExchangeState)

(*
  @type: (() => Bool);
*)
determined_ack_covers_payload ==
  determined_ack_covers_payload_predicate(NODES, payloadState, payloadExchangeState)

(*
  @type: (() => Bool);
*)
when_idle_not_messageStored_and_not_ackDetermined ==
  when_idle_not_messageStored_and_not_ackDetermined_predicate(NODES, payloadExchangeState)

(*
  @type: (() => Bool);
*)
when_MessagesAdded_payload_messages_non_empty ==
  phase_requires_nonempty_message_payload(NODES, payloadState, payloadExchangeState,
  (MessagesAdded))

(*
  @type: (() => Bool);
*)
when_MessagesSent_payload_messages_non_empty ==
  phase_requires_nonempty_message_payload(NODES, payloadState, payloadExchangeState,
  (MessagesSent))

(*
  @type: (() => Bool);
*)
when_AckSent_messagesStored_ackDetermined_acks_non_empty ==
  when_AckSent_messagesStored_ackDetermined_acks_non_empty_predicate(NODES, payloadState,
  payloadExchangeState)

(*
  @type: (() => Bool);
*)
when_AckReceived_acks_empty ==
  when_AckReceived_acks_empty_predicate(NODES, payloadState, payloadExchangeState)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
when_ackDetermined_predicate(nodes_4057, currentPayloadExchangeState_4057) ==
  LET (*
    @type: (({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }) => Bool);
  *)
  __QUINT_LAMBDA30(exchange_4055) == exchange_4055["ackDetermined"]
  IN
  exchange_flag_has_compatible_phase(nodes_4057, currentPayloadExchangeState_4057,
  __QUINT_LAMBDA30)

(*
  @type: ((Set(Str), (Str -> (Str -> None({ tag: Str }) | Some({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) })))) => Bool);
*)
when_messagesStored_predicate(nodes_4079, currentPayloadExchangeState_4079) ==
  LET (*
    @type: (({ ackDetermined: Bool, messagesStored: Bool, phase: AckReceived({ tag: Str }) | AckSent({ tag: Str }) | Idle({ tag: Str }) | MessagesAdded({ tag: Str }) | MessagesReceived({ tag: Str }) | MessagesSent({ tag: Str }) | OffersAdded({ tag: Str }) | OffersReceived({ tag: Str }) | OffersSent({ tag: Str }) | RequestAdded({ tag: Str }) | RequestReceived({ tag: Str }) | RequestSent({ tag: Str }) }) => Bool);
  *)
  __QUINT_LAMBDA31(exchange_4077) == exchange_4077["messagesStored"]
  IN
  exchange_flag_has_compatible_phase(nodes_4079, currentPayloadExchangeState_4079,
  __QUINT_LAMBDA31)

(*
  @type: (() => Bool);
*)
pending_message_id_removed_only_after_storage ==
  \A sender_2829 \in NODES:
    \A receiver_2827 \in NODES:
      isPeerPair(sender_2829, receiver_2827)
        => (\A id_2824 \in DOMAIN batch_init_helpers_MESSAGES:
          [](id_2824
              \in getSetMessageIds((getMessages((getMessageRecordIds(nodeState, sender_2829,
              receiver_2827)))))
            /\ ~(id_2824
              \in getSetMessageIds((getMessages((getMessageRecordIds(nodeState, sender_2829,
              receiver_2827))))))'
            => (id_2824
              \in getSetMessageIds((getMessagesMessageStore(messageStore, receiver_2827))))'))

(*
  @type: (() => Bool);
*)
can_have_pending_messages ==
  \E sender_2958 \in NODES:
    \E receiver_2956 \in NODES:
      isPeerPair(sender_2958, receiver_2956)
        /\ hasMessageRecords(nodeState, sender_2958, receiver_2956)

(*
  @type: (((Str -> Set(Str))) => (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })));
*)
batch_init_helpers_initMessageStore(batch_init_helpers_randomMessageIds_3148) ==
  [
    batch_init_helpers_node_3146 \in batch_init_helpers_INIT_NODES |->
      batch_init_helpers_getMessages(batch_init_helpers_randomMessageIds_3148[
        batch_init_helpers_node_3146
      ])
  ]

(*
  @type: ((Str, Str) => Bool);
*)
idle(sender_2013, receiver_2013) ==
  canIdle(sender_2013, receiver_2013)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState' := payloadState
    /\ payloadExchangeState'
      := (setPayloadExchangeState(payloadExchangeState, sender_2013, receiver_2013,
      (Idle), FALSE, FALSE))

(*
  @type: ((Str, Str) => Bool);
*)
storeReceivedMessages(sender_2195, receiver_2195) ==
  canStoreReceivedMessages(sender_2195, receiver_2195)
    /\ messageStore'
      := (LET (*
        @type: (() => (Str -> Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })));
      *)
      __quint_var13 == messageStore
      IN
      [
        (__quint_var13) EXCEPT
          ![receiver_2195] =
            LET (*
              @type: ((Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int })) => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
            *)
            __QUINT_LAMBDA38(receiverStore_2177) ==
              receiverStore_2177
                \union getPayloadMessages(payloadState, sender_2195, receiver_2195)
            IN
            __QUINT_LAMBDA38((__quint_var13)[receiver_2195])
      ])
    /\ nodeState' := nodeState
    /\ payloadState' := payloadState
    /\ payloadExchangeState'
      := (setPayloadExchangeStateMessagesStored(payloadExchangeState, sender_2195,
      receiver_2195, TRUE))

(*
  @type: ((Str, Str) => Bool);
*)
determineAck(sender_2264, receiver_2264) ==
  canDetermineAck(sender_2264, receiver_2264)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState'
      := (LET (*
        @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))));
      *)
      __quint_var17 == payloadState
      IN
      [
        (__quint_var17) EXCEPT
          ![receiver_2264] =
            LET (*
              @type: (((Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))) => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
            *)
            __QUINT_LAMBDA44(fromReceiverPayloads_2252) ==
              LET (*
                @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
              *)
              __quint_var16 == fromReceiverPayloads_2252
              IN
              [
                (__quint_var16) EXCEPT
                  ![sender_2264] =
                    LET (*
                      @type: ((None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                    *)
                    __QUINT_LAMBDA43(toSenderPayload_2250) ==
                      CASE VariantTag(toSenderPayload_2250) = "Some"
                          -> LET (*
                            @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                          *)
                          __QUINT_LAMBDA41(payload_2245) ==
                            Some([
                              [ payload_2245 EXCEPT !["messages"] = {} ] EXCEPT
                                !["acks"] =
                                  getSetMessageIds((getPayloadMessages(payloadState,
                                  sender_2264, receiver_2264)))
                            ])
                          IN
                          __QUINT_LAMBDA41(VariantGetUnsafe("Some", toSenderPayload_2250))
                        [] VariantTag(toSenderPayload_2250) = "None"
                          -> LET (*
                            @type: (({ tag: Str }) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                          *)
                          __QUINT_LAMBDA42(id__2248) ==
                            Some([payloadId |-> 0,
                              offers |-> {},
                              requests |-> {},
                              acks |->
                                getSetMessageIds((getPayloadMessages(payloadState,
                                sender_2264, receiver_2264))),
                              messages |-> {}])
                          IN
                          __QUINT_LAMBDA42(VariantGetUnsafe("None", toSenderPayload_2250))
                    IN
                    __QUINT_LAMBDA43((__quint_var16)[sender_2264])
              ]
            IN
            __QUINT_LAMBDA44((__quint_var17)[receiver_2264])
      ])
    /\ payloadExchangeState'
      := (setPayloadExchangeStateAckDetermined(payloadExchangeState, sender_2264,
      receiver_2264, TRUE))

(*
  @type: ((Str, Str) => Bool);
*)
sendAckPayload(sender_2291, receiver_2291) ==
  canAckPayload(sender_2291, receiver_2291)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState'
      := (setPayloadToNone(payloadState, sender_2291, receiver_2291))
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_2291, receiver_2291,
      (AckSent)))

(*
  @type: ((Str, Str) => Bool);
*)
receiveAckPayload(sender_2344, receiver_2344) ==
  canReceiveAckPayload(sender_2344, receiver_2344)
    /\ messageStore' := messageStore
    /\ nodeState'
      := (LET (*
        @type: (() => Set(Str));
      *)
      ackIds == getPayloadAcks(payloadState, receiver_2344, sender_2344)
      IN
      LET (*
        @type: (() => Set(Str));
      *)
      acknowledgedMessageIds ==
        getMessageRecordIds(nodeState, sender_2344, receiver_2344)
          \intersect ackIds
      IN
      LET (*
        @type: (() => (Str -> (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))));
      *)
      __quint_var21 == nodeState
      IN
      [
        (__quint_var21) EXCEPT
          ![sender_2344] =
            LET (*
              @type: (((Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }))) => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
            *)
            __QUINT_LAMBDA48(senderState_2324) ==
              LET (*
                @type: (() => (Str -> (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })));
              *)
              __quint_var20 == senderState_2324
              IN
              [
                (__quint_var20) EXCEPT
                  ![receiver_2344] =
                    LET (*
                      @type: (((Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) })) => (Str -> { messageId: Str, recordType: AckRecord({ tag: Str }) | MessageRecord({ tag: Str }) | OfferRecord({ tag: Str }) | RequestRecord({ tag: Str }) }));
                    *)
                    __QUINT_LAMBDA47(receiverState_2322) ==
                      mapRemoveAll(receiverState_2322, (acknowledgedMessageIds))
                    IN
                    __QUINT_LAMBDA47((__quint_var20)[receiver_2344])
              ]
            IN
            __QUINT_LAMBDA48((__quint_var21)[sender_2344])
      ])
    /\ payloadState'
      := (setPayloadToNone(payloadState, receiver_2344, sender_2344))
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_2344, receiver_2344,
      (AckReceived)))

(*
  @type: ((Str, Str) => Bool);
*)
addMessages(sender_2083, receiver_2083) ==
  LET (*
    @type: (() => Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }));
  *)
  messages ==
    getMessagesMessageStoreNodeStateByType(nodeState, messageStore, sender_2083,
    receiver_2083, (MessageRecord))
  IN
  canAddMessages(sender_2083, receiver_2083)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState'
      := (LET (*
        @type: (() => (Str -> (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))));
      *)
      __quint_var3 == payloadState
      IN
      [
        (__quint_var3) EXCEPT
          ![sender_2083] =
            LET (*
              @type: (((Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }))) => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
            *)
            __QUINT_LAMBDA20(fromSenderPayloads_2070) ==
              LET (*
                @type: (() => (Str -> None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })));
              *)
              __quint_var2 == fromSenderPayloads_2070
              IN
              [
                (__quint_var2) EXCEPT
                  ![receiver_2083] =
                    LET (*
                      @type: ((None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) })) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                    *)
                    __QUINT_LAMBDA19(toReceiverPayload_2068) ==
                      CASE VariantTag(toReceiverPayload_2068) = "None"
                          -> LET (*
                            @type: (({ tag: Str }) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                          *)
                          __QUINT_LAMBDA17(id__2063) ==
                            Some([payloadId |-> 0,
                              offers |-> {},
                              requests |-> {},
                              acks |-> {},
                              messages |-> messages])
                          IN
                          __QUINT_LAMBDA17(VariantGetUnsafe("None", toReceiverPayload_2068))
                        [] VariantTag(toReceiverPayload_2068) = "Some"
                          -> LET (*
                            @type: (({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }) => None({ tag: Str }) | Some({ acks: Set(Str), messages: Set({ body: Str, groupId: Str, messageId: Str, timestamp: Int }), offers: Set(Str), payloadId: Int, requests: Set(Str) }));
                          *)
                          __QUINT_LAMBDA18(payload_2066) ==
                            Some([
                              payload_2066 EXCEPT
                                !["messages"] =
                                  payload_2066["messages"] \union messages
                            ])
                          IN
                          __QUINT_LAMBDA18(VariantGetUnsafe("Some", toReceiverPayload_2068))
                    IN
                    __QUINT_LAMBDA19((__quint_var2)[receiver_2083])
              ]
            IN
            __QUINT_LAMBDA20((__quint_var3)[sender_2083])
      ])
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_2083, receiver_2083,
      (MessagesAdded)))

(*
  @type: ((Str, Str) => Bool);
*)
receiveMessagesPayload(sender_2161, receiver_2161) ==
  canReceiveMessagesPayload(sender_2161, receiver_2161)
    /\ messageStore' := messageStore
    /\ nodeState' := nodeState
    /\ payloadState' := payloadState
    /\ payloadExchangeState'
      := (setPayloadExchangeStatePhase(payloadExchangeState, sender_2161, receiver_2161,
      (MessagesReceived)))

(*
  @type: (() => Bool);
*)
pending_messages_belong_to_sender ==
  LET (*
    @type: ((Str, Str) => Set(Str));
  *)
  __QUINT_LAMBDA27(sender_2509, receiver_2509) ==
    getMessageRecordIds(nodeState, sender_2509, receiver_2509)
  IN
  pending_messages_belong_to_sender_predicate(NODES, messageStore, __QUINT_LAMBDA27)

(*
  @type: (() => Bool);
*)
sent_acks_are_sound ==
  sent_acks_are_sound_predicate(NODES, messageStore, payloadState, payloadExchangeState)

(*
  @type: (() => Bool);
*)
when_ackDetermined == when_ackDetermined_predicate(NODES, payloadExchangeState)

(*
  @type: (() => Bool);
*)
when_messagesStored ==
  when_messagesStored_predicate(NODES, payloadExchangeState)

(*
  @type: (() => Bool);
*)
init ==
  nodeState = batch_init_helpers_initNodeState((None))
    /\ payloadState = batch_init_helpers_initPayloadState
    /\ messageStore = batch_init_helpers_initMessageStore(RANDOM_MESSAGE_IDS)
    /\ payloadExchangeState = batch_init_helpers_initPayloadExchangeState

(*
  @type: (((Str -> Set(Str))) => Bool);
*)
initWithMessageIds(messageIds_1947) ==
  nodeState' := (batch_init_helpers_initNodeState((None)))
    /\ payloadState' := (batch_init_helpers_initPayloadState)
    /\ messageStore' := (batch_init_helpers_initMessageStore(messageIds_1947))
    /\ payloadExchangeState' := (batch_init_helpers_initPayloadExchangeState)

(*
  @type: (() => Bool);
*)
someDetermineAck ==
  \E sender \in NODES:
    \E receiver \in { n_2372 \in NODES: n_2372 /= sender }:
      determineAck(sender, receiver)

(*
  @type: (() => Bool);
*)
someReceiveAckPayload ==
  \E sender \in NODES:
    \E receiver \in { n_2390 \in NODES: n_2390 /= sender }:
      receiveAckPayload(sender, receiver)

(*
  @type: (() => Bool);
*)
acknowledgement_fairness ==
  \A sender_2678 \in NODES:
    \A receiver_2676 \in NODES:
      isPeerPair(sender_2678, receiver_2676)
        => WF_{payloadExchangeState}(determineAck(sender_2678, receiver_2676))
          /\ WF_{payloadExchangeState}(sendAckPayload(sender_2678, receiver_2676))
          /\ WF_{payloadExchangeState}(receiveAckPayload(sender_2678, receiver_2676))

(*
  @type: (() => Bool);
*)
payload_message_invariant ==
  payload_message_invariant_predicate((payload_messages_are_pending_or_known_by_receiver),
  (payload_messages_belong_to_sender), (pending_messages_belong_to_sender))

(*
  @type: (() => Bool);
*)
step ==
  \E sender \in NODES:
    \E receiver \in { n_1957 \in NODES: n_1957 /= sender }:
      idle(sender, receiver)
        \/ addMessages(sender, receiver)
        \/ sendMessagesPayload(sender, receiver)
        \/ receiveMessagesPayload(sender, receiver)
        \/ storeReceivedMessages(sender, receiver)
        \/ determineAck(sender, receiver)
        \/ sendAckPayload(sender, receiver)
        \/ receiveAckPayload(sender, receiver)

(*
  @type: (() => Bool);
*)
someReceiveMessagesPayload ==
  \E sender \in NODES:
    \E receiver \in { n_2354 \in NODES: n_2354 /= sender }:
      receiveMessagesPayload(sender, receiver)

(*
  @type: (() => Bool);
*)
delivery_fairness ==
  \A sender_2646 \in NODES:
    \A receiver_2644 \in NODES:
      isPeerPair(sender_2646, receiver_2644)
        => WF_{payloadExchangeState}(addMessages(sender_2646, receiver_2644))
          /\ WF_{payloadExchangeState}(sendMessagesPayload(sender_2646, receiver_2644))
          /\ WF_{payloadExchangeState}(receiveMessagesPayload(sender_2646, receiver_2644))
          /\ WF_{payloadExchangeState}(storeReceivedMessages(sender_2646, receiver_2644))

(*
  @type: (() => Bool);
*)
determine_ack_fairness == WF_{payloadState}(someDetermineAck)

(*
  @type: (() => Bool);
*)
receive_ack_payload_fairness == WF_{nodeState}(someReceiveAckPayload)

(*
  @type: (() => Bool);
*)
q_init == init

(*
  @type: (() => Bool);
*)
receive_messages_payload_fairness ==
  WF_{payloadExchangeState}(someReceiveMessagesPayload)

(*
  @type: (() => Bool);
*)
protocol_fairness ==
  (delivery_fairness /\ acknowledgement_fairness)
    /\ (\A sender_2607 \in NODES:
      \A receiver_2605 \in NODES:
        isPeerPair(sender_2607, receiver_2605)
          => WF_{payloadExchangeState}(idle(sender_2607, receiver_2605)))

(*
  @type: (() => Bool);
*)
pending_ack_is_eventually_cleared ==
  delivery_fairness /\ acknowledgement_fairness
    => (\A sender_2782 \in NODES:
      \A receiver_2780 \in NODES:
        isPeerPair(sender_2782, receiver_2780)
          => hasPayloadAcks(payloadState, sender_2782, receiver_2780)
            ~> ~(hasPayloadAcks(payloadState, sender_2782, receiver_2780)))

(*
  @type: (() => Bool);
*)
acknowledged_messages_are_eventually_removed ==
  delivery_fairness /\ acknowledgement_fairness
    => (\A sender_2873 \in NODES:
      \A receiver_2871 \in NODES:
        isPeerPair(sender_2873, receiver_2871)
          => (\A id_2868 \in DOMAIN batch_init_helpers_MESSAGES:
            id_2868 \in getPayloadAcks(payloadState, receiver_2871, sender_2873)
              ~> ~(id_2868
                  \in getMessageRecordIds(nodeState, sender_2873, receiver_2871))
                /\ ~(id_2868
                  \in payloadMessageIds((getPayload(payloadState, sender_2873, receiver_2871))))))

(*
  @type: (() => Bool);
*)
pending_messages_are_eventually_delivered ==
  delivery_fairness
    => (\A sender_2906 \in NODES:
      \A receiver_2904 \in NODES:
        isPeerPair(sender_2906, receiver_2904)
          => (\A id_2901 \in DOMAIN batch_init_helpers_MESSAGES:
            id_2901
              \in getMessageRecordIds(nodeState, sender_2906, receiver_2904)
              ~> id_2901
                \in getSetMessageIds((getMessagesMessageStore(messageStore, receiver_2904)))))

(*
  @type: (() => Bool);
*)
q_step == step

(*
  @type: (() => Bool);
*)
in_flight_payload_is_eventually_received ==
  receive_messages_payload_fairness
    => (\A sender_2720 \in NODES:
      \A receiver_2718 \in NODES:
        isPeerPair(sender_2720, receiver_2718)
          => hasInFlightMessagesPayload((getPayloadExchangeStateOrIdle(payloadExchangeState,
          sender_2720, receiver_2718)))
            ~> (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2720,
            receiver_2718))[
              "phase"
            ]
              = MessagesReceived)

(*
  @type: (() => Bool);
*)
pending_payload_is_eventually_acknowledged ==
  receive_messages_payload_fairness /\ determine_ack_fairness
    => (\A sender_2755 \in NODES:
      \A receiver_2753 \in NODES:
        isPeerPair(sender_2755, receiver_2753)
          => hasPayloadMessages(payloadState, sender_2755, receiver_2753)
            /\ (getPayloadExchangeStateOrIdle(payloadExchangeState, sender_2755,
            receiver_2753))[
              "phase"
            ]
              = MessagesSent
            ~> hasPayloadAcks(payloadState, sender_2755, receiver_2753))

(*
  @type: (() => Bool);
*)
pending_messages_are_eventually_cleared ==
  protocol_fairness
    => (\A sender_2940 \in NODES:
      \A receiver_2938 \in NODES:
        isPeerPair(sender_2940, receiver_2938)
          => (\A id_2935 \in DOMAIN batch_init_helpers_MESSAGES:
            id_2935
              \in getMessageRecordIds(nodeState, sender_2940, receiver_2938)
              ~> ~(id_2935
                \in getMessageRecordIds(nodeState, sender_2940, receiver_2938))))

================================================================================
