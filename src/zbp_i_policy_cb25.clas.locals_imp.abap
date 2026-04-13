" --- 1. Global Buffer Class ---
CLASS lcl_buffer DEFINITION.
  PUBLIC SECTION.
    CLASS-DATA: mt_policy_create TYPE TABLE OF zpolicy_cb25,
                mt_policy_update TYPE TABLE OF zpolicy_cb25,
                mt_policy_delete TYPE TABLE OF zpolicy_cb25.
ENDCLASS.

" --- 2. Behavior Handler Class ---
CLASS lhc_Policy DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Policy RESULT result.
    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE Policy.
    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE Policy.
    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE Policy.
    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK Policy.
ENDCLASS.

CLASS lhc_Policy IMPLEMENTATION.
  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD create.
    LOOP AT entities INTO DATA(ls_entity).
      DATA(ls_db_record) = CORRESPONDING zpolicy_cb25( ls_entity MAPPING FROM ENTITY ).
      GET TIME STAMP FIELD ls_db_record-created_at.
      ls_db_record-created_by = sy-uname.

      " ADD TO BUFFER (Do not write to DB here!)
      APPEND ls_db_record TO lcl_buffer=>mt_policy_create.

      " Tell framework creation was registered
      INSERT VALUE #( %cid = ls_entity-%cid
                      PolicyId = ls_entity-PolicyId ) INTO TABLE mapped-policy.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    SELECT * FROM zpolicy_cb25 FOR ALL ENTRIES IN @entities WHERE policy_id = @entities-PolicyId INTO TABLE @DATA(lt_existing).
    LOOP AT entities INTO DATA(ls_entity).
      READ TABLE lt_existing INTO DATA(ls_db_record) WITH KEY policy_id = ls_entity-PolicyId.
      IF sy-subrc = 0.
        IF ls_entity-%control-CustomerName = if_abap_behv=>mk-on.
          ls_db_record-customer_name = ls_entity-CustomerName.
        ENDIF.
        IF ls_entity-%control-PolicyType = if_abap_behv=>mk-on.
          ls_db_record-policy_type = ls_entity-PolicyType.
        ENDIF.
        IF ls_entity-%control-PremiumAmount = if_abap_behv=>mk-on.
          ls_db_record-premium_amount = ls_entity-PremiumAmount.
        ENDIF.
        IF ls_entity-%control-Status = if_abap_behv=>mk-on.
          ls_db_record-status = ls_entity-Status.
        ENDIF.
        GET TIME STAMP FIELD ls_db_record-last_changed_at.
        ls_db_record-last_changed_by = sy-uname.

        " ADD TO BUFFER
        APPEND ls_db_record TO lcl_buffer=>mt_policy_update.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys INTO DATA(ls_key).
      DATA(ls_delete) = VALUE zpolicy_cb25( policy_id = ls_key-PolicyId ).
      APPEND ls_delete TO lcl_buffer=>mt_policy_delete.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

" --- 3. Behavior Saver Class (Where DB updates actually happen) ---
CLASS lsc_ZBP_I_POLICY_CB25 DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS finalize REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
ENDCLASS.

CLASS lsc_ZBP_I_POLICY_CB25 IMPLEMENTATION.
  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
    " ACTUAL DATABASE WRITES HAPPEN HERE
    IF lcl_buffer=>mt_policy_create IS NOT INITIAL.
      INSERT zpolicy_cb25 FROM TABLE @lcl_buffer=>mt_policy_create.
    ENDIF.

    IF lcl_buffer=>mt_policy_update IS NOT INITIAL.
      UPDATE zpolicy_cb25 FROM TABLE @lcl_buffer=>mt_policy_update.
    ENDIF.

    IF lcl_buffer=>mt_policy_delete IS NOT INITIAL.
      LOOP AT lcl_buffer=>mt_policy_delete INTO DATA(ls_delete).
        DELETE FROM zpolicy_cb25 WHERE policy_id = @ls_delete-policy_id.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD cleanup.
    " Clear buffers after saving
    CLEAR: lcl_buffer=>mt_policy_create,
           lcl_buffer=>mt_policy_update,
           lcl_buffer=>mt_policy_delete.
  ENDMETHOD.
ENDCLASS.

" --- 4. Claim Handler Class (Empty Shells) ---
CLASS lhc_Claim DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS update FOR MODIFY IMPORTING entities FOR UPDATE Claim.
    METHODS delete FOR MODIFY IMPORTING keys FOR DELETE Claim.
ENDCLASS.
CLASS lhc_Claim IMPLEMENTATION.
  METHOD update. ENDMETHOD.
  METHOD delete. ENDMETHOD.
ENDCLASS.
