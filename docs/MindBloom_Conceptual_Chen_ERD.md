# MindBloom — Conceptual ERD (Chen Notation)

---

## 1. Identity & Access

```mermaid
flowchart TB

USER[USER] --- U1([<u>user_id</u>]) & U2([full_name]) & U3([email]) & U4([phone]) & U5([password_hash]) & U6([type]) & U7([account_status]) & U8([created_at])
PARENT[PARENT] --- PA1([parent_type])
SPECIALIST[SPECIALIST] --- S1([bio]) & S2([years_experience]) & S3([consultation_fee]) & S4([verification_status]) & S5(((specialties))) & S6(((languages)))
PARTNER[PARTNER] --- PT1([business_name]) & PT2([business_type]) & PT3([commercial_reg_no]) & PT4([verification_status])
ADMIN[ADMIN]
ROLE[ROLE] --- R1([<u>role_id</u>]) & R2([name]) & R3([description])
PERMISSION[PERMISSION] --- PM1([<u>permission_id</u>]) & PM2([slug])
TAG[TAG] --- T1([<u>tag_id</u>]) & T2([name]) & T3([color])
VERIFICATION_REQUEST[VERIFICATION_REQUEST] --- V1([<u>request_id</u>]) & V2([status]) & V3([rejection_reason]) & V4([submitted_at]) & V5([reviewed_at]) & V6(((documents)))
AUDIT_LOG[AUDIT_LOG] --- A1([<u>log_id</u>]) & A2([action]) & A3([target_type]) & A4([target_id]) & A5([created_at])

USER --- ISA_U((d))
ISA_U --- PARENT & SPECIALIST & PARTNER & ADMIN

ROLE ---|1| R_RO_AD{assigned_to}
R_RO_AD ---|M| ADMIN
ROLE ---|M| R_RO_PE{grants}
R_RO_PE ---|N| PERMISSION
PARENT ---|M| R_PA_TA{badged_with}
R_PA_TA ---|N| TAG
USER ---|1| R_US_VR{submits}
R_US_VR ---|M| VERIFICATION_REQUEST
ADMIN ---|1| R_AD_VR{reviews}
R_AD_VR ---|M| VERIFICATION_REQUEST
USER ---|1| R_US_AL{performs}
R_US_AL ---|M| AUDIT_LOG

classDef entity fill:#ffffff,stroke:#000000,stroke-width:3px
class USER,PARENT,SPECIALIST,PARTNER,ADMIN,ROLE,PERMISSION,TAG,VERIFICATION_REQUEST,AUDIT_LOG entity
```

---

## 2. Child & Learning

