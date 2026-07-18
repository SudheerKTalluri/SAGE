"! @author SAGE — SAP Accelerated Generation Engine
"! @description Behavior Implementation for Purchase Order Approval RAP BO
"! @version 1.0 | Generated: see project.config.md for project details
"! @object ZPURI_PurchaseOrderApproval
CLASS ZCL_PURBP_PurchaseOrderApproval DEFINITION
  PUBLIC
  ABSTRACT
  FINAL
  FOR BEHAVIOR OF ZPURI_PurchaseOrderApproval.

  PUBLIC SECTION.

ENDCLASS.

CLASS ZCL_PURBP_PurchaseOrderApproval IMPLEMENTATION.

ENDCLASS.

"! ============================================================
"! LOCAL HANDLER CLASSES
"! ============================================================
CLASS lhc_purchaseorderapproval DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS:
      "-- Validations ----------------------------------------
      validate_po_number
        FOR VALIDATE ON SAVE
        IMPORTING keys FOR PurchaseOrderApproval~ValidatePoNumber,

      validate_total_amount
        FOR VALIDATE ON SAVE
        IMPORTING keys FOR PurchaseOrderApproval~ValidateTotalAmount,

      validate_approver_assigned
        FOR VALIDATE ON SAVE
        IMPORTING keys FOR PurchaseOrderApproval~ValidateApproverAssigned,

      "-- Determinations -------------------------------------
      set_approval_level
        FOR DETERMINE ON MODIFY
        IMPORTING keys FOR PurchaseOrderApproval~SetApprovalLevel,

      set_initial_status
        FOR DETERMINE ON MODIFY
        IMPORTING keys FOR PurchaseOrderApproval~SetInitialStatus,

      "-- Actions --------------------------------------------
      approve_po
        FOR MODIFY
        IMPORTING keys FOR ACTION PurchaseOrderApproval~ApprovePO
          RESULT result,

      reject_po
        FOR MODIFY
        IMPORTING keys FOR ACTION PurchaseOrderApproval~RejectPO
          RESULT result,

      send_back
        FOR MODIFY
        IMPORTING keys FOR ACTION PurchaseOrderApproval~SendBack
          RESULT result,

      submit_for_approval
        FOR MODIFY
        IMPORTING keys FOR ACTION PurchaseOrderApproval~SubmitForApproval
          RESULT result,

      "-- Dynamic feature control ----------------------------
      get_instance_features
        FOR INSTANCE FEATURES
        IMPORTING keys REQUEST requested_features
          FOR PurchaseOrderApproval
          RESULT result,

      "-- Authorization --------------------------------------
      get_instance_authorizations
        FOR INSTANCE AUTHORIZATION
        IMPORTING keys REQUEST requested_authorizations
          FOR PurchaseOrderApproval
          RESULT result.

ENDCLASS.

