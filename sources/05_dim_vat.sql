-- Source view: [trans].[Dim_VAT]
-- Extracted from trans-Views.sql (BisonProcessDWH_PFS)
-- Dialect: T-SQL (SQL Server)

CREATE VIEW [trans].[Dim_VAT]  AS /*
Select
     VAT#,
     --VATRATMDT# as VAT_MBA#,
     VATCODE,
  OBJTRLIDENT AS VAT_DESC_GEN,
  ((rtrim(isnull([VATCODE],'#'))+'-')+ltrim(isnull([OBJTRLIDENT],'#'))) as VATCODEDESC_GEN
     --VATRAT#,
     --VATRATRATE,
     --VATRATVALIDFROM = case when isDate(VATRATVALIDFROM) = 1 
     --       then convert(datetime, VATRATVALIDFROM)
     --       else convert(datetime, '1900-01-01 00:00:00')
     --     End,
    --VATRATVALIDFROM = convert(datetime, VATRATVALIDFROM),
     --VATRATVALIDTO = case when isdate(VATRATVALIDFROM) = 1 
     --      then isNull(( Select DATEADD(Day, -1, min(convert(datetime, substring(VATRATVALIDFROM,1,10) + ' 23:59:59.998')))
     --          from BPA.CODVATRAT r1 
     --          where  r.VATRATVAT# = r1.VATRATVAT# 
     --            and r.VATRATVALIDFROM < r1.VATRATVALIDFROM ), '9999-12-31 23:59:59.998') 
     --      else convert(datetime, '9999-12-31 23:59:59.998')
     --     End
    --VATRATVALIDTO = isNull(( Select DATEADD(Day, -1, min(convert(datetime, substring(VATRATVALIDFROM,1,10) + ' 23:59:59.998')))
 --              from BPA.CODVATRAT r1 
 --              where  r.VATRATVAT# = r1.VATRATVAT# 
 --                and r.VATRATVALIDFROM < r1.VATRATVALIDFROM ), '9999-12-31 23:59:59.998') 
    from  --BPA.CODVATRAT r
 --left join 
 BPA.CODVAT v --on v.VAT# = r.VATRATVAT#
 left join BPA.OBJOBJTRL on v.VAT# = OBJTRLOBJ# and OBJTRLLCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')
*/
Select
     VAT#,
     VATCODE,
     VATOBJTRANSLATION_DE AS VAT_DESC_GEN,
     ((rtrim(isnull([VATCODE],'#'))+'-')+ltrim(isnull([VATOBJTRANSLATION_DE],'#'))) as VATCODEDESC_GEN
from BPA.VBI_D_VAT_PFB
