@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Log - Interface View'

define view entity ZI_APPROVALLOG
  as select from zleave__log

  association to parent ZI_LEAVEREQUEST as _LeaveRequest
    on $projection.RequestUuid = _LeaveRequest.RequestUuid

{
  key log_uuid        as LogUuid,
  key request_uuid    as RequestUuid,
      action          as Action,
      action_by       as ActionBy,
      comment_log     as CommentLog,
      last_changed_at as LastChangedAt,

      _LeaveRequest
}
