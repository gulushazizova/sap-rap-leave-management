@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Log - Consumption View'
@Metadata.allowExtensions: true

define view entity ZC_APPROVALLOG
  as projection on ZI_APPROVALLOG

{
  key LogUuid,
  key RequestUuid,
      Action,
      ActionBy,
      CommentLog,
      LastChangedAt,

      _LeaveRequest : redirected to parent ZC_LEAVEREQUEST
}
