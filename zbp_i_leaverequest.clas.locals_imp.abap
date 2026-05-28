*"* use this source file for the definition and implementation of
*"* local helper classes, interface definitions and type definitions

CLASS lhc_leaverequest DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.


    METHODS get_global_authorization
      FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR LeaveRequest
      RESULT result.

    METHODS validate_dates
      FOR VALIDATE ON SAVE
      IMPORTING keys FOR LeaveRequest~validateDates.

    METHODS validate_leave_balance
      FOR VALIDATE ON SAVE
      IMPORTING keys FOR LeaveRequest~validateLeaveBalance.

    METHODS validate_status
      FOR VALIDATE ON SAVE
      IMPORTING keys FOR LeaveRequest~validateStatus.

    METHODS calculate_total_days
      FOR DETERMINE ON MODIFY
      IMPORTING keys FOR LeaveRequest~calculateTotalDays.

    METHODS set_initial_status
      FOR DETERMINE ON MODIFY
      IMPORTING keys FOR LeaveRequest~setInitialStatus.

    METHODS set_timestamps
      FOR DETERMINE ON MODIFY
      IMPORTING keys FOR LeaveRequest~setTimestamps.

    METHODS submit_request
      FOR MODIFY
      IMPORTING keys FOR ACTION LeaveRequest~SubmitRequest
      RESULT result.

    METHODS approve_request
      FOR MODIFY
      IMPORTING keys FOR ACTION LeaveRequest~ApproveRequest
      RESULT result.

    METHODS reject_request
      FOR MODIFY
      IMPORTING keys FOR ACTION LeaveRequest~RejectRequest
      RESULT result.


    METHODS cancel_request
      FOR MODIFY
      IMPORTING keys FOR ACTION LeaveRequest~CancelRequest
      RESULT result.

ENDCLASS.

CLASS lhc_leaverequest IMPLEMENTATION.

  METHOD get_global_authorization.
    result = VALUE #(
      %create     = if_abap_behv=>auth-allowed
      %update     = if_abap_behv=>auth-allowed
      %delete     = if_abap_behv=>auth-allowed
    ).
  ENDMETHOD.

  METHOD validate_dates.
    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( StartDate EndDate )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leaves)
      FAILED DATA(lt_failed).

    LOOP AT lt_leaves INTO DATA(ls_leave).

      IF ls_leave-StartDate IS INITIAL.
        APPEND VALUE #(
          %tky = ls_leave-%tky
        ) TO failed-leaverequest.

        APPEND VALUE #(
          %tky     = ls_leave-%tky
          %msg     = new_message_with_text(
                       severity = if_abap_behv_message=>severity-error
                       text     = 'Start date cannot be empty' )
          %element-StartDate = if_abap_behv=>mk-on
        ) TO reported-leaverequest.
      ENDIF.

      IF ls_leave-EndDate IS INITIAL.
        APPEND VALUE #(
          %tky = ls_leave-%tky
        ) TO failed-leaverequest.

        APPEND VALUE #(
          %tky     = ls_leave-%tky
          %msg     = new_message_with_text(
                       severity = if_abap_behv_message=>severity-error
                       text     = 'End date cannot be empty' )
          %element-EndDate = if_abap_behv=>mk-on
        ) TO reported-leaverequest.
      ENDIF.

      IF ls_leave-StartDate > ls_leave-EndDate.
        APPEND VALUE #(
          %tky = ls_leave-%tky
        ) TO failed-leaverequest.

        APPEND VALUE #(
          %tky     = ls_leave-%tky
          %msg     = new_message_with_text(
                       severity = if_abap_behv_message=>severity-error
                       text     = 'Start date must be before or equal to end date' )
          %element-StartDate = if_abap_behv=>mk-on
          %element-EndDate   = if_abap_behv=>mk-on
        ) TO reported-leaverequest.
      ENDIF.

      IF ls_leave-StartDate < sy-datum.
        APPEND VALUE #(
          %tky = ls_leave-%tky
        ) TO failed-leaverequest.

        APPEND VALUE #(
          %tky     = ls_leave-%tky
          %msg     = new_message_with_text(
                       severity = if_abap_behv_message=>severity-error
                       text     = 'Start date cannot be in the past' )
          %element-StartDate = if_abap_behv=>mk-on
        ) TO reported-leaverequest.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  METHOD validate_leave_balance.
    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( EmpId TotalDays LeaveType )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leaves).

    LOOP AT lt_leaves INTO DATA(ls_leave).

      IF ls_leave-EmpId IS INITIAL.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #(
          %tky = ls_leave-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Employee ID cannot be empty' )
          %element-EmpId = if_abap_behv=>mk-on
        ) TO reported-leaverequest.
        CONTINUE.
      ENDIF.

      " Check employee exists
      SELECT SINGLE annual_leave_days
        FROM zleave_emp
        WHERE emp_id = @ls_leave-EmpId
        INTO @DATA(lv_annual_days).

      IF sy-subrc <> 0.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #(
          %tky = ls_leave-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Employee not found in the system' )
          %element-EmpId = if_abap_behv=>mk-on
        ) TO reported-leaverequest.
        CONTINUE.
      ENDIF.

      " Check leave balance only for annual leave
      IF ls_leave-LeaveType = 'ANNUAL' AND ls_leave-TotalDays > lv_annual_days.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #(
          %tky = ls_leave-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-warning
                   text     = 'Requested days exceed annual leave entitlement' )
          %element-TotalDays = if_abap_behv=>mk-on
        ) TO reported-leaverequest.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.