```mermaid
flowchart TB

CHILD[CHILD] --- C1([<u>child_id</u>]) & C2([full_name]) & C3([birth_date]) & C4([gender]) & C5([photo]) & C6([age]):::derived
MILESTONE[MILESTONE] --- M1([<u>milestone_id</u>]) & M2([domain]) & M3([age_band]) & M4([title])
BEHAVIOR_OBSERVATION[BEHAVIOR_OBSERVATION] --- O1([<u>observation_id</u>]) & O2([notes]) & O3([category]) & O4([observed_at])
CONTENT_ITEM[CONTENT_ITEM] --- CI1([<u>content_id</u>]) & CI2([content_type]) & CI3([title]) & CI4([age_range]) & CI5([status]) & CI6(((topics)))
ASSESSMENT[ASSESSMENT] --- AS1([<u>assessment_id</u>]) & AS2([title]) & AS3([age_range]) & AS4([status]) & AS5(((questions)))
ASSESSMENT_RESULT[ASSESSMENT_RESULT] --- AR1([<u>result_id</u>]) & AR2([score]) & AR3([risk_level]) & AR4([completed_at]) & AR5(((answers)))
GAME[GAME] --- G1([<u>game_id</u>]) & G2([title]) & G3([target_skill]) & G4([status]) & G5(((score_rules)))
GAME_SESSION[GAME_SESSION] --- GS1([<u>session_id</u>]) & GS2([status]) & GS3([score]) & GS4([scheduled_for]) & GS5([started_at]) & GS6([ended_at])
ACTIVITY[ACTIVITY] --- AC1([<u>activity_id</u>]) & AC2([title]) & AC3([category]) & AC4([instructions]) & AC5([duration]) & AC6(((media)))
ACTIVITY_ASSIGNMENT[ACTIVITY_ASSIGNMENT] --- AA1([<u>assignment_id</u>]) & AA2([source]) & AA3([frequency]) & AA4([due_date]) & AA5([status]) & AA6([completed_at])

PARENT[PARENT]
SPECIALIST[SPECIALIST]
ADMIN[ADMIN]
TRIAGE_RESULT[TRIAGE_RESULT]

PARENT ---|1| R_PA_CH{owns}
R_PA_CH ---|M| CHILD
CHILD ---|M| R_CH_MI{achieves}
R_CH_MI ---|N| MILESTONE
R_CH_MI --- RA1([status]) & RA2([achieved_at])
CHILD ---|1| R_CH_OB{has}
R_CH_OB ---|M| BEHAVIOR_OBSERVATION
PARENT ---|1| R_PA_OB{records}
R_PA_OB ---|M| BEHAVIOR_OBSERVATION
ADMIN ---|1| R_AD_CI{publishes}
R_AD_CI ---|M| CONTENT_ITEM

ASSESSMENT ---|1| R_AS_AR{produces}
R_AS_AR ---|M| ASSESSMENT_RESULT
CHILD ---|1| R_CH_AR{takes}
R_CH_AR ---|M| ASSESSMENT_RESULT

GAME ---|1| R_GA_GS{generates}
R_GA_GS ---|M| GAME_SESSION
CHILD ---|1| R_CH_GS{plays}
R_CH_GS ---|M| GAME_SESSION
TRIAGE_RESULT ---|1| R_TR_GS{schedules}
R_TR_GS ---|M| GAME_SESSION

ACTIVITY ---|1| R_AC_AA{assigned_as}
R_AC_AA ---|M| ACTIVITY_ASSIGNMENT
CHILD ---|1| R_CH_AA{receives}
R_CH_AA ---|M| ACTIVITY_ASSIGNMENT
SPECIALIST ---|1| R_SP_AA{assigns}
R_SP_AA ---|M| ACTIVITY_ASSIGNMENT
TRIAGE_RESULT ---|1| R_TR_AA{triggers}
R_TR_AA ---|M| ACTIVITY_ASSIGNMENT

classDef entity fill:#ffffff,stroke:#000000,stroke-width:3px
classDef derived stroke-dasharray:5 5
class CHILD,MILESTONE,BEHAVIOR_OBSERVATION,CONTENT_ITEM,ASSESSMENT,ASSESSMENT_RESULT,GAME,GAME_SESSION,ACTIVITY,ACTIVITY_ASSIGNMENT,PARENT,SPECIALIST,ADMIN,TRIAGE_RESULT entity
```

---

## 3. Booking, Consent & Clinical

```mermaid
flowchart TB

AVAILABILITY_SLOT[AVAILABILITY_SLOT] --- SL1([<u>slot_id</u>]) & SL2([start_time]) & SL3([end_time]) & SL4([status]) & SL5([locked_until])
APPOINTMENT[APPOINTMENT] --- AP1([<u>appointment_id</u>]) & AP2([status]) & AP3([consultation_type]) & AP4([jitsi_room]) & AP5([created_at]) & AP6([completed_at])
CONSENT[CONSENT] --- CO1([<u>consent_id</u>]) & CO2([status]) & CO3([granted_at]) & CO4([revoked_at])
CLINICAL_NOTE[CLINICAL_NOTE] --- CN1([<u>note_id</u>]) & CN2([note]) & CN3([recommendation]) & CN4([created_at])
SPECIALIST_REVIEW[SPECIALIST_REVIEW] --- RV1([<u>review_id</u>]) & RV2([rating]) & RV3([comment]) & RV4([created_at])

SPECIALIST[SPECIALIST]
PARENT[PARENT]
CHILD[CHILD]

SPECIALIST ---|1| R_SP_SL{defines}
R_SP_SL ---|M| AVAILABILITY_SLOT
AVAILABILITY_SLOT ---|1| R_SL_AP{booked_as}
R_SL_AP ---|0..1| APPOINTMENT
PARENT ---|1| R_PA_AP{books}
R_PA_AP ---|M| APPOINTMENT
CHILD ---|1| R_CH_AP{attends}
R_CH_AP ---|M| APPOINTMENT
SPECIALIST ---|1| R_SP_AP{conducts}
R_SP_AP ---|M| APPOINTMENT

CHILD ---|1| R_CH_CO{shares}
R_CH_CO ---|M| CONSENT
SPECIALIST ---|1| R_SP_CO{granted_to}
R_SP_CO ---|M| CONSENT
APPOINTMENT ---|1| R_AP_CO{requested_during}
R_AP_CO ---|M| CONSENT

APPOINTMENT ---|1| R_AP_CN{documented_in}
R_AP_CN ---|M| CLINICAL_NOTE
SPECIALIST ---|1| R_SP_CN{writes}
R_SP_CN ---|M| CLINICAL_NOTE
CHILD ---|1| R_CH_CN{subject_of}
R_CH_CN ---|M| CLINICAL_NOTE

APPOINTMENT ---|1| R_AP_RV{reviewed_in}
R_AP_RV ---|0..1| SPECIALIST_REVIEW
PARENT ---|1| R_PA_RV{writes}
R_PA_RV ---|M| SPECIALIST_REVIEW
SPECIALIST ---|1| R_SP_RV{receives}
R_SP_RV ---|M| SPECIALIST_REVIEW

classDef entity fill:#ffffff,stroke:#000000,stroke-width:3px
class AVAILABILITY_SLOT,APPOINTMENT,CONSENT,CLINICAL_NOTE,SPECIALIST_REVIEW,SPECIALIST,PARENT,CHILD entity
```

