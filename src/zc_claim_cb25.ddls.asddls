@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Claim'
@Metadata.allowExtensions: true
define view entity ZC_CLAIM_CB25
  as projection on ZI_CLAIM_CB25
{
  key ClaimId,
      PolicyId,
      ClaimDate,
      ClaimAmount,
      CurrencyCode,
      ClaimStatus,
      CreatedBy,
      CreatedAt,
      LastChangedBy,
      LastChangedAt,

      /* Associations */
      _Policy : redirected to parent ZC_POLICY_CB25
}
