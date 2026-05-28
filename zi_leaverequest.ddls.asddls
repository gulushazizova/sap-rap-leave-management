@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Leave Request - Interface View'

define root view entity ZI_LEAVEREQUEST
  as select from zleave__req

  composition [0..*] of ZI_APPROVALLOG     as _ApprovalLog
  composition [0..*] of ZI_LEAVEATTACHMENT as _Attachment

  association [0..1] to ZI_EMPLOYEE        as _Employee
    on $projection.EmpId = _Employee.EmpId

{
  key request_uuid          as RequestUuid,
      emp_id                as EmpId,
      leave_type            as LeaveType,
      start_date            as StartDate,
      end_date              as EndDate,
      total_days            as TotalDays,
      status                as Status,
      reason                as Reason,
      reject_reason         as RejectReason,
      manager_note          as ManagerNote,
      created_by            as CreatedBy,
      created_at            as CreatedAt,
      last_changed_by       as LastChangedBy,
      last_changed_at       as LastChangedAt,
      local_last_changed_at as LocalLastChangedAt,

      _ApprovalLog,
      _Attachment,
      _Employee
}
