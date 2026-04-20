-- Source view: [trans].[Dim_Aussendienstmitarbeiter_Ass]
-- Extracted from trans-Views.sql (BisonProcessDWH_PFS)
-- Dialect: T-SQL (SQL Server)

CREATE VIEW [trans].[Dim_Aussendienstmitarbeiter_Ass]  AS select        USR#
            , ORGFNCASSOBJ# AS CUS_KEY
            , PLT#
from        BPA.VBI_D_USER_SALESREP_ASS_PFB
--with PLT_ORGFNC_ASS as (
--    Select 'PFN01' as PLT_CODE,'ProTer002' as ORGFNC_CODE union 
--    Select 'PFN02' as PLT_CODE,'PFN002' as ORGFNC_CODE union
--    Select 'PFN03' as PLT_CODE,'PFN003' as ORGFNC_CODE union
--    Select 'PFS01' as PLT_CODE,'PFS004' as ORGFNC_CODE union
--    Select 'PFS02' as PLT_CODE,'PFS004' as ORGFNC_CODE union
--    Select 'PFS03' as PLT_CODE,'PFS004' as ORGFNC_CODE union
--    Select 'PFS04' as PLT_CODE,'PFS004' as ORGFNC_CODE union
--    Select 'SG01' as PLT_CODE,'SG003' as ORGFNC_CODE      
--) 
--Select distinct USR#, ORGFNCASSOBJ# as CUS_KEY, PLT#
--   from [BPA].[BASORGFNCASS]
--   join [BPA].[BASORGFNC] on [ORGFNCASSORGFNC#]=ORGFNC#
--   join [BPA].[BASUSRFNC] on [ORGFNCASSUSRFNC#]=USRFNC#
--   join [BPA].[BASUSR] on [USRFNCUSR#]=USR#   
--   join PLT_ORGFNC_ASS on ORGFNC_CODE=ORGFNCCODE
--   join BPA.MATPLT on PLT_CODE=PLTCODE
--   where ORGFNCCODE in ('PFN002', 'PFN003', 'ProTer002', 'PFS004', 'SG003')