---

## 4. AI Triage, Calendar & Notifications

```mermaid
flowchart TB

CHAT_CONVERSATION[CHAT_CONVERSATION] --- CV1([<u>conversation_id</u>]) & CV2([started_at]) & CV3([ended_at]) & CV4(((messages)))
TRIAGE_RESULT[TRIAGE_RESULT] --- TR1([<u>triage_id</u>]) & TR2([risk_level]) & TR3([concern_category]) & TR4([summary]) & TR5([recommendation]) & TR6([low_confidence]) & TR7([created_at])
MEDICAL_DOCUMENT[MEDICAL_DOCUMENT] --- MD1([<u>document_id</u>]) & MD2([title]) & MD3([source_organization]) & MD4([publication_date]) & MD5([processing_status]) & MD6(((topics)))
CALENDAR_EVENT[CALENDAR_EVENT] --- E1([<u>event_id</u>]) & E2([event_type]) & E3([title]) & E4([start_time]) & E5([end_time]) & E6([status]) & E7([snoozed_until])
NOTIFICATION[NOTIFICATION] --- N1([<u>notification_id</u>]) & N2([notification_type]) & N3([channel]) & N4([title]) & N5([message]) & N6([status]) & N7([scheduled_at]) & N8([sent_at])

PARENT[PARENT]
CHILD[CHILD]
ADMIN[ADMIN]
USER[USER]
APPOINTMENT[APPOINTMENT]
ACTIVITY_ASSIGNMENT[ACTIVITY_ASSIGNMENT]
GAME_SESSION[GAME_SESSION]

PARENT ---|1| R_PA_CV{starts}
R_PA_CV ---|M| CHAT_CONVERSATION
CHILD ---|1| R_CH_CV{is_about}
R_CH_CV ---|M| CHAT_CONVERSATION
CHAT_CONVERSATION ---|1| R_CV_TR{produces}
R_CV_TR ---|M| TRIAGE_RESULT
ADMIN ---|1| R_AD_MD{uploads}
R_AD_MD ---|M| MEDICAL_DOCUMENT

PARENT ---|1| R_PA_E{owns}
R_PA_E ---|M| CALENDAR_EVENT
APPOINTMENT ---|1| R_AP_E{appears_as}
R_AP_E ---|M| CALENDAR_EVENT
ACTIVITY_ASSIGNMENT ---|1| R_AA_E{scheduled_as}
R_AA_E ---|M| CALENDAR_EVENT
GAME_SESSION ---|1| R_GS_E{scheduled_as}
R_GS_E ---|M| CALENDAR_EVENT
CALENDAR_EVENT ---|1| R_E_N{triggers}
R_E_N ---|M| NOTIFICATION
USER ---|1| R_US_N{receives}
R_US_N ---|M| NOTIFICATION

classDef entity fill:#ffffff,stroke:#000000,stroke-width:3px
class CHAT_CONVERSATION,TRIAGE_RESULT,MEDICAL_DOCUMENT,CALENDAR_EVENT,NOTIFICATION,PARENT,CHILD,ADMIN,USER,APPOINTMENT,ACTIVITY_ASSIGNMENT,GAME_SESSION entity
```

---

## 5. Community & Moderation