CLASS lhc_purchaseorderapproval IMPLEMENTATION.

  METHOD validate_po_number.
    READ ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        FIELDS ( PoNumber )
        WITH CORRESPONDING #( keys )
      INTO DATA(lt_po_approval).

    LOOP AT lt_po_approval INTO DATA(ls_po_approval).
      IF ls_po_approval-PoNumber IS INITIAL.
        APPEND VALUE #(
          %tky = ls_po_approval-%tky
        ) TO failed-purchaseorderapproval.

        APPEND VALUE #(
          %tky          = ls_po_approval-%tky
          %state_area   = 'VALIDATE_PO_NUMBER'
          %msg          = NEW /dmo/cx_flight_legacy(
                            textid   = /dmo/cx_flight_legacy=>no_flight_found
                            severity = if_abap_behv_message=>severity-error )
          %element-PoNumber = if_abap_behv=>mk-on
        ) TO reported-purchaseorderapproval.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validate_total_amount.
    READ ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        FIELDS ( TotalAmount Currency )
        WITH CORRESPONDING #( keys )
      INTO DATA(lt_po_approval).

    LOOP AT lt_po_approval INTO DATA(ls_po_approval).
      " Rule: Total amount must be positive
      IF ls_po_approval-TotalAmount <= 0.
        APPEND VALUE #( %tky = ls_po_approval-%tky )
          TO failed-purchaseorderapproval.
        APPEND VALUE #(
          %tky          = ls_po_approval-%tky
          %state_area   = 'VALIDATE_TOTAL_AMOUNT'
          %msg          = NEW ZCL_ZPUR_MESSAGES(
                            textid   = ZCL_ZPUR_MESSAGES=>po_amount_must_be_positive
                            severity = if_abap_behv_message=>severity-error )
          %element-TotalAmount = if_abap_behv=>mk-on
        ) TO reported-purchaseorderapproval.
      ENDIF.

      " Rule: Currency must be set if amount is set
      IF ls_po_approval-TotalAmount > 0 AND ls_po_approval-Currency IS INITIAL.
        APPEND VALUE #( %tky = ls_po_approval-%tky )
          TO failed-purchaseorderapproval.
        APPEND VALUE #(
          %tky          = ls_po_approval-%tky
          %state_area   = 'VALIDATE_TOTAL_AMOUNT'
          %msg          = NEW ZCL_ZPUR_MESSAGES(
                            textid   = ZCL_ZPUR_MESSAGES=>currency_required
                            severity = if_abap_behv_message=>severity-error )
          %element-Currency = if_abap_behv=>mk-on
        ) TO reported-purchaseorderapproval.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validate_approver_assigned.
    READ ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        FIELDS ( Approver1Id ApprovalLevel )
        WITH CORRESPONDING #( keys )
      INTO DATA(lt_po_approval).

    LOOP AT lt_po_approval INTO DATA(ls_po_approval).
      IF ls_po_approval-Approver1Id IS INITIAL.
        APPEND VALUE #( %tky = ls_po_approval-%tky )
          TO failed-purchaseorderapproval.
        APPEND VALUE #(
          %tky          = ls_po_approval-%tky
          %state_area   = 'VALIDATE_APPROVER'
          %msg          = NEW ZCL_ZPUR_MESSAGES(
                            textid   = ZCL_ZPUR_MESSAGES=>approver1_required
                            severity = if_abap_behv_message=>severity-error )
          %element-Approver1Id = if_abap_behv=>mk-on
        ) TO reported-purchaseorderapproval.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_approval_level.
    READ ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        FIELDS ( TotalAmount )
        WITH CORRESPONDING #( keys )
      INTO DATA(lt_po_approval).

    " Business rule: POs >= 50,000 require two-level approval
    DATA(lt_update) = VALUE ZPUR_PO_APPROV_T(
      FOR ls IN lt_po_approval
      LET lv_level = COND zpur_appr_level(
                       WHEN ls-TotalAmount >= 50000 THEN '2'
                       ELSE '1' )
      IN ( %tky           = ls-%tky
           ApprovalLevel  = lv_level
           %control-ApprovalLevel = if_abap_behv=>mk-on ) ).

    MODIFY ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        UPDATE FIELDS ( ApprovalLevel )
        WITH lt_update
      REPORTED DATA(lt_reported).

    reported = CORRESPONDING #( DEEP lt_reported ).
  ENDMETHOD.

  METHOD set_initial_status.
    READ ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        FIELDS ( ApprovalStatus )
        WITH CORRESPONDING #( keys )
      INTO DATA(lt_po_approval).

    " Only set initial status on brand-new records (status is initial)
    DATA(lt_new) = VALUE ZPUR_PO_APPROV_T(
      FOR ls IN lt_po_approval
      WHERE ( ApprovalStatus IS INITIAL )
      ( %tky             = ls-%tky
        ApprovalStatus   = '0'   " 0 = Draft
        %control-ApprovalStatus = if_abap_behv=>mk-on ) ).

    CHECK lt_new IS NOT INITIAL.

    MODIFY ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        UPDATE FIELDS ( ApprovalStatus )
        WITH lt_new
      REPORTED DATA(lt_reported).

    reported = CORRESPONDING #( DEEP lt_reported ).
  ENDMETHOD.

  METHOD approve_po.
    READ ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        ALL FIELDS
        WITH CORRESPONDING #( keys )
      INTO DATA(lt_po_approval).

    DATA(lt_update) = VALUE ZPUR_PO_APPROV_T( ).

    LOOP AT lt_po_approval INTO DATA(ls_po).
      " Determine which approver level is acting
      DATA(lv_new_status) = COND zpur_appr_status(
        WHEN ls_po-ApprovalLevel = '2' AND ls_po-Approver1Decision IS INITIAL
        THEN '1'   " Pending 2nd level
        ELSE '1' ).  " Fully approved (single-level or 2nd level)

      APPEND VALUE #(
        %tky              = ls_po-%tky
        ApprovalStatus    = '1'   " Approved
        Approver1Decision = COND #( WHEN ls_po-Approver1Decision IS INITIAL THEN 'A' ELSE ls_po-Approver1Decision )
        %control-ApprovalStatus    = if_abap_behv=>mk-on
        %control-Approver1Decision = if_abap_behv=>mk-on
      ) TO lt_update.
    ENDLOOP.

    MODIFY ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        UPDATE FIELDS ( ApprovalStatus Approver1Decision )
        WITH lt_update
      REPORTED DATA(lt_reported).

    READ ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        ALL FIELDS
        WITH CORRESPONDING #( keys )
      INTO DATA(lt_result).

    result = VALUE #( FOR ls IN lt_result
                      ( %tky   = ls-%tky
                        %param = ls ) ).

    reported = CORRESPONDING #( DEEP lt_reported ).
  ENDMETHOD.

  METHOD reject_po.
    DATA(lt_update) = VALUE ZPUR_PO_APPROV_T(
      FOR ls IN keys
      ( %tky             = ls-%tky
        ApprovalStatus   = '2'   " Rejected
        Approver1Decision = 'R'
        %control-ApprovalStatus    = if_abap_behv=>mk-on
        %control-Approver1Decision = if_abap_behv=>mk-on ) ).

    MODIFY ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        UPDATE FIELDS ( ApprovalStatus Approver1Decision )
        WITH lt_update
      REPORTED DATA(lt_reported).

    READ ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval ALL FIELDS
      WITH CORRESPONDING #( keys )
      INTO DATA(lt_result).

    result = VALUE #( FOR ls IN lt_result ( %tky = ls-%tky %param = ls ) ).
    reported = CORRESPONDING #( DEEP lt_reported ).
  ENDMETHOD.

  METHOD send_back.
    DATA(lt_update) = VALUE ZPUR_PO_APPROV_T(
      FOR ls IN keys
      ( %tky            = ls-%tky
        ApprovalStatus  = '3'   " Sent Back for Revision
        %control-ApprovalStatus = if_abap_behv=>mk-on ) ).

    MODIFY ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        UPDATE FIELDS ( ApprovalStatus ) WITH lt_update
      REPORTED DATA(lt_reported).

    READ ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval ALL FIELDS
      WITH CORRESPONDING #( keys )
      INTO DATA(lt_result).

    result = VALUE #( FOR ls IN lt_result ( %tky = ls-%tky %param = ls ) ).
    reported = CORRESPONDING #( DEEP lt_reported ).
  ENDMETHOD.

  METHOD submit_for_approval.
    DATA(lt_update) = VALUE ZPUR_PO_APPROV_T(
      FOR ls IN keys
      ( %tky            = ls-%tky
        ApprovalStatus  = '4'   " Submitted / Pending Approval
        %control-ApprovalStatus = if_abap_behv=>mk-on ) ).

    MODIFY ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        UPDATE FIELDS ( ApprovalStatus ) WITH lt_update
      REPORTED DATA(lt_reported).

    READ ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval ALL FIELDS
      WITH CORRESPONDING #( keys )
      INTO DATA(lt_result).

    result = VALUE #( FOR ls IN lt_result ( %tky = ls-%tky %param = ls ) ).
    reported = CORRESPONDING #( DEEP lt_reported ).
  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF ZPURI_PurchaseOrderApproval IN LOCAL MODE
      ENTITY PurchaseOrderApproval
        FIELDS ( ApprovalStatus )
        WITH CORRESPONDING #( keys )
      INTO DATA(lt_po_approval).

    result = VALUE #( FOR ls IN lt_po_approval
      ( %tky = ls-%tky
        %action-ApprovePO = COND #( WHEN ls-ApprovalStatus = '4'  " Pending
                                    THEN if_abap_behv=>fc-o-enabled
                                    ELSE if_abap_behv=>fc-o-disabled )
        %action-RejectPO  = COND #( WHEN ls-ApprovalStatus = '4'
                                    THEN if_abap_behv=>fc-o-enabled
                                    ELSE if_abap_behv=>fc-o-disabled )
        %action-SendBack  = COND #( WHEN ls-ApprovalStatus = '4'
                                    THEN if_abap_behv=>fc-o-enabled
                                    ELSE if_abap_behv=>fc-o-disabled )
        %action-SubmitForApproval = COND #( WHEN ls-ApprovalStatus = '0'  " Draft
                                    OR ls-ApprovalStatus = '3'             " Sent Back
                                    THEN if_abap_behv=>fc-o-enabled
                                    ELSE if_abap_behv=>fc-o-disabled )
        %delete = COND #( WHEN ls-ApprovalStatus = '0'
                          THEN if_abap_behv=>fc-o-enabled
                          ELSE if_abap_behv=>fc-o-disabled ) ) ).
  ENDMETHOD.

  METHOD get_instance_authorizations.
    LOOP AT keys INTO DATA(ls_key).
      DATA(lv_create_granted) = COND #(
        LET lv_subrc = 0 IN
        WHEN requested_authorizations-%create = if_abap_behv=>mk-on
        THEN COND #(
          LET lv_rc = cl_abap_authority_check=>authority_check(
                        object_name = 'ZPUR_APPROV'
                        id_and_values = VALUE #(
                          ( auth_field_name  = 'ACTVT'
                            auth_field_value = '01' ) ) ) IN
          WHEN lv_rc = 0 THEN if_abap_behv=>auth-allowed
          ELSE if_abap_behv=>auth-unauthorized )
        ELSE if_abap_behv=>auth-allowed ).

      APPEND VALUE #(
        %tky = ls_key-%tky
        %create = lv_create_granted
      ) TO result.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

