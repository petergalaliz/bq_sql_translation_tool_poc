-- Source view: [trans].[Dim_Country]
-- Extracted from trans-Views.sql (BisonProcessDWH_PFS)
-- Dialect: T-SQL (SQL Server)

CREATE VIEW [trans].[Dim_Country]  AS Select 
   CTR#,
   CTRCODE,
   CTRISOCODE,
   OBJTRLIDENT as CTR_NAME_GEN,
   ((rtrim(isnull(CTRISOCODE,'#'))+'-')+ltrim(isnull(OBJTRLIDENT,'#'))) as CTRCODENAME_GEN
from  BPA.CODCTR
left join BPA.OBJOBJTRL on CTR# = OBJTRLOBJ# and OBJTRLLCL# = (SELECT [LCL#] FROM BPA.[BASLCL] where [LCLLOCALE]='DE')