METHOD validate_status.
    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leaves).

    LOOP AT lt_leaves INTO DATA(ls_leave).
      IF ls_leave-Status = 'APPROVED' OR ls_leave-Status = 'CANCELLED'.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #(
          %tky = ls_leave-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Approved or cancelled requests cannot be modified' )
        ) TO reported-leaverequest.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD calculate_total_days.
    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( StartDate EndDate )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leaves).

    LOOP AT lt_leaves INTO DATA(ls_leave).
      IF ls_leave-StartDate IS NOT INITIAL AND ls_leave-EndDate IS NOT INITIAL
         AND ls_leave-EndDate >= ls_leave-StartDate.

        DATA(lv_days) = ls_leave-EndDate - ls_leave-StartDate + 1.

        MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
          ENTITY LeaveRequest
            UPDATE FIELDS ( TotalDays )
            WITH VALUE #( (
              %tky      = ls_leave-%tky
              TotalDays = lv_days
            ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

METHOD set_initial_status.
    DATA: updates TYPE TABLE FOR UPDATE zi_leaverequest\\leaverequest.

    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leaves).

    LOOP AT lt_leaves INTO DATA(ls_leave).
      APPEND VALUE #(
        %tky              = ls_leave-%tky
        Status            = 'DRAFT'
        %control-Status   = if_abap_behv=>mk-on
      ) TO updates.
    ENDLOOP.

    MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        UPDATE FIELDS ( Status )
        WITH updates
      REPORTED DATA(update_reported).
  ENDMETHOD.