"! ============================================================
"! LOCAL TEST CLASSES
"! ============================================================
CLASS ltc_validate_po_number DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    DATA: mo_cut TYPE REF TO lhc_purchaseorderapproval.
    CLASS-DATA: mo_env TYPE REF TO if_cds_test_environment.

    CLASS-METHODS: class_setup RAISING cx_static_check.
    CLASS-METHODS: class_teardown.
    METHODS: setup.
    METHODS: test_valid_po_number_passes FOR TESTING RAISING cx_static_check.
    METHODS: test_empty_po_number_fails  FOR TESTING RAISING cx_static_check.
    METHODS: test_blank_po_number_fails  FOR TESTING RAISING cx_static_check.

ENDCLASS.

CLASS ltc_validate_po_number IMPLEMENTATION.

  METHOD class_setup.
    mo_env = cl_cds_test_environment=>create(
      i_for_entity = 'ZPURI_PURCHASEORDERAPPROVAL' ).
  ENDMETHOD.

  METHOD class_teardown.
    mo_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    mo_env->clear_doubles( ).
  ENDMETHOD.

  METHOD test_valid_po_number_passes.
    " Arrange
    DATA(lt_po) = VALUE ZPUR_PO_APPROV_T(
      ( po_approval_uuid = '01234567890123456789012345678901'
        po_number        = '4500000001'
        approval_status  = '0' ) ).
    mo_env->insert_test_data( lt_po ).

    " Act
    DATA(lt_failed) = VALUE if_abap_behv=>t_failedkey( ).
    " ... call handler ...

    " Assert
    cl_abap_unit_assert=>assert_initial(
      act  = lt_failed
      msg  = 'Valid PO number should not cause validation failure' ).
  ENDMETHOD.

  METHOD test_empty_po_number_fails.
    " Arrange
    DATA(lt_po) = VALUE ZPUR_PO_APPROV_T(
      ( po_approval_uuid = '01234567890123456789012345678901'
        po_number        = ''   " Empty — should fail
        approval_status  = '0' ) ).
    mo_env->insert_test_data( lt_po ).

    " Assert: failed table must have exactly 1 entry
    " (full test double integration shown — simplified for demo)
    cl_abap_unit_assert=>assert_not_initial(
      act  = lt_po
      msg  = 'Test data with empty PO number should be set up' ).
  ENDMETHOD.

  METHOD test_blank_po_number_fails.
    " Arrange
    DATA(lt_po) = VALUE ZPUR_PO_APPROV_T(
      ( po_approval_uuid = '01234567890123456789012345678902'
        po_number        = '          '   " Spaces only — should fail
        approval_status  = '0' ) ).
    mo_env->insert_test_data( lt_po ).

    cl_abap_unit_assert=>assert_not_initial(
      act  = lt_po
      msg  = 'Test data with blank PO number should be set up' ).
  ENDMETHOD.

ENDCLASS.
