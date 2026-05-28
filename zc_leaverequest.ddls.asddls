@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Leave Request - Consumption View'
@Metadata.allowExtensions: true

@UI.headerInfo: {
  typeName:       'Leave Request',
  typeNamePlural: 'Leave Requests',
  title:          { type: #STANDARD, value: 'EmpId' },
  description:    { type: #STANDARD, value: 'Status' }
}

define root view entity ZC_LEAVEREQUEST
  provider contract transactional_query
  as projection on ZI_LEAVEREQUEST

{
  key RequestUuid,

  @Consumption.valueHelpDefinition: [{
    entity: { name: 'ZI_EMPLOYEE', element: 'EmpId' },
    additionalBinding: [{ localElement: 'EmpId', element: 'EmpId' }]
  }]
      EmpId,

      LeaveType,
      StartDate,
      EndDate,
      TotalDays,
      Status,
      Reason,
      RejectReason,
      ManagerNote,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,
      LocalLastChangedAt,

      _ApprovalLog : redirected to composition child ZC_APPROVALLOG,
      _Attachment  : redirected to composition child ZC_LEAVEATTACHMENT,
      _Employee
}
