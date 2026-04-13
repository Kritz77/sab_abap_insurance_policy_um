@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Claims'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CLAIM_CB25
  as select from zclaim_cb25
  association to parent ZI_POLICY_CB25 as _Policy on $projection.PolicyId = _Policy.PolicyId
{
  key claim_id        as ClaimId,
      policy_id       as PolicyId,
      claim_date      as ClaimDate,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      claim_amount    as ClaimAmount,
      currency_code   as CurrencyCode,
      claim_status    as ClaimStatus,

      @Semantics.user.createdBy: true
      created_by      as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at      as CreatedAt,
      @Semantics.user.lastChangedBy: true
      last_changed_by as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at as LastChangedAt,

      /* Public Associations */
      _Policy
}
