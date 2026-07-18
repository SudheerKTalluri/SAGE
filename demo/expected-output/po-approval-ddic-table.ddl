@EndUserText.label : 'Purchase Order Approval'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zpur_po_approv {
  key client            : abap.clnt not null;
  key po_approval_uuid  : sysuuid_x16 not null;
  po_number             : ebeln;
  vendor_id             : lif10;
  company_code          : bukrs;
  purchasing_org        : ekorg;
  total_amount          : wertv8;
  currency              : waers;
  @AbapCatalog.foreignKey.screenCheck : false
  approval_status       : zpur_appr_status;
  approval_level        : zpur_appr_level;
  approver1_id          : xubname;
  approver2_id          : xubname;
  approver1_decision    : zpur_decision;
  approver2_decision    : zpur_decision;
  comments              : abap.char(255);
  po_description        : abap.char(40);
  created_by            : syuname;
  created_at            : timestampl;
  last_changed_by       : syuname;
  last_changed_at       : timestampl;
  local_last_changed_at : timestampl;
}