```mermaid
flowchart TB

COMMUNITY_POST[COMMUNITY_POST] --- CP1([<u>post_id</u>]) & CP2([content]) & CP3([is_anonymous]) & CP4([status]) & CP5([created_at])
POST_COMMENT[POST_COMMENT] --- PC1([<u>comment_id</u>]) & PC2([content]) & PC3([created_at])
HASHTAG[HASHTAG] --- H1([<u>hashtag_id</u>]) & H2([name])
MODERATION_CASE[MODERATION_CASE] --- MC1([<u>case_id</u>]) & MC2([source]) & MC3([ai_class]) & MC4([ai_flag_reason]) & MC5([decision]) & MC6([strike_applied]) & MC7([decided_at])

USER[USER]
ADMIN[ADMIN]
PRODUCT_REVIEW[PRODUCT_REVIEW]

USER ---|1| R_US_CP{authors}
R_US_CP ---|M| COMMUNITY_POST
COMMUNITY_POST ---|1| R_CP_PC{has}
R_CP_PC ---|M| POST_COMMENT
USER ---|1| R_US_PC{writes}
R_US_PC ---|M| POST_COMMENT
COMMUNITY_POST ---|M| R_CP_H{tagged_with}
R_CP_H ---|N| HASHTAG
USER ---|M| R_US_CP2{reacts_to}
R_US_CP2 ---|N| COMMUNITY_POST
R_US_CP2 --- RX1([reaction_type])

COMMUNITY_POST ---|1| R_CP_MC{reviewed_in}
R_CP_MC ---|M| MODERATION_CASE
POST_COMMENT ---|1| R_PC_MC{reviewed_in}
R_PC_MC ---|M| MODERATION_CASE
PRODUCT_REVIEW ---|1| R_PR_MC{reviewed_in}
R_PR_MC ---|M| MODERATION_CASE
ADMIN ---|1| R_AD_MC{decides}
R_AD_MC ---|M| MODERATION_CASE

classDef entity fill:#ffffff,stroke:#000000,stroke-width:3px
class COMMUNITY_POST,POST_COMMENT,HASHTAG,MODERATION_CASE,USER,ADMIN,PRODUCT_REVIEW entity
```

---

## 6. Marketplace & Payments

```mermaid
flowchart TB

PRODUCT[PRODUCT] --- PR1([<u>product_id</u>]) & PR2([name]) & PR3([description]) & PR4([price]) & PR5([stock_quantity]) & PR6([category]) & PR7([status]) & PR8(((images)))
MARKETPLACE_ORDER[MARKETPLACE_ORDER] --- MO1([<u>order_id</u>]) & MO2([status]) & MO3([shipping_info]) & MO4([ordered_at]) & MO5([total_amount]):::derived
ORDER_ITEM[ORDER_ITEM] --- OI1([<u>order_item_id</u>]) & OI2([quantity]) & OI3([unit_price])
PRODUCT_REVIEW[PRODUCT_REVIEW] --- PV1([<u>product_review_id</u>]) & PV2([rating]) & PV3([comment]) & PV4([status]) & PV5([created_at])
PAYMENT[PAYMENT] --- PY1([<u>payment_id</u>]) & PY2([payment_type]) & PY3([amount]) & PY4([currency]) & PY5([status]) & PY6([created_at])
PAYOUT[PAYOUT] --- PO1([<u>payout_id</u>]) & PO2([gross_amount]) & PO3([commission_rate]) & PO4([commission_amount]) & PO5([net_amount]) & PO6([status]) & PO7([paid_at])
REFUND[REFUND] --- RF1([<u>refund_id</u>]) & RF2([reason]) & RF3([amount]) & RF4([status]) & RF5([processed_at])

PARTNER[PARTNER]
ADMIN[ADMIN]
PARENT[PARENT]
USER[USER]
APPOINTMENT[APPOINTMENT]

PARTNER ---|1| R_PT_PR{lists}
R_PT_PR ---|M| PRODUCT
ADMIN ---|M| R_AD_PR{approves}
R_AD_PR ---|N| PRODUCT
R_AD_PR --- RP1([decision]) & RP2([reason])

PARENT ---|1| R_PA_MO{places}
R_PA_MO ---|M| MARKETPLACE_ORDER
MARKETPLACE_ORDER ---|1| R_MO_OI{contains}
R_MO_OI ---|M| ORDER_ITEM
PRODUCT ---|1| R_PR_OI{purchased_as}
R_PR_OI ---|M| ORDER_ITEM
ORDER_ITEM ---|1| R_OI_PV{reviewed_in}
R_OI_PV ---|0..1| PRODUCT_REVIEW
PARENT ---|1| R_PA_PV{writes}
R_PA_PV ---|M| PRODUCT_REVIEW

PARENT ---|1| R_PA_PY{pays}
R_PA_PY ---|M| PAYMENT
APPOINTMENT ---|1| R_AP_PY{paid_by}
R_AP_PY ---|0..1| PAYMENT
MARKETPLACE_ORDER ---|1| R_MO_PY{paid_by}
R_MO_PY ---|0..1| PAYMENT
PAYMENT ---|1| R_PY_PO{settles_into}
R_PY_PO ---|M| PAYOUT
USER ---|1| R_US_PO{earns}
R_US_PO ---|M| PAYOUT
PAYMENT ---|1| R_PY_RF{refunded_by}
R_PY_RF ---|M| REFUND

classDef entity fill:#ffffff,stroke:#000000,stroke-width:3px
classDef derived stroke-dasharray:5 5
class PRODUCT,MARKETPLACE_ORDER,ORDER_ITEM,PRODUCT_REVIEW,PAYMENT,PAYOUT,REFUND,PARTNER,ADMIN,PARENT,USER,APPOINTMENT entity
```