METHOD set_timestamps.
    GET TIME STAMP FIELD DATA(lv_now).

    DATA: updates TYPE TABLE FOR UPDATE zi_leaverequest\\leaverequest.

    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( CreatedBy CreatedAt )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leaves).

    LOOP AT lt_leaves INTO DATA(ls_leave).
      APPEND VALUE #(
        %tky                        = ls_leave-%tky
        LastChangedBy               = sy-uname
        LastChangedAt               = lv_now
        LocalLastChangedAt          = lv_now
        CreatedBy                   = sy-uname
        CreatedAt                   = lv_now
        %control-LastChangedBy      = if_abap_behv=>mk-on
        %control-LastChangedAt      = if_abap_behv=>mk-on
        %control-LocalLastChangedAt = if_abap_behv=>mk-on
        %control-CreatedBy          = if_abap_behv=>mk-on
        %control-CreatedAt          = if_abap_behv=>mk-on
      ) TO updates.
    ENDLOOP.

    MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        UPDATE FIELDS ( CreatedBy CreatedAt LastChangedBy
                        LastChangedAt LocalLastChangedAt )
        WITH updates
      REPORTED DATA(update_reported).
  ENDMETHOD.

  METHOD submit_request.
    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leaves).

    LOOP AT lt_leaves INTO DATA(ls_leave).
      IF ls_leave-Status <> 'DRAFT'.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #(
          %tky = ls_leave-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Only draft requests can be submitted' )
        ) TO reported-leaverequest.
        CONTINUE.
      ENDIF.

      MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
        ENTITY LeaveRequest
          UPDATE FIELDS ( Status )
          WITH VALUE #( (
            %tky   = ls_leave-%tky
            Status = 'SUBMITTED'
          ) ).
    ENDLOOP.

    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        ALL FIELDS
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_result).

    result = VALUE #( FOR ls IN lt_result (
      %tky   = ls-%tky
      %param = ls
    ) ).
  ENDMETHOD.

 METHOD approve_request.
    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leaves).

    LOOP AT lt_leaves INTO DATA(ls_leave).
      IF ls_leave-Status <> 'SUBMITTED'.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #(
          %tky = ls_leave-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Only submitted requests can be approved' )
        ) TO reported-leaverequest.
        CONTINUE.
      ENDIF.

      MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
        ENTITY LeaveRequest
          UPDATE FIELDS ( Status )
          WITH VALUE #( (
            %tky   = ls_leave-%tky
            Status = 'APPROVED'
          ) ).

      MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
        ENTITY LeaveRequest
          CREATE BY \_ApprovalLog
          FIELDS ( Action ActionBy CommentLog )
          WITH VALUE #( (
            %tky    = ls_leave-%tky
            %target = VALUE #( (
              %cid    = |APPROVE_{ sy-uname }|
              Action  = 'APPROVED'
              ActionBy = sy-uname
              CommentLog  = 'Request approved'
            ) )
          ) ).
    ENDLOOP.

    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        ALL FIELDS
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_result).

    result = VALUE #( FOR ls IN lt_result (
      %tky   = ls-%tky
      %param = ls
    ) ).
  ENDMETHOD.

  METHOD reject_request.
    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leaves).

    LOOP AT lt_leaves INTO DATA(ls_leave).
      IF ls_leave-Status <> 'SUBMITTED'.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #(
          %tky = ls_leave-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Only submitted requests can be rejected' )
        ) TO reported-leaverequest.
        CONTINUE.
      ENDIF.

      MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
        ENTITY LeaveRequest
          UPDATE FIELDS ( Status RejectReason )
          WITH VALUE #( (
            %tky         = ls_leave-%tky
            Status       = 'REJECTED'
            RejectReason = keys[ %tky = ls_leave-%tky ]-%param-RejectReason
          ) ).
    ENDLOOP.

    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        ALL FIELDS
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_result).

    result = VALUE #( FOR ls IN lt_result (
      %tky   = ls-%tky
      %param = ls
    ) ).
  ENDMETHOD.

  METHOD cancel_request.
    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_leaves).

    LOOP AT lt_leaves INTO DATA(ls_leave).
      IF ls_leave-Status = 'APPROVED' OR ls_leave-Status = 'CANCELLED'.
        APPEND VALUE #( %tky = ls_leave-%tky ) TO failed-leaverequest.
        APPEND VALUE #(
          %tky = ls_leave-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Approved or already cancelled requests cannot be cancelled' )
        ) TO reported-leaverequest.
        CONTINUE.
      ENDIF.

      MODIFY ENTITIES OF zi_leaverequest IN LOCAL MODE
        ENTITY LeaveRequest
          UPDATE FIELDS ( Status )
          WITH VALUE #( (
            %tky   = ls_leave-%tky
            Status = 'CANCELLED'
          ) ).
    ENDLOOP.

    READ ENTITIES OF zi_leaverequest IN LOCAL MODE
      ENTITY LeaveRequest
        ALL FIELDS
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_result).

    result = VALUE #( FOR ls IN lt_result (
      %tky   = ls-%tky
      %param = ls
    ) ).
  ENDMETHOD.


ENDCLASS.
