"! ============================================================
"! DELIBERATELY FLAWED ABAP CODE — FOR SAGE CODE REVIEW DEMO
"! This class contains intentional Clean ABAP violations,
"! performance issues, and security problems for the live demo.
"! DO NOT USE IN PRODUCTION.
"! ============================================================
CLASS zcl_po_approval_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    METHODS: process IMPORTING iv_po_number TYPE ebeln,
             do_stuff IMPORTING i TYPE i,
             check_auth IMPORTING iv_user TYPE uname.

  PRIVATE SECTION.
    DATA: wa TYPE zpur_po_approv.

ENDCLASS.

CLASS zcl_po_approval_handler IMPLEMENTATION.

  METHOD process.
    " Bug 1: SELECT * — should name fields explicitly
    " Bug 2: No WHERE clause restriction — full table scan
    SELECT * FROM zpur_po_approv INTO TABLE @DATA(lt_po).

    DATA ls_po TYPE zpur_po_approv.

    " Bug 3: LOOP with old-style INTO (not INTO DATA())
    LOOP AT lt_po INTO ls_po.

      " Bug 4: SELECT inside LOOP — N+1 performance problem
      SELECT SINGLE * FROM lfa1
        WHERE lifnr = @ls_po-vendor_id
        INTO @DATA(ls_vendor).

      " Bug 5: SY-SUBRC not checked after SELECT SINGLE
      WRITE: ls_vendor-name1.

      " Bug 6: MESSAGE in what should be a RAP handler context
      IF ls_po-total_amount > 50000.
        MESSAGE 'PO requires two-level approval' TYPE 'I'.
      ENDIF.

      " Bug 7: MOVE instead of direct assignment
      MOVE ls_po-po_number TO wa-po_number.

      " Bug 8: APPEND without VALUE #()
      APPEND ls_po TO lt_po.

    ENDLOOP.

    " Bug 9: Direct INSERT on table (not using MODIFY ENTITIES in RAP)
    INSERT zpur_po_approv FROM @wa.
    IF sy-subrc <> 0.
      " Bug 10: COMMIT WORK inside what should be a RAP method
      COMMIT WORK.
    ENDIF.

  ENDMETHOD.

  METHOD do_stuff.
    " Bug 11: Meaningless method name
    " Bug 12: Single-letter parameter name
    DATA x TYPE i.
    DATA y TYPE i.
    " Bug 13: COMPUTE statement (obsolete)
    COMPUTE x = i * 2.
    COMPUTE y = x + 1.
    WRITE y.
  ENDMETHOD.

  METHOD check_auth.
    " Bug 14: Authority check result not evaluated
    AUTHORITY-CHECK OBJECT 'ZPUR_APPROV'
      ID 'ACTVT' FIELD '02'.
    " Missing: IF sy-subrc <> 0 → report unauthorized

    " Bug 15: Dynamic SQL with unvalidated input (SQL injection risk)
    DATA(lv_where) = |lifnr = '{ iv_user }'|.
    SELECT lifnr name1 FROM lfa1
      WHERE (lv_where)
      INTO TABLE @DATA(lt_result).

  ENDMETHOD.

ENDCLASS.
